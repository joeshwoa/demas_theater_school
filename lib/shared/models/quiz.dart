import 'package:equatable/equatable.dart';

class Quiz extends Equatable {
  const Quiz({
    required this.id,
    required this.lessonTemplateId,
    required this.titleAr,
    required this.titleEn,
    required this.timeLimitSeconds,
    required this.isRequired,
    required this.createdAt,
  });

  final String id;
  final String lessonTemplateId;
  final String titleAr;
  final String titleEn;
  final int timeLimitSeconds;
  final bool isRequired;
  final DateTime createdAt;

  factory Quiz.fromJson(Map<String, dynamic> json) {
    return Quiz(
      id: json['id'] as String,
      lessonTemplateId: json['lesson_template_id'] as String,
      titleAr: json['title_ar'] as String? ?? '',
      titleEn: json['title_en'] as String? ?? '',
      timeLimitSeconds: json['time_limit_seconds'] as int? ?? 900,
      isRequired: json['is_required'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'lesson_template_id': lessonTemplateId,
        'title_ar': titleAr,
        'title_en': titleEn,
        'time_limit_seconds': timeLimitSeconds,
        'is_required': isRequired,
        'created_at': createdAt.toIso8601String(),
      };

  @override
  List<Object?> get props =>
      [id, lessonTemplateId, titleAr, titleEn, timeLimitSeconds, isRequired, createdAt];
}
