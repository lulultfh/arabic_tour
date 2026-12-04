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
      throw Exception('GOOGLE_WEB_CLIENT_ID belum diatur di file .env');
    }
    return id;
  }
  Future<UserModel> register({
    required String email,
    required String password,
    required String full_name,
    required String phone,
    required String nationality,
    required String preferred_language
  }) async {
    try {
      final AuthResponse response = await _supabase.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'full_name': full_name,
          'phone': phone,
          'nationality': nationality,
          'preferred_language':preferred_language
        },
      );

      if (response.user == null) {
        throw const AuthException('Registrasi gagal, user kosong.');
      }
      return await _fetchUserFromTable(response.user!.id, email.trim());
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

      return await _fetchUserFromTable(response.user!.id, response.user!.email ?? '');
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Terjadi kesalahan saat login: $e');
    }
  }

  Future<UserModel?> getCurrentUser() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;
    return await _fetchUserFromTable(user.id, user.email ?? '');
  }

  Future<UserModel> _fetchUserFromTable(String uid, String email) async {
    print('[DEBUG] uid yang dicari: $uid');
    print('[DEBUG] email yang dicari: $email');
    final allData = await _supabase.from('profiles').select();
    print('[DEBUG] Semua data di tabel profiles: $allData');

    final data = await _supabase
        .from('profiles')
        .select()
        .eq('id', uid)
        .single();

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

      return await _fetchUserFromTable(authUser.id, authUser.email ?? '');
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
    return _fetchUserFromTable(user.id, user.email ?? '');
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
        return await _fetchUserFromTable(user.id, '');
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
            'preferred_language':preferred_language,
            'avatar_url':avatar_url
          })
          .eq('id', id);

      return await _fetchUserFromTable(id, _supabase.auth.currentUser!.email ?? '');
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