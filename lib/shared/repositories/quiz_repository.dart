import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/quiz.dart';
import '../models/quiz_attempt.dart';
import '../models/quiz_option.dart';
import '../models/quiz_question.dart';

class QuizRepository {
  QuizRepository(this._client);

  final SupabaseClient _client;

  String? get currentUserId => _client.auth.currentUser?.id;

  Future<Quiz?> getById(String quizId) async {
    final data = await _client
        .from('quizzes')
        .select()
        .eq('id', quizId)
        .maybeSingle();
    if (data == null) return null;
    return Quiz.fromJson(data);
  }

  Future<Quiz?> getByLesson(String lessonTemplateId) async {
    final data = await _client
        .from('quizzes')
        .select()
        .eq('lesson_template_id', lessonTemplateId)
        .maybeSingle();
    if (data == null) return null;
    return Quiz.fromJson(data);
  }

  Future<List<QuizQuestion>> getQuestions(String quizId) async {
    final data = await _client
        .from('quiz_questions')
        .select()
        .eq('quiz_id', quizId)
        .order('sort_order');
    return (data as List).map((e) => QuizQuestion.fromJson(e)).toList();
  }

  Future<List<QuizOption>> getOptions(String questionId) async {
    final data = await _client
        .from('quiz_options')
        .select()
        .eq('question_id', questionId)
        .order('sort_order');
    return (data as List).map((e) => QuizOption.fromJson(e)).toList();
  }

  Future<Quiz> createQuiz(Map<String, dynamic> payload) async {
    final data = await _client
        .from('quizzes')
        .insert(payload)
        .select()
        .single();
    return Quiz.fromJson(data);
  }

  Future<QuizQuestion> addQuestion(Map<String, dynamic> payload) async {
    final data = await _client
        .from('quiz_questions')
        .insert(payload)
        .select()
        .single();
    return QuizQuestion.fromJson(data);
  }

  Future<QuizOption> addOption(Map<String, dynamic> payload) async {
    final data = await _client
        .from('quiz_options')
        .insert(payload)
        .select()
        .single();
    return QuizOption.fromJson(data);
  }

  Future<QuizAttempt> submitAttempt(Map<String, dynamic> payload) async {
    final data = await _client
        .from('quiz_attempts')
        .insert(payload)
        .select()
        .single();
    return QuizAttempt.fromJson(data);
  }

  Future<List<QuizAttempt>> getUserAttempts({
    required String userId,
    String? quizId,
  }) async {
    var query = _client.from('quiz_attempts').select().eq('user_id', userId);
    if (quizId != null) {
      query = query.eq('quiz_id', quizId);
    }
    final data = await query.order('created_at', ascending: false);
    return (data as List).map((e) => QuizAttempt.fromJson(e)).toList();
  }
}
