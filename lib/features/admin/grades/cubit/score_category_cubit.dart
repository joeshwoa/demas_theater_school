import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/models/score_category.dart';
import '../../../../shared/models/wave.dart';
import '../../../../shared/repositories/score_repository.dart';
import '../../../../shared/repositories/wave_repository.dart';

part 'score_category_state.dart';

class ScoreCategoryCubit extends Cubit<ScoreCategoryState> {
  ScoreCategoryCubit({
    required ScoreRepository scoreRepository,
    required WaveRepository waveRepository,
  })  : _scoreRepository = scoreRepository,
        _waveRepository = waveRepository,
        super(const ScoreCategoryState());

  final ScoreRepository _scoreRepository;
  final WaveRepository _waveRepository;

  Future<void> load({String? waveId}) async {
    emit(state.copyWith(status: ScoreCategoryStatus.loading, clearError: true));
    try {
      final waves = await _waveRepository.getAll();
      final selectedWave = waveId ?? state.selectedWaveId;
      final global = await _scoreRepository.getGlobalCategories();
      final overrides = selectedWave != null
          ? await _scoreRepository.getWaveOverrides(selectedWave)
          : <ScoreCategory>[];
      final effective = selectedWave != null
          ? _scoreRepository.resolveCategoriesForWave(
              globalCategories: global,
              waveOverrides: overrides,
            )
          : global;
      emit(state.copyWith(
        status: ScoreCategoryStatus.loaded,
        waves: waves,
        globalCategories: global,
        waveOverrides: overrides,
        effectiveCategories: effective,
        selectedWaveId: selectedWave,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ScoreCategoryStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void selectWave(String? waveId) => load(waveId: waveId);

  Future<bool> createGlobalCategory({
    required String nameAr,
    required String nameEn,
    required double maxScore,
    required double weight,
  }) async {
    emit(state.copyWith(status: ScoreCategoryStatus.saving, clearError: true));
    try {
      await _scoreRepository.createCategory({
        'name_ar': nameAr,
        'name_en': nameEn,
        'max_score': maxScore,
        'weight': weight,
        'sort_order': state.globalCategories.length + 1,
      });
      await load(waveId: state.selectedWaveId);
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: ScoreCategoryStatus.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<bool> updateCategory(
    String id, {
    required String nameAr,
    required String nameEn,
    required double maxScore,
    required double weight,
  }) async {
    emit(state.copyWith(status: ScoreCategoryStatus.saving, clearError: true));
    try {
      await _scoreRepository.updateCategory(id, {
        'name_ar': nameAr,
        'name_en': nameEn,
        'max_score': maxScore,
        'weight': weight,
      });
      await load(waveId: state.selectedWaveId);
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: ScoreCategoryStatus.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<bool> createWaveOverride({
    required String baseCategoryId,
    required String nameAr,
    required String nameEn,
    required double maxScore,
    required double weight,
  }) async {
    final waveId = state.selectedWaveId;
    if (waveId == null) return false;
    emit(state.copyWith(status: ScoreCategoryStatus.saving, clearError: true));
    try {
      await _scoreRepository.createWaveOverride(
        waveId: waveId,
        baseCategoryId: baseCategoryId,
        nameAr: nameAr,
        nameEn: nameEn,
        maxScore: maxScore,
        weight: weight,
      );
      await load(waveId: waveId);
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: ScoreCategoryStatus.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<bool> deleteCategory(String id) async {
    emit(state.copyWith(status: ScoreCategoryStatus.saving, clearError: true));
    try {
      await _scoreRepository.deleteCategory(id);
      await load(waveId: state.selectedWaveId);
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: ScoreCategoryStatus.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }
}
