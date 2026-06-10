import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/models/attendance_record.dart';
import '../../../../shared/models/level_template.dart';
import '../../../../shared/models/profile.dart';
import '../../../../shared/models/score_category.dart';
import '../../../../shared/models/user_lesson_score.dart';
import '../../../../shared/models/wave.dart';
import '../../../../shared/repositories/level_repository.dart';
import '../../../../shared/repositories/profile_repository.dart';
import '../../../../shared/repositories/report_repository.dart';
import '../../../../shared/repositories/wave_repository.dart';

part 'reports_state.dart';

class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit({
    required ReportRepository reportRepository,
    required WaveRepository waveRepository,
    required LevelRepository levelRepository,
    required ProfileRepository profileRepository,
  })  : _reportRepository = reportRepository,
        _waveRepository = waveRepository,
        _levelRepository = levelRepository,
        _profileRepository = profileRepository,
        super(const ReportsState());

  final ReportRepository _reportRepository;
  final WaveRepository _waveRepository;
  final LevelRepository _levelRepository;
  final ProfileRepository _profileRepository;

  Future<void> loadFilterOptions() async {
    emit(state.copyWith(status: ReportsStatus.loading, clearError: true));
    try {
      final waves = await _waveRepository.getAll();
      final levels = await _levelRepository.getAll();
      final profiles = await _profileRepository.getAllProfiles();
      final waveId = waves.firstOrNull?.id;
      final categories =
          waveId != null ? await _reportRepository.getWaveCategories(waveId) : <ScoreCategory>[];
      emit(state.copyWith(
        status: ReportsStatus.loaded,
        waves: waves,
        levels: levels,
        profiles: profiles,
        categories: categories,
        filters: state.filters.copyWith(waveId: waveId),
      ));
      if (waves.isNotEmpty) {
        await applyFilters();
      }
    } catch (e) {
      emit(state.copyWith(
        status: ReportsStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void updateFilters(ReportFilters filters) {
    emit(state.copyWith(filters: filters));
  }

  Future<void> applyFilters() async {
    final waveId = state.filters.waveId;
    if (waveId == null) return;

    emit(state.copyWith(status: ReportsStatus.loading, clearError: true));
    try {
      final categories = await _reportRepository.getWaveCategories(waveId);
      var rankings = await _reportRepository.getWaveRankings(
        waveId,
        categoryId: state.filters.categoryId,
      );
      var attendance = await _reportRepository.getWaveAttendance(waveId);
      var lessonScores = await _reportRepository.getWaveLessonScores(waveId);
      final stats = await _reportRepository.getWaveStats(waveId);

      if (state.filters.userId != null) {
        rankings = rankings
            .where((r) => r.userId == state.filters.userId)
            .toList();
        attendance = attendance
            .where((a) => a.userId == state.filters.userId)
            .toList();
        lessonScores = lessonScores
            .where((g) => g.userId == state.filters.userId)
            .toList();
      }

      if (state.filters.startDate != null) {
        attendance = attendance
            .where((a) => !a.scannedAt.isBefore(state.filters.startDate!))
            .toList();
        lessonScores = lessonScores
            .where((g) => !g.gradedAt.isBefore(state.filters.startDate!))
            .toList();
      }

      if (state.filters.endDate != null) {
        attendance = attendance
            .where((a) => !a.scannedAt.isAfter(state.filters.endDate!))
            .toList();
        lessonScores = lessonScores
            .where((g) => !g.gradedAt.isAfter(state.filters.endDate!))
            .toList();
      }

      emit(state.copyWith(
        status: ReportsStatus.loaded,
        categories: categories,
        rankings: rankings,
        attendance: attendance,
        lessonScores: lessonScores,
        waveStats: stats,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ReportsStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}
