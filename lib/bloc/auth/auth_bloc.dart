import 'package:arabic_tour/data/repositories/user_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:developer'as developer;
import 'package:arabic_tour/bloc/auth/auth_event.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart' ;
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

class AuthBloc extends Bloc<AuthEvent, AuthState>{
  final AuthRepository repository;
  AuthBloc({required this.repository}): super(AuthInitial()){
    on<AppStarted>((event, emit) async {
      developer.log('Checking current session...', name: 'AuthBloc');
      try {
        final user = await repository.getCurrentUser();
        if (user != null) {
          emit(Authenticated(user)); 
          developer.log('Session found. User: ${user.email}, Role: ${user.role}', name: 'AuthBloc');
        } else {
          emit(Unauthenticated());
          developer.log('No active session found.', name: 'AuthBloc');
        }
      } catch (e) {
        emit(Unauthenticated());
        developer.log('Error checking session: $e', name: 'AuthBloc');
      }
    });

    on<LoginRequested>((event,emit)async{
      emit(AuthLoading());
      developer.log('Attempting login for:${event.email}', name:'AuthBloc');
      try{
        final user=await repository.login(event.email, event.password);
        emit(Authenticated(user));
        developer.log('Status:Authenticated (welcome ${user.full_name})', name:'AuthBloc');
      }
      catch(e){
        emit(AuthError(e.toString()));
        developer.log('Status:AuthError-$e', name:'AuthBloc');
      }
    });

    on<GoogleLoginRequested>((event, emit) async {
      emit(AuthLoading());
      developer.log('Attempting native Google Sign-In', name: 'AuthBloc');
      try {
        final user = await repository.signInWithGoogle();
        emit(Authenticated(user));
        developer.log(
          'Google Sign-In sukses. User: ${user.email}',
          name: 'AuthBloc',
        );
      } catch (e) {
        final errorMessage = e.toString().replaceAll('Exception: ', '');
        emit(AuthError(errorMessage));
        developer.log('Google Sign-In Error: $errorMessage', name: 'AuthBloc');
      }
    });

    on<AppleLoginRequested>(
      (event, emit) => _oauthLogin(emit, repository.signInWithApple, 'Apple'),
    );

    on<GuestLoginRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final user = await repository.signInAsGuest();
        emit(Authenticated(user));
      } catch (e) {
        emit(AuthError(e.toString().replaceAll('Exception: ', '')));
        developer.log('Guest Sign-In Error: $e', name: 'AuthBloc');
      }
    });

    on<RegisterRequested>((event, emit) async {
  emit(AuthLoading());
  try {
    final user = await repository.register(
      email: event.email,
      password: event.password,
      full_name: event.full_name,
      phone: event.phone, 
      nationality: event.nationality,
      preferred_language: event.preferred_language
    );
    
    emit(Authenticated(user)); 
    developer.log('Register sukses dan user otomatis login', name: 'AuthBloc');
    
  } catch (e) {
    String errorMessage = e.toString().replaceAll("Exception: ", "");
    emit(AuthError(errorMessage));
    developer.log('Register Error: $errorMessage', name: 'AuthBloc');
  }
});

    on<LogoutRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        await Supabase.instance.client.auth.signOut();
        emit(Unauthenticated()); 
      } catch (e) {
        emit(AuthError(e.toString()));
      }
    });

    on<UpdateProfileRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final updatedUser = await repository.updateProfile(
          id: event.id,
          full_name: event.full_name,
          phone: event.phone,
          nationality: event.nationality,
          preferred_language: event.preferred_language,
          avatar_url: event.avatar_url,
        );

        emit(Authenticated(updatedUser));
      } catch (e) {
        emit(AuthError(e.toString()));
      }
    });

    on<ChangePasswordRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        await repository.changePassword(event.newPassword);
        final user = await repository.getCurrentUser();
        if (user != null) {
          emit(Authenticated(user));
        } else {
          emit(Unauthenticated());
        }
      } catch (e) {
        emit(AuthError(e.toString()));
      }
    });
  }

  /// OAuth membuka browser, sesi masuk lewat deep link. Tunggu sesinya supaya
  /// UI bisa lanjut (Authenticated) atau menampilkan error.
  Future<void> _oauthLogin(
    Emitter<AuthState> emit,
    Future<void> Function() launch,
    String provider,
  ) async {
    emit(AuthLoading());
    developer.log('Attempting $provider Sign-In', name: 'AuthBloc');
    try {
      await launch();
      final user = await repository.waitForOAuthSession();
      emit(Authenticated(user));
    } catch (e) {
      emit(AuthError(e.toString().replaceAll('Exception: ', '')));
      developer.log('$provider Sign-In Error: $e', name: 'AuthBloc');
    }
  }
}