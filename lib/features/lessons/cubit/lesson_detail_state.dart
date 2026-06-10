import 'package:equatable/equatable.dart';

import '../../../shared/models/lesson_template.dart';
import '../../../shared/models/material_block.dart';
import '../../../shared/models/wave_lesson.dart';

enum LessonDetailStatus { initial, loading, loaded, error }

class LessonDetailState extends Equatable {
  const LessonDetailState({
    this.status = LessonDetailStatus.initial,
    this.waveLesson,
    this.lessonTemplate,
    this.materials = const [],
    this.isUnlocked = false,
    this.errorMessage,
  });

  final LessonDetailStatus status;
  final WaveLesson? waveLesson;
  final LessonTemplate? lessonTemplate;
  final List<MaterialBlock> materials;
  final bool isUnlocked;
  final String? errorMessage;

  LessonDetailState copyWith({
    LessonDetailStatus? status,
    WaveLesson? waveLesson,
    LessonTemplate? lessonTemplate,
    List<MaterialBlock>? materials,
    bool? isUnlocked,
    String? errorMessage,
  }) {
    return LessonDetailState(
      status: status ?? this.status,
      waveLesson: waveLesson ?? this.waveLesson,
      lessonTemplate: lessonTemplate ?? this.lessonTemplate,
      materials: materials ?? this.materials,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        waveLesson,
        lessonTemplate,
        materials,
        isUnlocked,
        errorMessage,
      ];
}
