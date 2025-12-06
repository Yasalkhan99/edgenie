import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class AuthSignUpRequested extends AuthEvent {
  final String email;
  final String password;
  final String fullName;

  AuthSignUpRequested({
    required this.email,
    required this.password,
    required this.fullName,
  });

  @override
  List<Object?> get props => [email, password, fullName];
}

class AuthSignInRequested extends AuthEvent {
  final String email;
  final String password;

  AuthSignInRequested({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

class AuthSignOutRequested extends AuthEvent {}

class AuthProfileUpdateRequested extends AuthEvent {
  final String? username;
  final String? fullName;
  final String? avatarUrl;

  AuthProfileUpdateRequested({
    this.username,
    this.fullName,
    this.avatarUrl,
  });

  @override
  List<Object?> get props => [username, fullName, avatarUrl];
}

class AuthResetPasswordRequested extends AuthEvent {
  final String email;

  AuthResetPasswordRequested(this.email);

  @override
  List<Object?> get props => [email];
}

