import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/models/announcement.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/wave.dart';
import '../../../../shared/repositories/announcement_repository.dart';
import '../../../../shared/repositories/auth_repository.dart';
import '../../../../shared/repositories/wave_repository.dart';

part 'admin_announcement_state.dart';

class AdminAnnouncementCubit extends Cubit<AdminAnnouncementState> {
  AdminAnnouncementCubit({
    required AnnouncementRepository announcementRepository,
    required WaveRepository waveRepository,
    required AuthRepository authRepository,
  })  : _announcementRepository = announcementRepository,
        _waveRepository = waveRepository,
        _authRepository = authRepository,
        super(const AdminAnnouncementState());

  final AnnouncementRepository _announcementRepository;
  final WaveRepository _waveRepository;
  final AuthRepository _authRepository;

  Future<void> loadAnnouncements() async {
    emit(state.copyWith(
      status: AdminAnnouncementStatus.loading,
      clearError: true,
    ));
    try {
      final announcements = await _announcementRepository.getAnnouncements();
      final waves = await _waveRepository.getAll();
      emit(state.copyWith(
        status: AdminAnnouncementStatus.loaded,
        announcements: announcements,
        waves: waves,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AdminAnnouncementStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<bool> saveAnnouncement({
    String? id,
    required String titleAr,
    required String titleEn,
    required String bodyAr,
    required String bodyEn,
    String? waveId,
    AnnouncementPriority priority = AnnouncementPriority.normal,
    DateTime? expiresAt,
  }) async {
    emit(state.copyWith(
      status: AdminAnnouncementStatus.saving,
      clearError: true,
    ));
    try {
      final payload = {
        'title_ar': titleAr,
        'title_en': titleEn,
        'body_ar': bodyAr,
        'body_en': bodyEn,
        'wave_id': waveId,
        'priority': priority.value,
        'created_by': _authRepository.currentUser?.id,
        if (expiresAt != null) 'expires_at': expiresAt.toIso8601String(),
      };
      if (id == null) {
        await _announcementRepository.create(payload);
      } else {
        await _announcementRepository.update(id, payload);
      }
      await loadAnnouncements();
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: AdminAnnouncementStatus.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<void> deleteAnnouncement(String id) async {
    emit(state.copyWith(
      status: AdminAnnouncementStatus.saving,
      clearError: true,
    ));
    try {
      await _announcementRepository.delete(id);
      await loadAnnouncements();
    } catch (e) {
      emit(state.copyWith(
        status: AdminAnnouncementStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}
