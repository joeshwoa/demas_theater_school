import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/models/profile.dart';
import '../../../../shared/models/score_category.dart';
import '../../../../shared/models/user_lesson_score.dart';
import '../../../../shared/models/wave.dart';
import '../../../../shared/models/wave_lesson.dart';
import '../../../../shared/repositories/auth_repository.dart';
import '../../../../shared/repositories/profile_repository.dart';
import '../../../../shared/repositories/score_repository.dart';
import '../../../../shared/repositories/wave_repository.dart';

part 'lesson_grading_state.dart';

class LessonGradingCubit extends Cubit<LessonGradingState> {
  LessonGradingCubit({
    required ScoreRepository scoreRepository,
    required WaveRepository waveRepository,
    required ProfileRepository profileRepository,
    required AuthRepository authRepository,
  })  : _scoreRepository = scoreRepository,
        _waveRepository = waveRepository,
        _profileRepository = profileRepository,
        _authRepository = authRepository,
        super(const LessonGradingState());

  final ScoreRepository _scoreRepository;
  final WaveRepository _waveRepository;
  final ProfileRepository _profileRepository;
  final AuthRepository _authRepository;

  Future<void> load({String? waveId}) async {
    emit(state.copyWith(status: LessonGradingStatus.loading, clearError: true));
    try {
      final waves = await _waveRepository.getAll();
      final selectedWave = waveId ?? waves.firstOrNull?.id;
      if (selectedWave == null) {
        emit(state.copyWith(status: LessonGradingStatus.loaded, waves: waves));
        return;
      }

      final waveLessons = await _waveRepository.getWaveLessons(selectedWave);
      final gradableLessons = waveLessons
          .where((wl) => wl.lessonTemplate?.gradingEnabled ?? true)
          .toList();
      final profiles = await _profileRepository.getAllProfiles();
      final categories = await _scoreRepository.getEffectiveCategories(selectedWave);

      emit(state.copyWith(
        status: LessonGradingStatus.loaded,
        waves: waves,
        waveLessons: gradableLessons,
        profiles: profiles,
        categories: categories,
        selectedWaveId: selectedWave,
        selectedWaveLessonId: gradableLessons.firstOrNull?.id,
        selectedUserId: profiles.firstOrNull?.id,
      ));

      if (state.selectedWaveLessonId != null && state.selectedUserId != null) {
        await _loadScoresForSelection();
      }
    } catch (e) {
      emit(state.copyWith(
        status: LessonGradingStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> selectWave(String waveId) => load(waveId: waveId);

  Future<void> selectLesson(String waveLessonId) async {
    emit(state.copyWith(selectedWaveLessonId: waveLessonId));
    await _loadScoresForSelection();
  }

  Future<void> selectUser(String userId) async {
    emit(state.copyWith(selectedUserId: userId));
    await _loadScoresForSelection();
  }

  Future<void> _loadScoresForSelection() async {
    final waveLessonId = state.selectedWaveLessonId;
    final userId = state.selectedUserId;
    if (waveLessonId == null || userId == null) return;

    final scores = await _scoreRepository.getLessonScores(
      waveLessonId: waveLessonId,
      userId: userId,
    );
    emit(state.copyWith(lessonScores: scores));
  }

  List<ScoreCategory> categoriesForSelectedLesson() {
    final wl = state.selectedWaveLesson;
    if (wl?.lessonTemplate == null) return [];
    final lesson = wl!.lessonTemplate!;
    if (!lesson.gradingEnabled) return [];
    final globalIds = lesson.categoryIds.toSet();
    return state.categories.where((c) {
      if (c.isAttendance) return false;
      final globalId = c.baseCategoryId ?? c.id;
      return globalIds.contains(globalId);
    }).toList();
  }

  String globalCategoryIdFor(ScoreCategory category) =>
      category.baseCategoryId ?? category.id;

  Future<bool> saveScore({
    required String categoryId,
    required double score,
    String? notes,
  }) async {
    final waveLessonId = state.selectedWaveLessonId;
    final userId = state.selectedUserId;
    if (waveLessonId == null || userId == null) return false;

    emit(state.copyWith(status: LessonGradingStatus.saving, clearError: true));
    try {
      await _scoreRepository.upsertLessonScore(
        userId: userId,
        waveLessonId: waveLessonId,
        categoryId: categoryId,
        score: score,
        notes: notes,
        gradedBy: _authRepository.currentUser?.id,
      );
      await _loadScoresForSelection();
      emit(state.copyWith(status: LessonGradingStatus.loaded));
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: LessonGradingStatus.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }
}
