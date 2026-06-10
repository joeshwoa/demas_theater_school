import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/score_category.dart';
import '../models/user_category_total.dart';
import '../models/user_lesson_score.dart';

class ScoreRepository {
  ScoreRepository(this._client);

  final SupabaseClient _client;

  // --- Categories ---

  Future<List<ScoreCategory>> getGlobalCategories({bool skillsOnly = false}) async {
    var query = _client
        .from('score_categories')
        .select()
        .isFilter('wave_id', null)
        .isFilter('base_category_id', null);
    if (skillsOnly) {
      query = query.eq('is_attendance', false);
    }
    final data = await query.order('sort_order');
    return (data as List).map((e) => ScoreCategory.fromJson(e)).toList();
  }

  Future<List<ScoreCategory>> getWaveOverrides(String waveId) async {
    final data = await _client
        .from('score_categories')
        .select()
        .eq('wave_id', waveId)
        .not('base_category_id', 'is', null)
        .order('sort_order');
    return (data as List).map((e) => ScoreCategory.fromJson(e)).toList();
  }

  /// Resolves global categories with optional wave overrides.
  List<ScoreCategory> resolveCategoriesForWave({
    required List<ScoreCategory> globalCategories,
    required List<ScoreCategory> waveOverrides,
  }) {
    final overrideByBase = {
      for (final o in waveOverrides)
        if (o.baseCategoryId != null) o.baseCategoryId!: o,
    };
    return globalCategories.map((global) {
      final override = overrideByBase[global.id];
      return override ?? global;
    }).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  Future<List<ScoreCategory>> getEffectiveCategories(String? waveId) async {
    final global = await getGlobalCategories();
    if (waveId == null) return global;
    final overrides = await getWaveOverrides(waveId);
    return resolveCategoriesForWave(
      globalCategories: global,
      waveOverrides: overrides,
    );
  }

  Future<ScoreCategory> createCategory(Map<String, dynamic> payload) async {
    final data = await _client
        .from('score_categories')
        .insert(payload)
        .select()
        .single();
    return ScoreCategory.fromJson(data);
  }

  Future<ScoreCategory> updateCategory(
    String id,
    Map<String, dynamic> updates,
  ) async {
    final data = await _client
        .from('score_categories')
        .update(updates)
        .eq('id', id)
        .select()
        .single();
    return ScoreCategory.fromJson(data);
  }

  Future<void> deleteCategory(String id) async {
    await _client.from('score_categories').delete().eq('id', id);
  }

  Future<ScoreCategory> createWaveOverride({
    required String waveId,
    required String baseCategoryId,
    required String nameAr,
    required String nameEn,
    required double maxScore,
    required double weight,
    int sortOrder = 0,
  }) async {
    return createCategory({
      'wave_id': waveId,
      'base_category_id': baseCategoryId,
      'name_ar': nameAr,
      'name_en': nameEn,
      'max_score': maxScore,
      'weight': weight,
      'sort_order': sortOrder,
    });
  }

  // --- Lesson category links ---

  Future<List<String>> getLessonCategoryIds(String lessonTemplateId) async {
    final data = await _client
        .from('lesson_template_categories')
        .select('category_id')
        .eq('lesson_template_id', lessonTemplateId);
    return (data as List)
        .map((e) => (e as Map<String, dynamic>)['category_id'] as String)
        .toList();
  }

  Future<void> setLessonCategories(
    String lessonTemplateId,
    List<String> categoryIds,
  ) async {
    await _client
        .from('lesson_template_categories')
        .delete()
        .eq('lesson_template_id', lessonTemplateId);
    if (categoryIds.isEmpty) return;
    await _client.from('lesson_template_categories').insert(
          categoryIds
              .map((id) => {
                    'lesson_template_id': lessonTemplateId,
                    'category_id': id,
                  })
              .toList(),
        );
  }

  // --- Lesson scores ---

  Future<List<UserLessonScore>> getLessonScores({
    required String waveLessonId,
    String? userId,
  }) async {
    var query =
        _client.from('user_lesson_scores').select().eq('wave_lesson_id', waveLessonId);
    if (userId != null) {
      query = query.eq('user_id', userId);
    }
    final data = await query.order('graded_at', ascending: false);
    return (data as List).map((e) => UserLessonScore.fromJson(e)).toList();
  }

  Future<UserLessonScore> upsertLessonScore({
    required String userId,
    required String waveLessonId,
    required String categoryId,
    required double score,
    String? notes,
    String? gradedBy,
  }) async {
    final existing = await _client
        .from('user_lesson_scores')
        .select()
        .eq('user_id', userId)
        .eq('wave_lesson_id', waveLessonId)
        .eq('category_id', categoryId)
        .maybeSingle();

    if (existing != null) {
      final data = await _client
          .from('user_lesson_scores')
          .update({
            'score': score,
            'notes': notes,
            'graded_by': gradedBy,
            'graded_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', existing['id'] as String)
          .select()
          .single();
      return UserLessonScore.fromJson(data);
    }

    final data = await _client
        .from('user_lesson_scores')
        .insert({
          'user_id': userId,
          'wave_lesson_id': waveLessonId,
          'category_id': categoryId,
          'score': score,
          'notes': notes,
          'graded_by': gradedBy,
        })
        .select()
        .single();
    return UserLessonScore.fromJson(data);
  }

  // --- Breakdown views (no embedded joins — views lack FK metadata) ---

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

  Future<Map<String, String>> _waveNamesByIds(Set<String> ids) async {
    if (ids.isEmpty) return {};
    final data =
        await _client.from('waves').select('id, name').inFilter('id', ids.toList());
    return {
      for (final row in data as List)
        (row as Map<String, dynamic>)['id'] as String:
            (row as Map<String, dynamic>)['name'] as String,
    };
  }

  UserCategoryTotal _categoryTotalFromRow(
    Map<String, dynamic> row, {
    Map<String, ScoreCategory>? categories,
    Map<String, String>? waveNames,
  }) {
    final map = Map<String, dynamic>.from(row);
    final categoryId = map['category_id'] as String;
    final waveId = map['wave_id'] as String;
    final category = categories?[categoryId];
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
    map['wave_name'] = waveNames?[waveId];
    return UserCategoryTotal.fromJson(map);
  }

  Future<List<UserCategoryTotal>> getUserWaveCategoryTotals({
    required String userId,
    String? waveId,
  }) async {
    var query = _client.from('user_wave_category_totals').select().eq('user_id', userId);
    if (waveId != null) {
      query = query.eq('wave_id', waveId);
    }
    final data = await query;
    final rows = (data as List).cast<Map<String, dynamic>>();
    final categoryIds = rows.map((r) => r['category_id'] as String).toSet();
    final waveIds = rows.map((r) => r['wave_id'] as String).toSet();
    final categories = await _categoriesByIds(categoryIds);
    final waveNames = await _waveNamesByIds(waveIds);
    return rows
        .map(
          (row) => _categoryTotalFromRow(
            row,
            categories: categories,
            waveNames: waveNames,
          ),
        )
        .toList();
  }

  Future<List<UserCategoryTotal>> getWaveCategoryTotals(String waveId) async {
    final data =
        await _client.from('user_wave_category_totals').select().eq('wave_id', waveId);
    final rows = (data as List).cast<Map<String, dynamic>>();
    final categoryIds = rows.map((r) => r['category_id'] as String).toSet();
    final categories = await _categoriesByIds(categoryIds);
    return rows
        .map((row) => _categoryTotalFromRow(row, categories: categories))
        .toList();
  }

  Future<List<UserLessonScoreBreakdown>> getUserLessonBreakdown({
    required String userId,
    required String waveId,
  }) async {
    final data = await _client
        .from('user_lesson_score_breakdown')
        .select()
        .eq('user_id', userId)
        .eq('wave_id', waveId);
    final rows = (data as List).cast<Map<String, dynamic>>();
    final categoryIds = rows.map((r) => r['category_id'] as String).toSet();
    final categories = await _categoriesByIds(categoryIds);
    return rows.map((row) {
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
      return UserLessonScoreBreakdown.fromJson(map);
    }).toList();
  }

  Future<List<UserLessonScore>> getWaveLessonScores(String waveId) async {
    final data = await _client
        .from('user_lesson_scores')
        .select('*, wave_lessons!inner(wave_id)')
        .eq('wave_lessons.wave_id', waveId)
        .order('graded_at', ascending: false);
    return (data as List).map((e) => UserLessonScore.fromJson(e)).toList();
  }
}
