import 'package:equatable/equatable.dart';

import 'score_category.dart';

class UserCategoryTotal extends Equatable {
  const UserCategoryTotal({
    required this.userId,
    required this.waveId,
    required this.categoryId,
    required this.totalScore,
    this.category,
    this.waveName,
  });

  final String userId;
  final String waveId;
  final String categoryId;
  final double totalScore;
  final ScoreCategory? category;
  final String? waveName;

  factory UserCategoryTotal.fromJson(Map<String, dynamic> json) {
    return UserCategoryTotal(
      userId: json['user_id'] as String,
      waveId: json['wave_id'] as String,
      categoryId: json['category_id'] as String,
      totalScore: (json['total_score'] as num).toDouble(),
      category: json['score_categories'] != null
          ? ScoreCategory.fromJson(
              json['score_categories'] as Map<String, dynamic>,
            )
          : null,
      waveName: json['wave_name'] as String?,
    );
  }

  @override
  List<Object?> get props =>
      [userId, waveId, categoryId, totalScore, category, waveName];
}

class UserLessonScoreBreakdown extends Equatable {
  const UserLessonScoreBreakdown({
    required this.userId,
    required this.waveId,
    required this.waveLessonId,
    required this.categoryId,
    required this.score,
    this.category,
  });

  final String userId;
  final String waveId;
  final String waveLessonId;
  final String categoryId;
  final double score;
  final ScoreCategory? category;

  factory UserLessonScoreBreakdown.fromJson(Map<String, dynamic> json) {
    return UserLessonScoreBreakdown(
      userId: json['user_id'] as String,
      waveId: json['wave_id'] as String,
      waveLessonId: json['wave_lesson_id'] as String,
      categoryId: json['category_id'] as String,
      score: (json['score'] as num).toDouble(),
      category: json['score_categories'] != null
          ? ScoreCategory.fromJson(
              json['score_categories'] as Map<String, dynamic>,
            )
          : null,
    );
  }

  @override
  List<Object?> get props =>
      [userId, waveId, waveLessonId, categoryId, score, category];
}
