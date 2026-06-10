import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/models/quiz.dart';
import '../../../shared/models/quiz_option.dart';
import '../../../shared/models/quiz_question.dart';
import '../../../shared/repositories/quiz_repository.dart';

part 'quiz_state.dart';

class QuizCubit extends Cubit<QuizState> {
  QuizCubit({required QuizRepository quizRepository})
      : _quizRepository = quizRepository,
        super(const QuizState());

  final QuizRepository _quizRepository;
  Timer? _timer;

  Future<void> loadQuizById(String quizId) async {
    emit(state.copyWith(status: QuizViewStatus.loading, clearError: true));
    try {
      final quiz = await _quizRepository.getById(quizId);
      if (quiz == null) {
        emit(state.copyWith(status: QuizViewStatus.loaded));
        return;
      }
      await _loadQuestionsForQuiz(quiz);
    } catch (e) {
      emit(state.copyWith(
        status: QuizViewStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> loadQuizForLesson(String lessonTemplateId) async {
    emit(state.copyWith(status: QuizViewStatus.loading, clearError: true));
    try {
      final quiz = await _quizRepository.getByLesson(lessonTemplateId);
      if (quiz == null) {
        emit(state.copyWith(status: QuizViewStatus.loaded));
        return;
      }
      await _loadQuestionsForQuiz(quiz);
    } catch (e) {
      emit(state.copyWith(
        status: QuizViewStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _loadQuestionsForQuiz(Quiz quiz) async {
    final questions = await _quizRepository.getQuestions(quiz.id);
    final withOptions = <QuizQuestionWithOptions>[];
    for (final q in questions) {
      final options = await _quizRepository.getOptions(q.id);
      withOptions.add(QuizQuestionWithOptions(question: q, options: options));
    }
    emit(state.copyWith(
      status: QuizViewStatus.loaded,
      quiz: quiz,
      questions: withOptions,
      remainingSeconds: quiz.timeLimitSeconds,
    ));
    startQuiz();
  }

  Future<void> submitAttempt({required String waveId}) async {
    if (state.quiz == null) return;
    final userId = _quizRepository.currentUserId;
    if (userId == null) return;
    await _quizRepository.submitAttempt({
      'quiz_id': state.quiz!.id,
      'wave_id': waveId,
      'user_id': userId,
      'score': state.score,
      'answers': state.answers.entries
          .map((e) => {'question_id': e.key, 'option_id': e.value})
          .toList(),
      'completed_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  void startQuiz() {
    if (state.quiz == null || state.questions.isEmpty) return;
    _startTimer();
    emit(state.copyWith(status: QuizViewStatus.inProgress, currentIndex: 0));
  }

  void selectOption(String optionId) {
    emit(state.copyWith(selectedOptionId: optionId));
  }

  void skipQuestion() {
    _goNext(clearSelection: true);
  }

  void nextQuestion() {
    final current = state.currentQuestion;
    if (current == null) return;

    final answers = Map<String, String>.from(state.answers);
    if (state.selectedOptionId != null) {
      answers[current.question.id] = state.selectedOptionId!;
    }
    emit(state.copyWith(answers: answers));
    _goNext(clearSelection: true);
  }

  void _goNext({required bool clearSelection}) {
    if (state.isLastQuestion) {
      _finishQuiz();
      return;
    }
    emit(state.copyWith(
      currentIndex: state.currentIndex + 1,
      clearSelection: clearSelection,
    ));
  }

  void _finishQuiz() {
    _timer?.cancel();
    var correct = 0;
    for (final q in state.questions) {
      final answerId = state.answers[q.question.id];
      if (answerId != null &&
          q.options.any((o) => o.id == answerId && o.isCorrect)) {
        correct++;
      }
    }
    final score = state.questions.isEmpty
        ? 0.0
        : (correct / state.questions.length) * 100;
    emit(state.copyWith(
      status: QuizViewStatus.completed,
      score: score,
    ));
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.remainingSeconds <= 0) {
        _finishQuiz();
        return;
      }
      emit(state.copyWith(remainingSeconds: state.remainingSeconds - 1));
    });
  }

  Future<bool> saveQuizEditor({
    required String lessonTemplateId,
    required String titleAr,
    required String titleEn,
    required int timeLimitSeconds,
    bool isRequired = false,
  }) async {
    emit(state.copyWith(status: QuizViewStatus.saving, clearError: true));
    try {
      await _quizRepository.createQuiz({
        'lesson_template_id': lessonTemplateId,
        'title_ar': titleAr,
        'title_en': titleEn,
        'time_limit_seconds': timeLimitSeconds,
        'is_required': isRequired,
      });
      await loadQuizForLesson(lessonTemplateId);
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: QuizViewStatus.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<bool> addQuestion({
    required String quizId,
    required String questionAr,
    required String questionEn,
    String? contextAr,
    String? contextEn,
    required int sortOrder,
    required List<({String ar, String en, bool isCorrect})> options,
  }) async {
    emit(state.copyWith(status: QuizViewStatus.saving, clearError: true));
    try {
      final question = await _quizRepository.addQuestion({
        'quiz_id': quizId,
        'question_ar': questionAr,
        'question_en': questionEn,
        'context_ar': contextAr,
        'context_en': contextEn,
        'sort_order': sortOrder,
      });
      for (var i = 0; i < options.length; i++) {
        final opt = options[i];
        await _quizRepository.addOption({
          'question_id': question.id,
          'option_ar': opt.ar,
          'option_en': opt.en,
          'is_correct': opt.isCorrect,
          'sort_order': i,
        });
      }
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: QuizViewStatus.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
