import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/models/enums.dart';
import '../../../../shared/models/level_template.dart';
import '../../../../shared/models/profile.dart';
import '../../../../shared/models/wave.dart';
import '../../../../shared/models/wave_enrollment.dart';
import '../../../../shared/repositories/level_repository.dart';
import '../../../../shared/repositories/profile_repository.dart';
import '../../../../shared/repositories/wave_repository.dart';

part 'user_management_state.dart';

class UserManagementCubit extends Cubit<UserManagementState> {
  UserManagementCubit({
    required ProfileRepository profileRepository,
    required WaveRepository waveRepository,
    required LevelRepository levelRepository,
  })  : _profileRepository = profileRepository,
        _waveRepository = waveRepository,
        _levelRepository = levelRepository,
        super(const UserManagementState());

  final ProfileRepository _profileRepository;
  final WaveRepository _waveRepository;
  final LevelRepository _levelRepository;

  Map<String, UserEnrollmentInfo> _mapEnrollments(List<WaveEnrollment> all) {
    final map = <String, UserEnrollmentInfo>{};
    for (final e in all) {
      map.putIfAbsent(
        e.userId,
        () => UserEnrollmentInfo(
          waveId: e.waveId,
          waveName: e.waveName ?? e.waveId.substring(0, 8),
          levelId: e.currentLevelId,
          levelName: e.currentLevel?.titleEn ?? e.currentLevel?.titleAr,
        ),
      );
    }
    return map;
  }

  Future<void> loadUsers() async {
    emit(state.copyWith(
      status: UserManagementStatus.loading,
      clearError: true,
      lastEnrollSuccess: false,
    ));
    try {
      final profiles = await _profileRepository.getAllProfiles();
      final waves = await _waveRepository.getAll();
      final levels = await _levelRepository.getAll();
      final enrollments = await _waveRepository.getAllEnrollments();
      emit(state.copyWith(
        status: UserManagementStatus.loaded,
        profiles: profiles,
        waves: waves,
        levels: levels,
        enrollments: enrollments,
        enrollmentByUserId: _mapEnrollments(enrollments),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: UserManagementStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> loadUserDetail(String userId) async {
    emit(state.copyWith(
      status: UserManagementStatus.loading,
      clearError: true,
      lastProfileSaveSuccess: false,
      lastEnrollSuccess: false,
    ));
    try {
      final profile = await _profileRepository.getProfile(userId);
      final waves = await _waveRepository.getAll();
      final levels = await _levelRepository.getAll();
      final enrollments = await _waveRepository.getAllEnrollments();
      emit(state.copyWith(
        status: UserManagementStatus.loaded,
        selectedProfile: profile,
        waves: waves,
        levels: levels,
        enrollments: enrollments,
        enrollmentByUserId: _mapEnrollments(enrollments),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: UserManagementStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<bool> updateUserProfile({
    required String userId,
    required String fullName,
    int? age,
    String? address,
    String? phone,
    Gender? gender,
    UserRole? role,
    String? avatarUrl,
    bool? profileCompleted,
  }) async {
    emit(state.copyWith(
      status: UserManagementStatus.saving,
      clearError: true,
      lastProfileSaveSuccess: false,
    ));
    try {
      final updated = await _profileRepository.adminUpdateProfile(
        userId: userId,
        fullName: fullName,
        age: age,
        address: address,
        phone: phone,
        gender: gender,
        role: role,
        avatarUrl: avatarUrl,
        profileCompleted: profileCompleted,
      );
      final profiles = state.profiles.isEmpty
          ? await _profileRepository.getAllProfiles()
          : state.profiles
              .map((p) => p.id == userId ? updated : p)
              .toList();
      emit(state.copyWith(
        status: UserManagementStatus.loaded,
        selectedProfile: updated,
        profiles: profiles,
        lastProfileSaveSuccess: true,
        clearError: true,
      ));
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: UserManagementStatus.loaded,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<bool> enrollUser({
    required String waveId,
    required String userId,
    String? levelId,
  }) async {
    emit(state.copyWith(
      status: UserManagementStatus.saving,
      clearError: true,
      lastEnrollSuccess: false,
    ));
    try {
      await _waveRepository.enrollUser(
        waveId: waveId,
        userId: userId,
        currentLevelId: levelId,
      );
      final profiles = await _profileRepository.getAllProfiles();
      final waves = await _waveRepository.getAll();
      final levels = await _levelRepository.getAll();
      final enrollments = await _waveRepository.getAllEnrollments();
      emit(state.copyWith(
        status: UserManagementStatus.loaded,
        profiles: profiles,
        waves: waves,
        levels: levels,
        enrollments: enrollments,
        enrollmentByUserId: _mapEnrollments(enrollments),
        lastEnrollSuccess: true,
        clearError: true,
      ));
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: UserManagementStatus.loaded,
        errorMessage: e.toString(),
        lastEnrollSuccess: false,
      ));
      return false;
    }
  }

  Future<bool> createUser({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
  }) async {
    emit(state.copyWith(
      status: UserManagementStatus.saving,
      clearError: true,
      lastEnrollSuccess: false,
    ));
    try {
      await _profileRepository.createUserAsAdmin(
        email: email,
        password: password,
        fullName: fullName,
        role: role,
      );
      final profiles = await _profileRepository.getAllProfiles();
      final waves = await _waveRepository.getAll();
      final levels = await _levelRepository.getAll();
      final enrollments = await _waveRepository.getAllEnrollments();
      emit(state.copyWith(
        status: UserManagementStatus.loaded,
        profiles: profiles,
        waves: waves,
        levels: levels,
        enrollments: enrollments,
        enrollmentByUserId: _mapEnrollments(enrollments),
        clearError: true,
      ));
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: UserManagementStatus.loaded,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<bool> assignLevel({
    required String enrollmentId,
    required String levelId,
    required String userId,
  }) async {
    emit(state.copyWith(status: UserManagementStatus.saving, clearError: true));
    try {
      await _waveRepository.assignLevel(
        enrollmentId: enrollmentId,
        levelId: levelId,
      );
      await loadUserDetail(userId);
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: UserManagementStatus.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }
}
