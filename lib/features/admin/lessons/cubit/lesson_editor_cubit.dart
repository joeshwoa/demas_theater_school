import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/models/enums.dart';
import '../../../../shared/models/lesson_template.dart';
import '../../../../shared/models/level_template.dart';
import '../../../../shared/models/material_block.dart';
import '../../../../shared/models/score_category.dart';
import '../../../../shared/repositories/lesson_repository.dart';
import '../../../../shared/repositories/level_repository.dart';
import '../../../../shared/repositories/score_repository.dart';
import '../../../../shared/repositories/storage_repository.dart';

part 'lesson_editor_state.dart';

class LessonEditorCubit extends Cubit<LessonEditorState> {
  LessonEditorCubit({
    required LessonRepository lessonRepository,
    required LevelRepository levelRepository,
    required StorageRepository storageRepository,
    required ScoreRepository scoreRepository,
  })  : _lessonRepository = lessonRepository,
        _levelRepository = levelRepository,
        _storageRepository = storageRepository,
        _scoreRepository = scoreRepository,
        super(const LessonEditorState());

  final LessonRepository _lessonRepository;
  final LevelRepository _levelRepository;
  final StorageRepository _storageRepository;
  final ScoreRepository _scoreRepository;

  Future<void> loadLessons() async {
    emit(state.copyWith(status: LessonEditorStatus.loading, clearError: true));
    try {
      final levels = await _levelRepository.getAll(activeOnly: false);
      final skillCategories =
          await _scoreRepository.getGlobalCategories(skillsOnly: true);
      final lessons = <LessonTemplate>[];
      for (final level in levels) {
        lessons.addAll(await _lessonRepository.getByLevel(level.id));
      }
      emit(state.copyWith(
        status: LessonEditorStatus.loaded,
        levels: levels,
        lessons: lessons,
        skillCategories: skillCategories,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: LessonEditorStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> loadLesson(String id) async {
    emit(state.copyWith(status: LessonEditorStatus.loading, clearError: true));
    try {
      final lesson = await _lessonRepository.getById(id);
      final blocks = await _lessonRepository.getMaterialBlocks(id);
      final skillCategories =
          await _scoreRepository.getGlobalCategories(skillsOnly: true);
      emit(state.copyWith(
        status: LessonEditorStatus.loaded,
        selectedLesson: lesson,
        materialBlocks: blocks,
        skillCategories: skillCategories,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: LessonEditorStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<bool> saveLesson({
    String? id,
    required String levelId,
    required String titleAr,
    required String titleEn,
    String? description,
    required int durationMinutes,
    required int defaultAttendancePoints,
    required int sortOrder,
    List<String> tags = const [],
    String? instructorName,
    bool isActive = true,
    bool gradingEnabled = true,
    List<String> categoryIds = const [],
  }) async {
    emit(state.copyWith(status: LessonEditorStatus.saving, clearError: true));
    try {
      final payload = {
        'level_id': levelId,
        'title_ar': titleAr,
        'title_en': titleEn,
        'description': description,
        'duration_minutes': durationMinutes,
        'default_attendance_points': defaultAttendancePoints,
        'sort_order': sortOrder,
        'tags': tags,
        'instructor_name': instructorName,
        'is_active': isActive,
        'grading_enabled': gradingEnabled,
      };
      LessonTemplate saved;
      if (id == null) {
        saved = await _lessonRepository.create(payload);
      } else {
        saved = await _lessonRepository.update(id, payload);
      }
      await _scoreRepository.setLessonCategories(
        saved.id,
        gradingEnabled ? categoryIds : [],
      );
      await loadLessons();
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: LessonEditorStatus.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<bool> deleteLesson(String id) async {
    emit(state.copyWith(status: LessonEditorStatus.saving, clearError: true));
    try {
      await _lessonRepository.delete(id);
      await loadLessons();
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: LessonEditorStatus.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<bool> addMaterialBlock({
    required String lessonId,
    required MaterialBlockType blockType,
    required Map<String, dynamic> payload,
    required int sortOrder,
  }) async {
    emit(state.copyWith(status: LessonEditorStatus.saving, clearError: true));
    try {
      await _lessonRepository.addMaterialBlock({
        'lesson_template_id': lessonId,
        'block_type': blockType.value,
        'payload': payload,
        'sort_order': sortOrder,
      });
      await loadLesson(lessonId);
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: LessonEditorStatus.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<String?> uploadMedia({
    required String lessonId,
    required String fileName,
    required Uint8List bytes,
    required bool isPdf,
  }) async {
    try {
      if (isPdf) {
        return await _storageRepository.uploadPdf(
          lessonId: lessonId,
          fileName: fileName,
          bytes: bytes,
        );
      }
      return await _storageRepository.uploadLessonMedia(
        lessonId: lessonId,
        fileName: fileName,
        bytes: bytes,
      );
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
      return null;
    }
  }
}
