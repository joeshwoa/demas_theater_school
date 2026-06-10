import 'package:equatable/equatable.dart';

class UserLessonScore extends Equatable {
  const UserLessonScore({
    required this.id,
    required this.userId,
    required this.waveLessonId,
    required this.categoryId,
    required this.score,
    this.notes,
    this.gradedBy,
    required this.gradedAt,
  });

  final String id;
  final String userId;
  final String waveLessonId;
  final String categoryId;
  final double score;
  final String? notes;
  final String? gradedBy;
  final DateTime gradedAt;

  factory UserLessonScore.fromJson(Map<String, dynamic> json) {
    return UserLessonScore(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      waveLessonId: json['wave_lesson_id'] as String,
      categoryId: json['category_id'] as String,
      score: (json['score'] as num).toDouble(),
      notes: json['notes'] as String?,
      gradedBy: json['graded_by'] as String?,
      gradedAt: DateTime.parse(json['graded_at'] as String),
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        waveLessonId,
        categoryId,
        score,
        notes,
        gradedBy,
        gradedAt,
      ];
}
