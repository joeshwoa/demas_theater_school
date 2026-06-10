import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/wave.dart';
import '../models/wave_enrollment.dart';
import '../models/wave_lesson.dart';

class WaveRepository {
  WaveRepository(this._client);

  final SupabaseClient _client;

  Future<List<WaveEnrollment>> getUserEnrollments(String userId) async {
    final data = await _client
        .from('wave_enrollments')
        .select('*, level_templates(*), waves(name)')
        .eq('user_id', userId);
    return (data as List)
        .map((e) => WaveEnrollment.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<WaveEnrollment>> getAllEnrollments() async {
    final data = await _client
        .from('wave_enrollments')
        .select('*, level_templates(*), waves(name)')
        .order('enrolled_at', ascending: false);
    return (data as List)
        .map((e) => WaveEnrollment.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<WaveEnrollment?> getActiveEnrollment(String userId) async {
    final data = await _client
        .from('wave_enrollments')
        .select('*, level_templates(*), waves(name)')
        .eq('user_id', userId)
        .order('enrolled_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (data == null) return null;
    return WaveEnrollment.fromJson(data);
  }

  Future<List<WaveLesson>> getWaveLessonsForLevel({
    required String waveId,
    required String levelId,
  }) async {
    final data = await _client
        .from('wave_lessons')
        .select('*, lesson_templates!inner(*)')
        .eq('wave_id', waveId)
        .eq('lesson_templates.level_id', levelId)
        .order('scheduled_at');

    return (data as List)
        .map((e) => WaveLesson.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<WaveLesson>> getDailyTasks({
    required String waveId,
    DateTime? day,
  }) async {
    final target = day ?? DateTime.now();
    final start = DateTime(target.year, target.month, target.day);
    final end = start.add(const Duration(days: 1));

    final data = await _client
        .from('wave_lessons')
        .select('*, lesson_templates(*)')
        .eq('wave_id', waveId)
        .gte('scheduled_at', start.toUtc().toIso8601String())
        .lt('scheduled_at', end.toUtc().toIso8601String())
        .order('scheduled_at');

    return (data as List)
        .map((e) => WaveLesson.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<WaveLesson>> getUpcomingLessons({
    required String waveId,
    int limit = 10,
  }) async {
    final now = DateTime.now().toUtc().toIso8601String();
    final data = await _client
        .from('wave_lessons')
        .select('*, lesson_templates(*)')
        .eq('wave_id', waveId)
        .gte('scheduled_at', now)
        .order('scheduled_at')
        .limit(limit);

    return (data as List)
        .map((e) => WaveLesson.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<WaveLesson?> getWaveLessonById(String waveLessonId) async {
    final data = await _client
        .from('wave_lessons')
        .select('*, lesson_templates(*)')
        .eq('id', waveLessonId)
        .maybeSingle();

    if (data == null) return null;
    return WaveLesson.fromJson(data);
  }

  Future<List<Wave>> getAll() async {
    final data = await _client
        .from('waves')
        .select()
        .order('created_at', ascending: false);
    return (data as List)
        .map((e) => Wave.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Wave?> getById(String id) async {
    final data = await _client.from('waves').select().eq('id', id).maybeSingle();
    if (data == null) return null;
    return Wave.fromJson(data);
  }

  Future<Wave> create(Map<String, dynamic> payload) async {
    final data = await _client.from('waves').insert(payload).select().single();
    return Wave.fromJson(data);
  }

  Future<Wave> update(String id, Map<String, dynamic> updates) async {
    final data = await _client
        .from('waves')
        .update(updates)
        .eq('id', id)
        .select()
        .single();
    return Wave.fromJson(data);
  }

  Future<void> delete(String id) async {
    await _client.from('waves').delete().eq('id', id);
  }

  Future<List<WaveEnrollment>> getEnrollments(String waveId) async {
    final data = await _client
        .from('wave_enrollments')
        .select('*, profiles(*), level_templates(*)')
        .eq('wave_id', waveId);
    return (data as List)
        .map((e) => WaveEnrollment.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<WaveEnrollment> enrollUser({
    required String waveId,
    required String userId,
    String? levelId,
    String? currentLevelId,
  }) async {
    final resolvedLevel = currentLevelId ?? levelId;
    final data = await _client
        .from('wave_enrollments')
        .upsert(
          {
            'wave_id': waveId,
            'user_id': userId,
            if (resolvedLevel != null) 'current_level_id': resolvedLevel,
          },
          onConflict: 'wave_id,user_id',
        )
        .select()
        .single();
    return WaveEnrollment.fromJson(data);
  }

  Future<void> updateEnrollmentLevel({
    required String enrollmentId,
    required String levelId,
  }) async {
    await _client
        .from('wave_enrollments')
        .update({'current_level_id': levelId})
        .eq('id', enrollmentId);
  }

  Future<void> assignLevel({
    required String enrollmentId,
    required String levelId,
  }) =>
      updateEnrollmentLevel(enrollmentId: enrollmentId, levelId: levelId);

  Future<WaveLesson> scheduleLesson({
    required String waveId,
    required String lessonTemplateId,
    required DateTime scheduledAt,
  }) async {
    final data = await _client
        .from('wave_lessons')
        .insert({
          'wave_id': waveId,
          'lesson_template_id': lessonTemplateId,
          'scheduled_at': scheduledAt.toUtc().toIso8601String(),
        })
        .select('*, lesson_templates(*)')
        .single();
    return WaveLesson.fromJson(data);
  }

  Future<void> unlockLesson(String waveLessonId, String adminId) async {
    await setManualUnlock(
      waveLessonId: waveLessonId,
      unlocked: true,
      unlockedBy: adminId,
    );
  }

  Future<void> setManualUnlock({
    required String waveLessonId,
    required bool unlocked,
    String? unlockedBy,
  }) async {
    await _client.from('wave_lessons').update({
      'is_manually_unlocked': unlocked,
      'unlocked_at': unlocked ? DateTime.now().toUtc().toIso8601String() : null,
      if (unlockedBy != null) 'unlocked_by': unlockedBy,
    }).eq('id', waveLessonId);
  }

  Future<List<WaveLesson>> getWaveLessons(String waveId) async {
    return getAllWaveLessons(waveId);
  }

  Future<List<WaveLesson>> getAllWaveLessons(String waveId) async {
    final data = await _client
        .from('wave_lessons')
        .select(
          '*, lesson_templates(*, lesson_template_categories(category_id))',
        )
        .eq('wave_id', waveId)
        .order('scheduled_at');

    return (data as List)
        .map((e) => _waveLessonFromRow(e as Map<String, dynamic>))
        .toList();
  }

  WaveLesson _waveLessonFromRow(Map<String, dynamic> data) {
    final map = Map<String, dynamic>.from(data);
    final template = map['lesson_templates'] as Map<String, dynamic>?;
    if (template != null) {
      final links =
          template.remove('lesson_template_categories') as List<dynamic>?;
      template['category_ids'] = links
              ?.map(
                (e) => (e as Map<String, dynamic>)['category_id'] as String,
              )
              .toList() ??
          <String>[];
      map['lesson_templates'] = template;
    }
    return WaveLesson.fromJson(map);
  }
}
