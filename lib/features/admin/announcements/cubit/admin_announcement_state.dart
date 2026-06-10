part of 'admin_announcement_cubit.dart';

enum AdminAnnouncementStatus { initial, loading, loaded, saving, error }

class AdminAnnouncementState extends Equatable {
  const AdminAnnouncementState({
    this.status = AdminAnnouncementStatus.initial,
    this.announcements = const [],
    this.waves = const [],
    this.errorMessage,
  });

  final AdminAnnouncementStatus status;
  final List<Announcement> announcements;
  final List<Wave> waves;
  final String? errorMessage;

  AdminAnnouncementState copyWith({
    AdminAnnouncementStatus? status,
    List<Announcement>? announcements,
    List<Wave>? waves,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AdminAnnouncementState(
      status: status ?? this.status,
      announcements: announcements ?? this.announcements,
      waves: waves ?? this.waves,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, announcements, waves, errorMessage];
}
