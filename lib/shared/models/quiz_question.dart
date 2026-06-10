import 'package:equatable/equatable.dart';

class QuizQuestion extends Equatable {
  const QuizQuestion({
    required this.id,
    required this.quizId,
    required this.questionAr,
    required this.questionEn,
    this.contextAr,
    this.contextEn,
    required this.sortOrder,
    this.explanationAr,
    this.explanationEn,
    required this.createdAt,
  });

  final String id;
  final String quizId;
  final String questionAr;
  final String questionEn;
  final String? contextAr;
  final String? contextEn;
  final int sortOrder;
  final String? explanationAr;
  final String? explanationEn;
  final DateTime createdAt;

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'] as String,
      quizId: json['quiz_id'] as String,
      questionAr: json['question_ar'] as String,
      questionEn: json['question_en'] as String,
      contextAr: json['context_ar'] as String?,
      contextEn: json['context_en'] as String?,
      sortOrder: json['sort_order'] as int? ?? 0,
      explanationAr: json['explanation_ar'] as String?,
      explanationEn: json['explanation_en'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'quiz_id': quizId,
        'question_ar': questionAr,
        'question_en': questionEn,
        'context_ar': contextAr,
        'context_en': contextEn,
        'sort_order': sortOrder,
        'explanation_ar': explanationAr,
        'explanation_en': explanationEn,
        'created_at': createdAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [
        id,
        quizId,
        questionAr,
        questionEn,
        contextAr,
        contextEn,
        sortOrder,
        explanationAr,
        explanationEn,
        createdAt,
      ];
}
