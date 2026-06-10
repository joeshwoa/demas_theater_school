import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/repositories/lesson_repository.dart';
import '../../../shared/repositories/wave_repository.dart';
import 'lesson_detail_state.dart';

class LessonDetailCubit extends Cubit<LessonDetailState> {
  LessonDetailCubit({
    required WaveRepository waveRepository,
    required LessonRepository lessonRepository,
  })  : _waveRepository = waveRepository,
        _lessonRepository = lessonRepository,
        super(const LessonDetailState());

  final WaveRepository _waveRepository;
  final LessonRepository _lessonRepository;

  Future<void> load(String waveLessonId) async {
    emit(state.copyWith(status: LessonDetailStatus.loading, errorMessage: null));

    try {
      final waveLesson = await _waveRepository.getWaveLessonById(waveLessonId);
      if (waveLesson == null) {
        emit(state.copyWith(
          status: LessonDetailStatus.error,
          errorMessage: 'Lesson not found',
        ));
        return;
      }

      final template = waveLesson.lessonTemplate ??
          await _lessonRepository.getLessonTemplate(waveLesson.lessonTemplateId);

      final materials = template != null
          ? await _lessonRepository.getMaterialBlocks(template.id)
          : <dynamic>[];

      final isUnlocked = waveLesson.isUnlockedAt(DateTime.now());

      emit(state.copyWith(
        status: LessonDetailStatus.loaded,
        waveLesson: waveLesson,
        lessonTemplate: template,
        materials: materials.cast(),
        isUnlocked: isUnlocked,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: LessonDetailStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}
