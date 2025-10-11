import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'services/supabase_service.dart';
import 'features/client/home/screens/client_home_screen.dart';
import 'features/staff/home/screens/staff_home_screen.dart';
import 'features/admin/home/screens/admin_home_screen.dart';

const bool forceLogoutOnStart = true; // elak auto-login selepas restart

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await SupabaseService.initialize();
    if (forceLogoutOnStart) {
      try {
        await SupabaseService.signOut();
        // pastikan session lama dibersihkan pada permulaan
      } catch (_) {}
    }
    print('Supabase initialized successfully');
  } catch (e) {
    print('Error initializing Supabase: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bendang App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(),
        ),
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _isAuthenticated = false;
  Widget? _homeForUser;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    try {
      // Check if user is already logged in with valid session
      final isAuthenticated = SupabaseService.isAuthenticated;

      if (isAuthenticated) {
        final currentUser = SupabaseService.currentUser;
        print('User already logged in: ${currentUser?.email}');

        // Tentukan peranan user menggunakan kaedah unified
        String role = 'client';
        try {
          if (currentUser != null) {
            print('Detecting role for user: ${currentUser.email}');
            final detected = await SupabaseService.getUserRole(currentUser);
            print('Detected role: $detected');

            if (detected != null && detected.isNotEmpty) {
              role = detected;
              print('Using detected role: $role');
            } else {
              print('No role detected, trying fallback...');
              // Fallback terakhir: cuba dari jadual users dengan email juga
              final profile = await SupabaseService.fetchUserProfile(
                currentUser.id,
                email: currentUser.email ?? '',
              );
              print('User profile: $profile');

              final dynamic rawRole = profile?['role'] ?? profile?['user_type'];
              if (rawRole is String && rawRole.isNotEmpty) {
                role = rawRole.toLowerCase();
                print('Using fallback role: $role');
              }
            }
          }
        } catch (e) {
          print('Failed to detect user role: $e');
        }

        print('Final role determined: $role');

        Widget homeWidget;
        try {
          homeWidget = switch (role) {
            'staff' => const StaffHomeScreen(),
            'admin' => const AdminHomeScreen(),
            _ => const ClientHomeScreen(),
          };
          print('Home widget created successfully for role: $role');
        } catch (e) {
          print('Error creating home widget for role $role: $e');
          homeWidget = const ClientHomeScreen(); // fallback
        }

        setState(() {
          _isAuthenticated = true;
          _homeForUser = homeWidget;
          _isLoading = false;
        });
      } else {
        print('No user logged in or session expired');
        setState(() {
          _isAuthenticated = false;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error checking auth status: $e');
      setState(() {
        _isAuthenticated = false;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    try {
      if (_isLoading) {
        return const Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                ),
                SizedBox(height: 16),
                Text(
                  'Loading...',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
          ),
        );
      }

      return _isAuthenticated
          ? (_homeForUser ?? const ClientHomeScreen())
          : const LoginScreen();
    } catch (e) {
      print('Error in AuthWrapper build: $e');
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'Something went wrong',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Error: $e',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  try {
                    await SupabaseService.signOut();
                    // ignore: use_build_context_synchronously
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  } catch (e) {
                    print('Error signing out: $e');
                  }
                },
                child: const Text('Sign Out'),
              ),
            ],
          ),
        ),
      );
    }
  }
}
