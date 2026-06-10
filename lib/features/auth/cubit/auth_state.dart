part of 'auth_cubit.dart';

sealed class AuthState {
  const AuthState();
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({
    required this.userId,
    required this.email,
    required this.role,
    this.profile,
  });

  final String userId;
  final String email;
  final UserRole role;
  final Profile? profile;

  bool get isAdmin => role == UserRole.admin;

  bool get needsProfileCompletion =>
      !isAdmin && (profile?.profileCompleted != true);
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

final class AuthError extends AuthState {
  const AuthError(this.message);

  final String message;
}
