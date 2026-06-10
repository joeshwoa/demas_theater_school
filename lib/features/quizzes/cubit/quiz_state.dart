part of 'quiz_cubit.dart';

enum QuizViewStatus { initial, loading, loaded, inProgress, completed, saving, error }

class QuizQuestionWithOptions extends Equatable {
  const QuizQuestionWithOptions({
    required this.question,
    required this.options,
  });

  final QuizQuestion question;
  final List<QuizOption> options;

  @override
  List<Object?> get props => [question, options];
}

class QuizState extends Equatable {
  const QuizState({
    this.status = QuizViewStatus.initial,
    this.quiz,
    this.questions = const [],
    this.currentIndex = 0,
    this.selectedOptionId,
    this.answers = const {},
    this.remainingSeconds = 0,
    this.score = 0,
    this.errorMessage,
  });

  final QuizViewStatus status;
  final Quiz? quiz;
  final List<QuizQuestionWithOptions> questions;
  final int currentIndex;
  final String? selectedOptionId;
  final Map<String, String> answers;
  final int remainingSeconds;
  final double score;
  final String? errorMessage;

  QuizQuestionWithOptions? get currentQuestion =>
      questions.isEmpty || currentIndex >= questions.length
          ? null
          : questions[currentIndex];

  bool get isLastQuestion => currentIndex >= questions.length - 1;

  QuizState copyWith({
    QuizViewStatus? status,
    Quiz? quiz,
    List<QuizQuestionWithOptions>? questions,
    int? currentIndex,
    String? selectedOptionId,
    Map<String, String>? answers,
    int? remainingSeconds,
    double? score,
    String? errorMessage,
    bool clearSelection = false,
    bool clearError = false,
  }) {
    return QuizState(
      status: status ?? this.status,
      quiz: quiz ?? this.quiz,
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      selectedOptionId:
          clearSelection ? null : (selectedOptionId ?? this.selectedOptionId),
      answers: answers ?? this.answers,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      score: score ?? this.score,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        quiz,
        questions,
        currentIndex,
        selectedOptionId,
        answers,
        remainingSeconds,
        score,
        errorMessage,
      ];
}
