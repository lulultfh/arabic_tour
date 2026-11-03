import 'package:arabic_tour/data/models/user_model.dart';
import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable{
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState{}
class AuthLoading extends AuthState{}
class Authenticated extends AuthState{
  final UserModel user;
  Authenticated(this.user);
  @override 
  List<Object> get props =>[user];
}
class Unauthenticated extends AuthState{}
class AuthError extends AuthState{
  final String message;
  AuthError(this.message);
  @override
  List<Object?> get props => [message];
}

class AuthPasswordChangedSuccess extends AuthState {}