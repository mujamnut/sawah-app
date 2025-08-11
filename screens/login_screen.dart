import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../features/client/home/screens/client_home_screen.dart';
import '../features/staff/home/screens/staff_home_screen.dart';
import '../features/admin/home/screens/admin_home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Check current auth status
        final currentUser = SupabaseService.currentUser;
        print(
          'Current auth status - User: ${currentUser?.email ?? 'No user logged in'}',
        );

        print('Mencuba log masuk dengan: ${_emailController.text}');
        final response = await SupabaseService.signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

        print('Login response: $response'); // Debug log

        if (response.session != null) {
          // Selepas login berjaya, fetch data user dari table users
          final userId = response.user?.id;
          if (userId != null) {
            final user = response.user!;
            // Pastikan baris users wujud untuk email ini (idempotent)
            await SupabaseService.ensureUserRow(user);
            final String? role = await SupabaseService.getUserRole(user);

            if (role == 'client') {
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ClientHomeScreen(),
                  ),
                );
              }
            } else if (role == 'staff') {
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const StaffHomeScreen(),
                  ),
                );
              }
            } else if (role == 'admin') {
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminHomeScreen(),
                  ),
                );
              }
            } else {
              // Jika role tiada, tunjukkan role yang dikesan (debug) dan cuba fallback ke users.role by email
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Role pengguna tidak dijumpai/ditetapkan.'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Gagal dapatkan maklumat pengguna.'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        } else {
          throw Exception('Sesi login tidak sah');
        }
      } catch (e) {
        print('Login error: $e'); // Debug log
        if (mounted) {
          String errorMessage = 'Ralat semasa log masuk';
          if (e.toString().contains('Invalid login credentials')) {
            errorMessage = 'Email atau kata laluan tidak sah';
          } else if (e.toString().contains('network')) {
            errorMessage = 'Masalah sambungan internet';
          } else if (e.toString().toLowerCase().contains('would go here')) {
            errorMessage = 'Fungsi login belum dilaksana pada server/app.';
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header section with illustration
            Container(
              height: 320,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF7BA05B), Color(0xFF9CB86F)],
                ),
              ),
              child: Stack(
                children: [
                  // Background mountains and clouds
                  Positioned.fill(
                    child: CustomPaint(painter: BackgroundPainter()),
                  ),
                  // Drone illustration
                  Center(
                    child: Container(
                      margin: EdgeInsets.only(top: 40),
                      child: Icon(
                        Icons.precision_manufacturing,
                        size: 60,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Login form section
            Padding(
              padding: EdgeInsets.all(32.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Center(
                      child: Text(
                        'Welcome to Bendang App',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),

                    SizedBox(height: 40),

                    // Phone number or email field
                    Text(
                      'Phone number or email',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 8),
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        hintText: 'Enter your phone number or email',
                        hintStyle: TextStyle(color: Colors.green[300]),
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.green),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your phone number or email';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 24),

                    // Password field
                    Text(
                      'Password',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 8),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        hintText: 'Enter your password',
                        hintStyle: TextStyle(color: Colors.green[300]),
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.green),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 32),

                    // Login button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: _isLoading
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Text(
                                'Login',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),

                    SizedBox(height: 24),

                    // Register link
                    Center(
                      child: GestureDetector(
                        onTap: () {
                          // Handle registration navigation
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Navigate to registration screen'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.green,
                              decoration: TextDecoration.underline,
                            ),
                            text:
                                "Don't have an account yet? Register as a farmer and\nlet us help manage your field.",
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 16),

                    // Forgot password link
                    Center(
                      child: GestureDetector(
                        onTap: () {
                          // Handle forgot password
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Navigate to forgot password screen',
                              ),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                        child: Text(
                          'Forgot Password?',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.green,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    // Draw mountains in background
    paint.color = Color(0xFF5A8A3A);
    Path mountainPath = Path();
    mountainPath.moveTo(0, size.height * 0.7);
    mountainPath.lineTo(size.width * 0.3, size.height * 0.4);
    mountainPath.lineTo(size.width * 0.6, size.height * 0.5);
    mountainPath.lineTo(size.width, size.height * 0.3);
    mountainPath.lineTo(size.width, size.height);
    mountainPath.lineTo(0, size.height);
    mountainPath.close();
    canvas.drawPath(mountainPath, paint);

    // Draw clouds
    paint.color = Colors.white.withOpacity(0.8);
    _drawCloud(
      canvas,
      paint,
      Offset(size.width * 0.15, size.height * 0.25),
      40,
    );
    _drawCloud(
      canvas,
      paint,
      Offset(size.width * 0.75, size.height * 0.15),
      35,
    );
    _drawCloud(canvas, paint, Offset(size.width * 0.9, size.height * 0.35), 30);

    // Draw rice field pattern at bottom
    paint.color = Color(0xFFB8D84B);
    for (int i = 0; i < 20; i++) {
      double x = (i * size.width / 20) + (size.width / 40);
      canvas.drawRect(
        Rect.fromLTWH(x, size.height * 0.85, 2, size.height * 0.15),
        paint,
      );
    }
  }

  void _drawCloud(Canvas canvas, Paint paint, Offset center, double size) {
    canvas.drawCircle(center, size * 0.6, paint);
    canvas.drawCircle(center + Offset(-size * 0.4, 0), size * 0.5, paint);
    canvas.drawCircle(center + Offset(size * 0.4, 0), size * 0.5, paint);
    canvas.drawCircle(
      center + Offset(-size * 0.2, -size * 0.3),
      size * 0.4,
      paint,
    );
    canvas.drawCircle(
      center + Offset(size * 0.2, -size * 0.3),
      size * 0.4,
      paint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
