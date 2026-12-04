import 'package:arabic_tour/data/models/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AuthRepository {
  final SupabaseClient _supabase;

  AuthRepository({SupabaseClient? supabaseClient})
      : _supabase = supabaseClient ?? Supabase.instance.client;

  String get _googleWebClientId {
    final id = dotenv.maybeGet('WEB_CLIENT_ID')?.trim();
    if (id == null || id.isEmpty) {
      throw Exception('WEB_CLIENT_ID belum diatur di file .env');
    }
    return id;
  }

  Future<UserModel> register({
    required String email,
    required String password,
    required String full_name,
    required String phone,
    required String nationality,
    required String preferred_language,
  }) async {
    try {
      final AuthResponse response = await _supabase.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'full_name': full_name,
          'phone': phone,
          'nationality': nationality,
          'preferred_language': preferred_language,
        },
      );

      if (response.user == null) {
        throw const AuthException('Registrasi gagal, user kosong.');
      }

      return await _fetchUserFromTable(
        response.user!.id,
        email.trim(),
        userMetadata: response.user!.userMetadata,
      );
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Terjadi kesalahan saat registrasi: $e');
    }
  }

  Future<UserModel> login(String email, String password) async {
    try {
      final AuthResponse response = await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      if (response.user == null) {
        throw const AuthException('Login gagal, user tidak ditemukan.');
      }

      return await _fetchUserFromTable(
        response.user!.id,
        response.user!.email ?? '',
        userMetadata: response.user!.userMetadata,
      );
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Terjadi kesalahan saat login: $e');
    }
  }

  Future<UserModel?> getCurrentUser() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;
    return await _fetchUserFromTable(
      user.id,
      user.email ?? '',
      userMetadata: user.userMetadata,
    );
  }

  Future<UserModel> _fetchUserFromTable(
    String uid,
    String email, {
    Map<String, dynamic>? userMetadata,
  }) async {
    var data = await _supabase
        .from('profiles')
        .select()
        .eq('id', uid)
        .maybeSingle();

    if (data == null) {
      final meta =
          userMetadata ?? _supabase.auth.currentUser?.userMetadata ?? {};
      final fullName =
          (meta['full_name'] ?? meta['name'] ?? 'User').toString().trim();
      final avatarUrl =
          (meta['avatar_url'] ?? meta['picture'] ?? '').toString().trim();
      final phone = (meta['phone'] ?? '').toString().trim();
      final nationality = (meta['nationality'] ?? '').toString().trim();
      final rawLang =
          (meta['preferred_language'] ?? 'en').toString().toLowerCase().trim();
      final preferredLanguage =
          ['en', 'id', 'ar'].contains(rawLang) ? rawLang : 'en';

      final payload = {
        'id': uid,
        'full_name': fullName.isEmpty ? 'User' : fullName,
        'phone': phone,
        'nationality': nationality,
        'preferred_language': preferredLanguage,
        'avatar_url': avatarUrl,
        'is_active': true,
        'role': 'traveler',
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };

      data = await _supabase
          .from('profiles')
          .upsert(payload, onConflict: 'id')
          .select()
          .maybeSingle();
    }

    if (data == null) {
      throw Exception('Profil pengguna tidak ditemukan dan gagal dibuat.');
    }

    return UserModel.fromJson({...data, 'email': email});
  }

  Future<UserModel> signInWithGoogle() async {
    try {
      final googleSignIn = GoogleSignIn.instance;
      await googleSignIn.initialize(serverClientId: _googleWebClientId);

      final GoogleSignInAccount account = await googleSignIn.authenticate();
      final String? idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AuthException('Gagal mendapatkan ID Token dari akun Google.');
      }

      final AuthResponse response = await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
      );

      final authUser = response.user ?? _supabase.auth.currentUser;
      if (authUser == null) {
        throw const AuthException('Login Google gagal, user tidak ditemukan.');
      }

      return await _fetchUserFromTable(
        authUser.id,
        authUser.email ?? '',
        userMetadata: authUser.userMetadata,
      );
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Terjadi kesalahan saat Google Sign-In: $e');
    }
  }

  Future<void> signInWithApple() =>
      _signInWithOAuth(OAuthProvider.apple, 'Apple');

  Future<void> _signInWithOAuth(OAuthProvider provider, String label) async {
    try {
      await _supabase.auth.signInWithOAuth(
        provider,
        redirectTo: 'io.supabase.arabictour://login-callback',
      );
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Terjadi kesalahan saat $label Sign-In: $e');
    }
  }

  /// OAuth membuka browser; sesi baru ada setelah kembali lewat deep link.
  /// Menunggu sesi itu lalu mengembalikan profil user.
  Future<UserModel> waitForOAuthSession({
    Duration timeout = const Duration(minutes: 3),
  }) async {
    final auth = _supabase.auth;
    if (auth.currentSession == null) {
      await auth.onAuthStateChange
          .firstWhere((data) => data.session != null)
          .timeout(timeout);
    }
    final user = auth.currentUser!;
    return _fetchUserFromTable(
      user.id,
      user.email ?? '',
      userMetadata: user.userMetadata,
    );
  }

  /// Guest Mode = anonymous sign-in Supabase (aktifkan di dashboard).
  /// Kalau baris profiles belum ada, dipakai profil tamu sementara.
  Future<UserModel> signInAsGuest() async {
    try {
      final AuthResponse response = await _supabase.auth.signInAnonymously();
      final user = response.user;
      if (user == null) {
        throw const AuthException('Login tamu gagal, user kosong.');
      }
      try {
        return await _fetchUserFromTable(
          user.id,
          '',
          userMetadata: user.userMetadata,
        );
      } catch (_) {
        return UserModel(
          id: user.id,
          full_name: 'Guest',
          email: '',
          phone: '',
          nationality: '',
          avatar_url: '',
          preferred_language: 'ar',
          is_active: true,
          role: 'guest',
        );
      }
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Terjadi kesalahan saat login tamu: $e');
    }
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  Future<UserModel> updateProfile({
    required String id,
    required String full_name,
    required String phone,
    required String nationality,
    required String preferred_language,
    required String avatar_url,
  }) async {
    try {
      await _supabase
          .from('profiles')
          .update({
            'full_name': full_name,
            'phone': phone,
            'nationality': nationality,
            'preferred_language': preferred_language,
            'avatar_url': avatar_url,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', id);

      return await _fetchUserFromTable(
        id,
        _supabase.auth.currentUser?.email ?? '',
        userMetadata: _supabase.auth.currentUser?.userMetadata,
      );
    } catch (e) {
      throw Exception('Gagal update profiles: $e');
    }
  }

  Future<void> changePassword(String newPassword) async {
    try {
      await _supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } catch (e) {
      throw Exception('Gagal ganti password: $e');
    }
  }
}