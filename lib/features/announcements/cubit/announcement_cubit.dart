import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/repositories/announcement_repository.dart';
import '../../../shared/repositories/wave_repository.dart';
import 'announcement_state.dart';

class AnnouncementCubit extends Cubit<AnnouncementState> {
  AnnouncementCubit({
    required AnnouncementRepository announcementRepository,
    required WaveRepository waveRepository,
    required String userId,
  })  : _announcementRepository = announcementRepository,
        _waveRepository = waveRepository,
        _userId = userId,
        super(const AnnouncementState());

  final AnnouncementRepository _announcementRepository;
  final WaveRepository _waveRepository;
  final String _userId;

  Future<void> load() async {
    emit(state.copyWith(
      status: AnnouncementStatus.loading,
      errorMessage: null,
    ));

    try {
      final enrollment = await _waveRepository.getActiveEnrollment(_userId);
      final announcements = await _announcementRepository.getAnnouncements(
        waveId: enrollment?.waveId,
      );
      emit(state.copyWith(
        status: AnnouncementStatus.loaded,
        announcements: announcements,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AnnouncementStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}
