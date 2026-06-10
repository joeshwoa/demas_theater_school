part of 'user_management_cubit.dart';

enum UserManagementStatus { initial, loading, loaded, saving, error }

class UserEnrollmentInfo extends Equatable {
  const UserEnrollmentInfo({
    required this.waveId,
    required this.waveName,
    this.levelId,
    this.levelName,
  });

  final String waveId;
  final String waveName;
  final String? levelId;
  final String? levelName;

  @override
  List<Object?> get props => [waveId, waveName, levelId, levelName];
}

class UserManagementState extends Equatable {
  const UserManagementState({
    this.status = UserManagementStatus.initial,
    this.profiles = const [],
    this.waves = const [],
    this.levels = const [],
    this.selectedProfile,
    this.enrollments = const [],
    this.enrollmentByUserId = const {},
    this.lastEnrollSuccess = false,
    this.lastProfileSaveSuccess = false,
    this.errorMessage,
  });

  final UserManagementStatus status;
  final List<Profile> profiles;
  final List<Wave> waves;
  final List<LevelTemplate> levels;
  final Profile? selectedProfile;
  final List<WaveEnrollment> enrollments;
  final Map<String, UserEnrollmentInfo> enrollmentByUserId;
  final bool lastEnrollSuccess;
  final bool lastProfileSaveSuccess;
  final String? errorMessage;

  UserManagementState copyWith({
    UserManagementStatus? status,
    List<Profile>? profiles,
    List<Wave>? waves,
    List<LevelTemplate>? levels,
    Profile? selectedProfile,
    List<WaveEnrollment>? enrollments,
    Map<String, UserEnrollmentInfo>? enrollmentByUserId,
    bool? lastEnrollSuccess,
    bool? lastProfileSaveSuccess,
    String? errorMessage,
    bool clearError = false,
  }) {
    return UserManagementState(
      status: status ?? this.status,
      profiles: profiles ?? this.profiles,
      waves: waves ?? this.waves,
      levels: levels ?? this.levels,
      selectedProfile: selectedProfile ?? this.selectedProfile,
      enrollments: enrollments ?? this.enrollments,
      enrollmentByUserId: enrollmentByUserId ?? this.enrollmentByUserId,
      lastEnrollSuccess: lastEnrollSuccess ?? this.lastEnrollSuccess,
      lastProfileSaveSuccess:
          lastProfileSaveSuccess ?? this.lastProfileSaveSuccess,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        profiles,
        waves,
        levels,
        selectedProfile,
        enrollments,
        enrollmentByUserId,
        lastEnrollSuccess,
        lastProfileSaveSuccess,
        errorMessage,
      ];
}
