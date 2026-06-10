import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/models/level_template.dart';
import '../../../../shared/repositories/level_repository.dart';

part 'level_state.dart';

class LevelCubit extends Cubit<LevelState> {
  LevelCubit({required LevelRepository levelRepository})
      : _levelRepository = levelRepository,
        super(const LevelState());

  final LevelRepository _levelRepository;

  Future<void> loadLevels({bool activeOnly = false}) async {
    emit(state.copyWith(status: LevelViewStatus.loading, clearError: true));
    try {
      final levels = await _levelRepository.getAll(activeOnly: activeOnly);
      emit(state.copyWith(status: LevelViewStatus.loaded, levels: levels));
    } catch (e) {
      emit(state.copyWith(
        status: LevelViewStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> loadLevel(String id) async {
    emit(state.copyWith(status: LevelViewStatus.loading, clearError: true));
    try {
      final level = await _levelRepository.getById(id);
      emit(state.copyWith(
        status: LevelViewStatus.loaded,
        selectedLevel: level,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: LevelViewStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<bool> saveLevel({
    String? id,
    required String titleAr,
    required String titleEn,
    String? description,
    required int sortOrder,
    bool isActive = true,
  }) async {
    emit(state.copyWith(status: LevelViewStatus.saving, clearError: true));
    try {
      final payload = {
        'title_ar': titleAr,
        'title_en': titleEn,
        'description': description,
        'sort_order': sortOrder,
        'is_active': isActive,
      };
      if (id == null) {
        await _levelRepository.create(payload);
      } else {
        await _levelRepository.update(id, payload);
      }
      await loadLevels(activeOnly: false);
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: LevelViewStatus.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<bool> deleteLevel(String id) async {
    emit(state.copyWith(status: LevelViewStatus.saving, clearError: true));
    try {
      await _levelRepository.delete(id);
      await loadLevels(activeOnly: false);
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: LevelViewStatus.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }
}
