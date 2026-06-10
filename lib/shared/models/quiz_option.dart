import 'package:equatable/equatable.dart';

class QuizOption extends Equatable {
  const QuizOption({
    required this.id,
    required this.questionId,
    required this.optionAr,
    required this.optionEn,
    required this.isCorrect,
    required this.sortOrder,
  });

  final String id;
  final String questionId;
  final String optionAr;
  final String optionEn;
  final bool isCorrect;
  final int sortOrder;

  factory QuizOption.fromJson(Map<String, dynamic> json) {
    return QuizOption(
      id: json['id'] as String,
      questionId: json['question_id'] as String,
      optionAr: json['option_ar'] as String,
      optionEn: json['option_en'] as String,
      isCorrect: json['is_correct'] as bool? ?? false,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'question_id': questionId,
        'option_ar': optionAr,
        'option_en': optionEn,
        'is_correct': isCorrect,
        'sort_order': sortOrder,
      };

  @override
  List<Object?> get props =>
      [id, questionId, optionAr, optionEn, isCorrect, sortOrder];
}
