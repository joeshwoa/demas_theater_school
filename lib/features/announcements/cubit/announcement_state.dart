import 'package:equatable/equatable.dart';

import '../../../shared/models/announcement.dart';

enum AnnouncementStatus { initial, loading, loaded, error }

class AnnouncementState extends Equatable {
  const AnnouncementState({
    this.status = AnnouncementStatus.initial,
    this.announcements = const [],
    this.errorMessage,
  });

  final AnnouncementStatus status;
  final List<Announcement> announcements;
  final String? errorMessage;

  AnnouncementState copyWith({
    AnnouncementStatus? status,
    List<Announcement>? announcements,
    String? errorMessage,
  }) {
    return AnnouncementState(
      status: status ?? this.status,
      announcements: announcements ?? this.announcements,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, announcements, errorMessage];
}
