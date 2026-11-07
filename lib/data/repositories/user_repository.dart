import 'package:arabic_tour/data/models/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthRepository {
  final SupabaseClient _supabase;

  AuthRepository({SupabaseClient? supabaseClient})
      : _supabase = supabaseClient ?? Supabase.instance.client;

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

      return await _fetchUserFromTable(
          response.user!.id, response.user!.email ?? '');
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
      // TAMBAHKAN serverClientId di sini menggunakan Web Client ID Anda
      final GoogleSignIn googleSignIn = GoogleSignIn(
        serverClientId: '1076764455929-c1ie9pjsksqmu9fatj1dq29e1hhqcs2u.apps.googleusercontent.com',
      );
      
      await googleSignIn.signOut(); 
      
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        throw const AuthException('Google Sign-In dibatalkan oleh pengguna.');
      }

      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;

      // Cek ini yang tadinya memunculkan pesan error di gambar Anda
      if (idToken == null) {
        throw const AuthException('Gagal mendapatkan ID Token dari Google.');
      }

      // Kirim token ke Supabase
      final AuthResponse response = await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      if (response.user == null) {
        throw const AuthException('Gagal masuk ke Supabase dengan Google.');
      }

      return await _fetchUserFromTable(
          response.user!.id, response.user!.email ?? googleUser.email);
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Terjadi kesalahan saat Google Sign-In: $e');
    }
  }

  Future<void> logout() async {
    // Logout dari Supabase dan bersihkan cache Google Sign-In native
    await _supabase.auth.signOut();
    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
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
          })
          .eq('id', id);

      return await _fetchUserFromTable(
          id, _supabase.auth.currentUser!.email ?? '');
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