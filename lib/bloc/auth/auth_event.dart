import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable{
  @override
  List<Object>get props =>[];
}
class AppStarted extends AuthEvent{}
class LoginRequested extends AuthEvent{
  final String email, password;
  LoginRequested(this.email, this.password);
  @override
  List<Object> get props => [email, password];
}
class GoogleLoginRequested extends AuthEvent{}
class AppleLoginRequested extends AuthEvent{}
class GuestLoginRequested extends AuthEvent{}
class RegisterRequested extends AuthEvent{
  final String full_name, phone, email, password, nationality, preferred_language;
  RegisterRequested(this.full_name, this.phone, this.email, this.password, this.nationality, this.preferred_language);
  @override
  List<Object> get props => [full_name, phone,email,password];
}
class LogoutRequested extends AuthEvent{}

class UpdateProfileRequested extends AuthEvent {
  final String id,full_name, phone, nationality, preferred_language, avatar_url;

  UpdateProfileRequested({
    required this.id,
    required this.full_name,
    required this.phone,
    required this.nationality,
    required this.preferred_language,
    required this.avatar_url
  });
  @override
  List<Object> get props => [id, full_name, phone, nationality, preferred_language, avatar_url];
}

class ChangePasswordRequested extends AuthEvent {
  final String newPassword;

  ChangePasswordRequested(this.newPassword);
  @override
  List<Object> get props => [newPassword];
}