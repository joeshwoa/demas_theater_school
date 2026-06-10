import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/models/attendance_record.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/lesson_template.dart';
import '../../../../shared/models/profile.dart';
import '../../../../shared/models/wave.dart';
import '../../../../shared/models/wave_lesson.dart';
import '../../../../shared/repositories/attendance_repository.dart';
import '../../../../shared/repositories/lesson_repository.dart';
import '../../../../shared/repositories/profile_repository.dart';
import '../../../../shared/repositories/wave_repository.dart';

part 'attendance_scan_state.dart';

class AttendanceScanCubit extends Cubit<AttendanceScanState> {
  AttendanceScanCubit({
    required WaveRepository waveRepository,
    required AttendanceRepository attendanceRepository,
    required ProfileRepository profileRepository,
    required LessonRepository lessonRepository,
  })  : _waveRepository = waveRepository,
        _attendanceRepository = attendanceRepository,
        _profileRepository = profileRepository,
        _lessonRepository = lessonRepository,
        super(const AttendanceScanState());

  final WaveRepository _waveRepository;
  final AttendanceRepository _attendanceRepository;
  final ProfileRepository _profileRepository;
  final LessonRepository _lessonRepository;

  Future<void> loadWaves() async {
    emit(state.copyWith(
      status: AttendanceScanStatus.loading,
      clearError: true,
    ));
    try {
      final waves = await _waveRepository.getAll();
      emit(state.copyWith(
        status: AttendanceScanStatus.loaded,
        waves: waves,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AttendanceScanStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> selectWave(String waveId) async {
    emit(state.copyWith(
      status: AttendanceScanStatus.loading,
      selectedWaveId: waveId,
      clearResult: true,
    ));
    try {
      final waveLessons = await _waveRepository.getWaveLessons(waveId);
      final templates = <LessonTemplate>[];
      for (final wl in waveLessons) {
        final t = await _lessonRepository.getById(wl.lessonTemplateId);
        if (t != null) templates.add(t);
      }
      emit(state.copyWith(
        status: AttendanceScanStatus.loaded,
        waveLessons: waveLessons,
        lessonTemplates: templates,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AttendanceScanStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> selectWaveLesson(String waveLessonId) async {
    emit(state.copyWith(
      selectedWaveLessonId: waveLessonId,
      clearResult: true,
    ));
    try {
      final records =
          await _attendanceRepository.getByWaveLesson(waveLessonId);
      emit(state.copyWith(recentRecords: records));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> scanQr(String qrToken) async {
    final waveLessonId = state.selectedWaveLessonId;
    if (waveLessonId == null) return;

    emit(state.copyWith(
      status: AttendanceScanStatus.scanning,
      clearResult: true,
      clearError: true,
    ));

    try {
      final result = await _attendanceRepository.recordByQr(
        qrToken: qrToken,
        waveLessonId: waveLessonId,
      );

      if (result['success'] == true) {
        Profile? profile;
        final userId = result['user_id'] as String?;
        if (userId != null) {
          profile = await _profileRepository.getProfile(userId);
        }

        emit(state.copyWith(
          status: AttendanceScanStatus.result,
          scanResult: AttendanceScanResult(
            success: true,
            status: AttendanceStatus.fromString(result['status'] as String?),
            attendancePoints: result['attendance_points'] as int?,
            minutesLate: result['minutes_late'] as int?,
            userId: userId,
            profile: profile,
          ),
        ));
        await selectWaveLesson(waveLessonId);
      } else {
        emit(state.copyWith(
          status: AttendanceScanStatus.result,
          scanResult: AttendanceScanResult(
            success: false,
            error: result['error'] as String? ?? 'unknown',
          ),
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: AttendanceScanStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void clearScanResult() {
    emit(state.copyWith(clearResult: true, status: AttendanceScanStatus.loaded));
  }
}
