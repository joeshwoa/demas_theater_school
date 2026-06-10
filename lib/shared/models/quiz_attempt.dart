import 'package:equatable/equatable.dart';

class QuizAttempt extends Equatable {
  const QuizAttempt({
    required this.id,
    required this.userId,
    required this.quizId,
    required this.waveId,
    required this.score,
    required this.answers,
    this.completedAt,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String quizId;
  final String waveId;
  final double score;
  final List<dynamic> answers;
  final DateTime? completedAt;
  final DateTime createdAt;

  factory QuizAttempt.fromJson(Map<String, dynamic> json) {
    return QuizAttempt(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      quizId: json['quiz_id'] as String,
      waveId: json['wave_id'] as String,
      score: (json['score'] as num?)?.toDouble() ?? 0,
      answers: json['answers'] as List<dynamic>? ?? [],
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'quiz_id': quizId,
        'wave_id': waveId,
        'score': score,
        'answers': answers,
        'completed_at': completedAt?.toIso8601String(),
        'created_at': createdAt.toIso8601String(),
      };

  @override
  List<Object?> get props =>
      [id, userId, quizId, waveId, score, answers, completedAt, createdAt];
}
