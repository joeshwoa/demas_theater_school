import 'package:equatable/equatable.dart';

import 'lesson_template.dart';

class WaveLesson extends Equatable {
  const WaveLesson({
    required this.id,
    required this.waveId,
    required this.lessonTemplateId,
    required this.scheduledAt,
    this.isManuallyUnlocked = false,
    this.unlockedAt,
    this.lessonTemplate,
  });

  final String id;
  final String waveId;
  final String lessonTemplateId;
  final DateTime scheduledAt;
  final bool isManuallyUnlocked;
  final DateTime? unlockedAt;
  final LessonTemplate? lessonTemplate;

  bool isUnlockedAt(DateTime now) =>
      isManuallyUnlocked || !now.isBefore(scheduledAt);

  factory WaveLesson.fromJson(
    Map<String, dynamic> json, {
    LessonTemplate? lessonTemplate,
  }) {
    return WaveLesson(
      id: json['id'] as String,
      waveId: json['wave_id'] as String,
      lessonTemplateId: json['lesson_template_id'] as String,
      scheduledAt: DateTime.parse(json['scheduled_at'] as String),
      isManuallyUnlocked: json['is_manually_unlocked'] as bool? ?? false,
      unlockedAt: json['unlocked_at'] != null
          ? DateTime.parse(json['unlocked_at'] as String)
          : null,
      lessonTemplate: lessonTemplate ??
          (json['lesson_templates'] != null
              ? LessonTemplate.fromJson(
                  json['lesson_templates'] as Map<String, dynamic>,
                )
              : null),
    );
  }

  @override
  List<Object?> get props => [
        id,
        waveId,
        lessonTemplateId,
        scheduledAt,
        isManuallyUnlocked,
        unlockedAt,
        lessonTemplate,
      ];
}
