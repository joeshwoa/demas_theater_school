import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/models/enums.dart';
import '../../../shared/models/profile.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/invitation_repository.dart';
import '../../../shared/repositories/profile_repository.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required AuthRepository authRepository,
    required ProfileRepository profileRepository,
    required InvitationRepository invitationRepository,
  })  : _authRepository = authRepository,
        _profileRepository = profileRepository,
        _invitationRepository = invitationRepository,
        super(const AuthInitial());

  final AuthRepository _authRepository;
  final ProfileRepository _profileRepository;
  final InvitationRepository _invitationRepository;

  Future<void> checkSession() async {
    emit(const AuthLoading());
    final user = _authRepository.currentUser;
    if (user == null) {
      emit(const AuthUnauthenticated());
      return;
    }
    await _emitAuthenticated(user);
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      final response = await _authRepository.signIn(
        email: email.trim(),
        password: password,
      );
      final user = response.user;
      if (user == null) {
        emit(const AuthError('invalid_credentials'));
        return;
      }
      await _emitAuthenticated(user);
    } on AuthException {
      emit(const AuthError('invalid_credentials'));
    } catch (_) {
      emit(const AuthError('error'));
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required String invitationCode,
  }) async {
    emit(const AuthLoading());
    try {
      final invitation = await _invitationRepository.validateCode(invitationCode.trim());
      if (invitation == null) {
        emit(const AuthError('invalid_invitation'));
        return;
      }

      final response = await _authRepository.signUp(
        email: email.trim(),
        password: password,
        fullName: fullName.trim(),
      );
      final user = response.user;
      if (user == null) {
        emit(const AuthError('error'));
        return;
      }

      final used = await _invitationRepository.useInvitationCode(
        invitationCode.trim(),
        user.id,
      );
      if (!used) {
        await _authRepository.signOut();
        emit(const AuthError('invalid_invitation'));
        return;
      }

      await _emitAuthenticated(user);
    } on AuthException catch (e) {
      emit(AuthError(e.message));
    } catch (_) {
      emit(const AuthError('error'));
    }
  }

  Future<void> logout() async {
    await _authRepository.signOut();
    emit(const AuthUnauthenticated());
  }

  Future<void> refreshProfile() async {
    final state = this.state;
    if (state is! AuthAuthenticated) return;
    final profile = await _profileRepository.getProfile(state.userId);
    emit(AuthAuthenticated(
      userId: state.userId,
      email: state.email,
      role: state.role,
      profile: profile,
    ));
  }

  Future<void> _emitAuthenticated(User user) async {
    final role = _authRepository.getRoleFromUser(user);
    Profile? profile;
    try {
      profile = await _profileRepository.getProfile(user.id);
    } catch (_) {
      profile = null;
    }
    emit(AuthAuthenticated(
      userId: user.id,
      email: user.email ?? '',
      role: role,
      profile: profile,
    ));
  }
}
