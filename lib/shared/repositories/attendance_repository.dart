import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/attendance_record.dart';

class AttendanceRepository {
  AttendanceRepository(this._client);

  final SupabaseClient _client;

  Future<List<AttendanceRecord>> getByUser(String userId) async {
    final data = await _client
        .from('attendance_records')
        .select()
        .eq('user_id', userId)
        .order('scanned_at', ascending: false);
    return (data as List).map((e) => AttendanceRecord.fromJson(e)).toList();
  }

  Future<List<AttendanceRecord>> getByWaveLesson(String waveLessonId) async {
    final data = await _client
        .from('attendance_records')
        .select()
        .eq('wave_lesson_id', waveLessonId);
    return (data as List).map((e) => AttendanceRecord.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> recordByQr({
    required String qrToken,
    required String waveLessonId,
  }) async {
    final result = await _client.rpc<Map<String, dynamic>>(
      'record_attendance_by_qr',
      params: {
        'p_qr_token': qrToken,
        'p_wave_lesson_id': waveLessonId,
      },
    );
    return result ?? {'success': false, 'error': 'unknown'};
  }

  Future<AttendanceRecord> createManual(Map<String, dynamic> payload) async {
    final data = await _client
        .from('attendance_records')
        .insert(payload)
        .select()
        .single();
    return AttendanceRecord.fromJson(data);
  }
}
