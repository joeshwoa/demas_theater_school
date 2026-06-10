import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/attendance_record.dart';
import '../models/score_category.dart';
import '../models/user_category_total.dart';
import '../models/user_lesson_score.dart';

class WaveUserRanking {
  const WaveUserRanking({
    required this.userId,
    required this.waveId,
    required this.overallScore,
    required this.categoryTotals,
  });

  final String userId;
  final String waveId;
  final double overallScore;
  final List<UserCategoryTotal> categoryTotals;
}

class ReportRepository {
  ReportRepository(this._client);

  final SupabaseClient _client;

  Future<List<ScoreCategory>> getWaveCategories(String waveId) async {
    final global = await _client
        .from('score_categories')
        .select()
        .isFilter('wave_id', null)
        .isFilter('base_category_id', null)
        .order('sort_order');
    final overrides = await _client
        .from('score_categories')
        .select()
        .eq('wave_id', waveId)
        .not('base_category_id', 'is', null);

    final globals =
        (global as List).map((e) => ScoreCategory.fromJson(e)).toList();
    final overrideList =
        (overrides as List).map((e) => ScoreCategory.fromJson(e)).toList();
    final overrideByBase = {
      for (final o in overrideList)
        if (o.baseCategoryId != null) o.baseCategoryId!: o,
    };
    return globals
        .map((g) => overrideByBase[g.id] ?? g)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  Future<Map<String, ScoreCategory>> _categoriesByIds(Set<String> ids) async {
    if (ids.isEmpty) return {};
    final data =
        await _client.from('score_categories').select().inFilter('id', ids.toList());
    return {
      for (final row in data as List)
        (row as Map<String, dynamic>)['id'] as String:
            ScoreCategory.fromJson(row),
    };
  }

  UserCategoryTotal _totalFromRow(
    Map<String, dynamic> row,
    Map<String, ScoreCategory> categories,
  ) {
    final map = Map<String, dynamic>.from(row);
    final category = categories[map['category_id'] as String];
    if (category != null) {
      map['score_categories'] = {
        'id': category.id,
        'wave_id': category.waveId,
        'base_category_id': category.baseCategoryId,
        'name_ar': category.nameAr,
        'name_en': category.nameEn,
        'max_score': category.maxScore,
        'weight': category.weight,
        'sort_order': category.sortOrder,
        'is_attendance': category.isAttendance,
        'is_active': category.isActive,
      };
    }
    return UserCategoryTotal.fromJson(map);
  }

  Future<List<WaveUserRanking>> getWaveRankings(
    String waveId, {
    String? categoryId,
  }) async {
    var query =
        _client.from('user_wave_category_totals').select().eq('wave_id', waveId);
    if (categoryId != null) {
      query = query.eq('category_id', categoryId);
    }
    final data = await query;
    final rows = (data as List).cast<Map<String, dynamic>>();
    final categoryIds = rows.map((r) => r['category_id'] as String).toSet();
    final categories = await _categoriesByIds(categoryIds);

    final byUser = <String, List<UserCategoryTotal>>{};
    for (final row in rows) {
      final total = _totalFromRow(row, categories);
      byUser.putIfAbsent(total.userId, () => []).add(total);
    }

    if (categoryId != null) {
      return byUser.entries
          .map(
            (e) => WaveUserRanking(
              userId: e.key,
              waveId: waveId,
              overallScore: e.value.fold(0.0, (s, t) => s + t.totalScore),
              categoryTotals: e.value,
            ),
          )
          .toList()
        ..sort((a, b) => b.overallScore.compareTo(a.overallScore));
    }

    return byUser.entries
        .map((e) {
          final overall = e.value.fold(0.0, (s, t) => s + t.totalScore);
          return WaveUserRanking(
            userId: e.key,
            waveId: waveId,
            overallScore: overall,
            categoryTotals: e.value,
          );
        })
        .toList()
      ..sort((a, b) => b.overallScore.compareTo(a.overallScore));
  }

  Future<List<AttendanceRecord>> getWaveAttendance(String waveId) async {
    final data = await _client
        .from('attendance_records')
        .select('*, wave_lessons!inner(wave_id)')
        .eq('wave_lessons.wave_id', waveId);
    return (data as List)
        .map((e) => AttendanceRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<UserLessonScore>> getWaveLessonScores(String waveId) async {
    final data = await _client
        .from('user_lesson_scores')
        .select('*, wave_lessons!inner(wave_id)')
        .eq('wave_lessons.wave_id', waveId)
        .order('graded_at', ascending: false);
    return (data as List).map((e) => UserLessonScore.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> getWaveStats(String waveId) async {
    final rankings = await getWaveRankings(waveId);
    final attendance = await getWaveAttendance(waveId);
    final scores = await getWaveLessonScores(waveId);

    return {
      'total_students': rankings.length,
      'total_attendance_records': attendance.length,
      'total_grades': scores.length,
      'average_score': rankings.isEmpty
          ? 0.0
          : rankings.map((e) => e.overallScore).reduce((a, b) => a + b) /
              rankings.length,
    };
  }
}
