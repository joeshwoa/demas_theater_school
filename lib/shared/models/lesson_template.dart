import 'package:equatable/equatable.dart';

class LessonTemplate extends Equatable {
  const LessonTemplate({
    required this.id,
    required this.levelId,
    required this.titleAr,
    required this.titleEn,
    this.description,
    this.thumbnailUrl,
    this.durationMinutes = 60,
    this.sortOrder = 0,
    this.defaultAttendancePoints = 10,
    this.tags = const [],
    this.instructorName,
    this.instructorAvatarUrl,
    this.isActive = true,
    this.gradingEnabled = true,
    this.categoryIds = const [],
  });

  final String id;
  final String levelId;
  final String titleAr;
  final String titleEn;
  final String? description;
  final String? thumbnailUrl;
  final int durationMinutes;
  final int sortOrder;
  final int defaultAttendancePoints;
  final List<String> tags;
  final String? instructorName;
  final String? instructorAvatarUrl;
  final bool isActive;
  final bool gradingEnabled;
  final List<String> categoryIds;

  String titleFor(String locale) => locale.startsWith('ar') ? titleAr : titleEn;

  factory LessonTemplate.fromJson(Map<String, dynamic> json) {
    return LessonTemplate(
      id: json['id'] as String,
      levelId: json['level_id'] as String,
      titleAr: json['title_ar'] as String,
      titleEn: json['title_en'] as String,
      description: json['description'] as String?,
      thumbnailUrl: json['thumbnail_url'] as String?,
      durationMinutes: json['duration_minutes'] as int? ?? 60,
      sortOrder: json['sort_order'] as int? ?? 0,
      defaultAttendancePoints:
          json['default_attendance_points'] as int? ?? 10,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? const [],
      instructorName: json['instructor_name'] as String?,
      instructorAvatarUrl: json['instructor_avatar_url'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      gradingEnabled: json['grading_enabled'] as bool? ?? true,
      categoryIds: (json['category_ids'] as List<dynamic>?)
              ?.cast<String>() ??
          const [],
    );
  }

  @override
  List<Object?> get props => [
        id,
        levelId,
        titleAr,
        titleEn,
        description,
        thumbnailUrl,
        durationMinutes,
        sortOrder,
        defaultAttendancePoints,
        tags,
        instructorName,
        instructorAvatarUrl,
        isActive,
        gradingEnabled,
        categoryIds,
      ];
}
