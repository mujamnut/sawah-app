import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class SupabaseService {
  static Future<void> initialize() async {
    try {
      print('Checking internet connectivity...');

      // Add retry mechanism
      int maxRetries = 3;
      int currentRetry = 0;

      while (currentRetry < maxRetries) {
        try {
          print(
            'Attempting to initialize Supabase (attempt ${currentRetry + 1}/$maxRetries)',
          );
          print('Using URL: ${SupabaseConfig.url}');

          await Supabase.initialize(
            url: SupabaseConfig.url,
            anonKey: SupabaseConfig.anonKey,
            debug: true,
            storageOptions: const StorageClientOptions(retryAttempts: 3),
          );
          print('Supabase initialization successful');
          return;
        } catch (e) {
          currentRetry++;
          if (currentRetry >= maxRetries) {
            rethrow;
          }
          print('Retry $currentRetry of $maxRetries after error: $e');
          await Future.delayed(Duration(seconds: 2 * currentRetry));
        }
      }
    } catch (e, stackTrace) {
      print('Error initializing Supabase: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  static SupabaseClient get client => Supabase.instance.client;

  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      print('Attempting to sign in with email: $email');
      final response = await client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        print('Sign in successful. User ID: ${response.user!.id}');
        print('Session expires at: ${response.session?.expiresAt}');
      } else {
        print('Sign in failed: No user returned');
      }

      return response;
    } catch (e) {
      print('Sign in error: $e');
      rethrow;
    }
  }

  // Pastikan baris wujud dalam public.users untuk user yang baru login
  static Future<void> ensureUserRow(User user) async {
    try {
      final String? email = user.email;
      if (email == null || email.isEmpty) return;
      // Upsert berdasarkan email sebagai unique key
      await client.from('users').upsert({
        'email': email,
        'user_id': user.id,
      }, onConflict: 'email');
    } catch (e) {
      // Jangan gagalkan login jika upsert gagal; hanya log
      print('ensureUserRow warning: $e');
    }
  }

  static Future<void> signOut() async {
    try {
      print('Signing out user...');
      await client.auth.signOut();
      print('Sign out successful');
    } catch (e) {
      print('Sign out error: $e');
      rethrow;
    }
  }

  static User? get currentUser => client.auth.currentUser;

  static Stream<AuthState> get authStateChanges =>
      client.auth.onAuthStateChange;

  // Check if user has a valid session
  static bool get isAuthenticated {
    final user = currentUser;
    final session = client.auth.currentSession;

    if (user != null && session != null) {
      // Check if session is not expired
      final now = DateTime.now();
      final expiresAt = session.expiresAt;

      if (expiresAt != null) {
        final expirationDate = DateTime.fromMillisecondsSinceEpoch(
          expiresAt * 1000,
        );
        if (now.isBefore(expirationDate)) {
          print('User is authenticated and session is valid');
          return true;
        } else {
          print('Session expired, user needs to login again');
          return false;
        }
      }
    }

    print('No user or session found');
    return false;
  }

  // Get current session
  static Session? get currentSession => client.auth.currentSession;

  // Dapatkan data user dari table users berdasarkan id Supabase
  static Future<Map<String, dynamic>?> fetchUserProfile(
    String userId, {
    String? email,
  }) async {
    // Cuba pelbagai nama lajur berbeza yang biasa digunakan
    final List<String> candidateColumns = <String>[
      'user_id',
      'id',
      'auth_user_id',
      'uid',
      'userId',
    ];

    for (final column in candidateColumns) {
      try {
        final record = await client
            .from('users')
            .select()
            .eq(column, userId)
            .maybeSingle();
        if (record != null) {
          return record;
        }
      } catch (_) {
        // ignore and try next column
      }
    }

    // Fallback: cuba padan melalui email
    if (email != null && email.isNotEmpty) {
      try {
        final byEmail = await client
            .from('users')
            .select()
            .ilike('email', email)
            .maybeSingle();
        if (byEmail != null) return byEmail;
      } catch (_) {
        /* ignore */
      }
    }

    return null;
  }

  // Dapatkan role user daripada metadata auth terlebih dahulu, jika tiada cuba dari table users
  static Future<String?> getUserRole(User user) async {
    // 0) Cuba RPC jika wujud (lebih konsisten)
    try {
      final dynamic viaRpc = await client.rpc('get_user_role');
      if (viaRpc is String && viaRpc.trim().isNotEmpty) {
        return viaRpc.toLowerCase().trim();
      }
    } catch (_) {
      // fungsi belum dibuat / tidak dibenarkan, teruskan fallback
    }
    // 1) Cuba dari user_metadata dan app_metadata
    try {
      final dynamic metaRole = user.userMetadata?['role'];
      if (metaRole is String && metaRole.trim().isNotEmpty) {
        return metaRole.toLowerCase().trim();
      }
    } catch (_) {
      // ignore
    }

    try {
      // Sesetengah projek simpan role di app_metadata
      final dynamic appMetaRole = user.appMetadata['role'];
      if (appMetaRole is String && appMetaRole.trim().isNotEmpty) {
        return appMetaRole.toLowerCase().trim();
      }

      // Jika role disimpan sebagai list atau nested object
      final dynamic rolesList = user.appMetadata['roles'];
      if (rolesList is List && rolesList.isNotEmpty) {
        final dynamic firstRole = rolesList.first;
        if (firstRole is String && firstRole.trim().isNotEmpty) {
          return firstRole.toLowerCase().trim();
        }
      }

      final dynamic claims = user.appMetadata['claims'];
      if (claims is Map && claims['role'] is String) {
        final String role = (claims['role'] as String).trim();
        if (role.isNotEmpty) return role.toLowerCase();
      }
    } catch (_) {
      // ignore
    }

    // 2) Cuba dari jadual users (role/user_type)
    try {
      final profile = await fetchUserProfile(user.id, email: user.email ?? '');
      final dynamic dbRole = profile?['role'] ?? profile?['user_type'];
      if (dbRole is String && dbRole.trim().isNotEmpty) {
        return dbRole.toLowerCase().trim();
      }
    } catch (_) {
      // ignore
    }
    return null;
  }
}
