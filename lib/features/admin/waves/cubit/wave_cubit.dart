import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/models/enums.dart';
import '../../../../shared/models/lesson_template.dart';
import '../../../../shared/models/wave.dart';
import '../../../../shared/models/wave_lesson.dart';
import '../../../../shared/repositories/auth_repository.dart';
import '../../../../shared/repositories/lesson_repository.dart';
import '../../../../shared/repositories/level_repository.dart';
import '../../../../shared/repositories/wave_repository.dart';

part 'wave_state.dart';

class WaveCubit extends Cubit<WaveState> {
  WaveCubit({
    required WaveRepository waveRepository,
    required LevelRepository levelRepository,
    required LessonRepository lessonRepository,
    required AuthRepository authRepository,
  })  : _waveRepository = waveRepository,
        _levelRepository = levelRepository,
        _lessonRepository = lessonRepository,
        _authRepository = authRepository,
        super(const WaveState());

  final WaveRepository _waveRepository;
  final LevelRepository _levelRepository;
  final LessonRepository _lessonRepository;
  final AuthRepository _authRepository;

  Future<void> loadWaves() async {
    emit(state.copyWith(status: WaveStatusView.loading, clearError: true));
    try {
      final waves = await _waveRepository.getAll();
      emit(state.copyWith(status: WaveStatusView.loaded, waves: waves));
    } catch (e) {
      emit(state.copyWith(
        status: WaveStatusView.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> loadWaveDetail(String waveId) async {
    emit(state.copyWith(status: WaveStatusView.loading, clearError: true));
    try {
      final wave = await _waveRepository.getById(waveId);
      final waveLessons = await _waveRepository.getWaveLessons(waveId);
      final levels = await _levelRepository.getAll();
      final templates = <LessonTemplate>[];
      for (final level in levels) {
        templates.addAll(await _lessonRepository.getByLevel(level.id));
      }
      emit(state.copyWith(
        status: WaveStatusView.loaded,
        selectedWave: wave,
        waveLessons: waveLessons,
        lessonTemplates: templates,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: WaveStatusView.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<bool> createWave({
    required String name,
    String? description,
    WaveStatus status = WaveStatus.draft,
  }) async {
    emit(state.copyWith(status: WaveStatusView.saving, clearError: true));
    try {
      await _waveRepository.create({
        'name': name,
        if (description != null && description.isNotEmpty)
          'description': description,
        'status': status.value,
      });
      await loadWaves();
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: WaveStatusView.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<bool> updateWave({
    required String id,
    required String name,
    String? description,
    required WaveStatus status,
  }) async {
    emit(state.copyWith(status: WaveStatusView.saving, clearError: true));
    try {
      await _waveRepository.update(id, {
        'name': name,
        'description': description,
        'status': status.value,
      });
      await loadWaves();
      if (state.selectedWave?.id == id) {
        await loadWaveDetail(id);
      }
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: WaveStatusView.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<bool> scheduleLesson({
    required String waveId,
    required String lessonTemplateId,
    required DateTime scheduledAt,
  }) async {
    emit(state.copyWith(status: WaveStatusView.saving, clearError: true));
    try {
      await _waveRepository.scheduleLesson(
        waveId: waveId,
        lessonTemplateId: lessonTemplateId,
        scheduledAt: scheduledAt,
      );
      await loadWaveDetail(waveId);
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: WaveStatusView.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<void> toggleManualUnlock(String waveLessonId, bool unlocked) async {
    if (!unlocked) return;
    final adminId = _authRepository.currentUser?.id;
    if (adminId == null) return;

    emit(state.copyWith(status: WaveStatusView.saving, clearError: true));
    try {
      await _waveRepository.unlockLesson(waveLessonId, adminId);
      final waveId = state.selectedWave?.id;
      if (waveId != null) {
        await loadWaveDetail(waveId);
      }
    } catch (e) {
      emit(state.copyWith(
        status: WaveStatusView.error,
        errorMessage: e.toString(),
      ));
    }
  }
}
