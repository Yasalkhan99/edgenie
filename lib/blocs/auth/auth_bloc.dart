import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthSignUpRequested>(_onSignUpRequested);
    on<AuthSignInRequested>(_onSignInRequested);
    on<AuthSignOutRequested>(_onSignOutRequested);
    on<AuthProfileUpdateRequested>(_onProfileUpdateRequested);
    on<AuthResetPasswordRequested>(_onResetPasswordRequested);
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final isLoggedIn = await authRepository.isLoggedIn;
      print('🔍 Auth Check - isLoggedIn: $isLoggedIn');
      print('🔍 Auth Check - currentUser: ${authRepository.currentUser}');

      if (isLoggedIn && authRepository.currentUser != null) {
        final userId = authRepository.currentUser!.id;
        print('🔍 Auth Check - User ID: $userId');
        final profile = await authRepository.getUserProfile(userId);
        print('🔍 Auth Check - Profile: $profile');
        emit(AuthAuthenticated(userId, profile: profile));
        print('✅ Auth Check - Emitted Authenticated state');
      } else {
        emit(AuthUnauthenticated());
        print('❌ Auth Check - Emitted Unauthenticated state');
      }
    } catch (e) {
      print('❌ Auth Check - Error: $e');
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onSignUpRequested(
    AuthSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    print('📝 Starting sign up process for: ${event.email}');
    try {
      final response = await authRepository.signUp(
        email: event.email,
        password: event.password,
        fullName: event.fullName,
      );

      print('📝 Sign up response: ${response.user != null ? 'Success' : 'Failed'}');
      print('📝 User ID: ${response.user?.id}');

      if (response.user != null) {
        final profile = await authRepository.getUserProfile(response.user!.id);
        print('📝 Profile loaded: $profile');
        emit(AuthAuthenticated(response.user!.id, profile: profile));
        print('✅ Sign up - Emitted Authenticated state');
      } else {
        print('❌ Sign up - No user returned');
        emit(AuthError('Sign up failed'));
      }
    } catch (e) {
      print('❌ Sign up - Error: $e');
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onSignInRequested(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    print('🔐 Starting sign in process for: ${event.email}');
    try {
      final response = await authRepository.signIn(
        email: event.email,
        password: event.password,
      );

      print('🔐 Sign in response: ${response.user != null ? 'Success' : 'Failed'}');
      print('🔐 User ID: ${response.user?.id}');

      if (response.user != null) {
        final profile = await authRepository.getUserProfile(response.user!.id);
        print('🔐 Profile loaded: $profile');
        emit(AuthAuthenticated(response.user!.id, profile: profile));
        print('✅ Sign in - Emitted Authenticated state');
      } else {
        print('❌ Sign in - No user returned');
        emit(AuthError('Sign in failed'));
      }
    } catch (e) {
      print('❌ Sign in - Error: $e');
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await authRepository.signOut();
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onProfileUpdateRequested(
    AuthProfileUpdateRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is! AuthAuthenticated) return;

    final currentState = state as AuthAuthenticated;
    try {
      await authRepository.updateUserProfile(
        userId: currentState.userId,
        username: event.username,
        fullName: event.fullName,
        avatarUrl: event.avatarUrl,
      );

      final updatedProfile = await authRepository.getUserProfile(currentState.userId);
      emit(AuthAuthenticated(currentState.userId, profile: updatedProfile));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onResetPasswordRequested(
    AuthResetPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await authRepository.resetPassword(event.email);
      emit(AuthPasswordResetSent());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}

