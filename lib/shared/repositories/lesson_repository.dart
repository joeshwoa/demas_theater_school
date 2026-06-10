import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/lesson_template.dart';
import '../models/material_block.dart';

class LessonRepository {
  LessonRepository(this._client);

  final SupabaseClient _client;

  Future<LessonTemplate?> getById(String id) => getLessonTemplate(id);

  Future<List<LessonTemplate>> getAll({String? levelId}) async {
    var query = _client.from('lesson_templates').select();
    if (levelId != null) query = query.eq('level_id', levelId);
    final data = await query.order('sort_order');
    return (data as List)
        .map((e) => LessonTemplate.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<LessonTemplate> create(Map<String, dynamic> payload) async {
    final data = await _client
        .from('lesson_templates')
        .insert(payload)
        .select()
        .single();
    return LessonTemplate.fromJson(data);
  }

  Future<LessonTemplate> update(String id, Map<String, dynamic> updates) async {
    final data = await _client
        .from('lesson_templates')
        .update(updates)
        .eq('id', id)
        .select()
        .single();
    return LessonTemplate.fromJson(data);
  }

  Future<void> delete(String id) async {
    await _client.from('lesson_templates').delete().eq('id', id);
  }

  Future<MaterialBlock> addMaterialBlock(Map<String, dynamic> payload) =>
      createMaterialBlock(payload);

  Future<MaterialBlock> createMaterialBlock(Map<String, dynamic> payload) async {
    final data = await _client
        .from('lesson_material_blocks')
        .insert(payload)
        .select()
        .single();
    return MaterialBlock.fromJson(data);
  }

  Future<void> deleteMaterialBlock(String id) async {
    await _client.from('lesson_material_blocks').delete().eq('id', id);
  }

  Future<LessonTemplate?> getLessonTemplate(String id) async {
    final data = await _client
        .from('lesson_templates')
        .select('*, lesson_template_categories(category_id)')
        .eq('id', id)
        .maybeSingle();

    if (data == null) return null;
    return _lessonFromRow(data);
  }

  LessonTemplate _lessonFromRow(Map<String, dynamic> data) {
    final map = Map<String, dynamic>.from(data);
    final links = map.remove('lesson_template_categories') as List<dynamic>?;
    map['category_ids'] = links
            ?.map((e) => (e as Map<String, dynamic>)['category_id'] as String)
            .toList() ??
        <String>[];
    return LessonTemplate.fromJson(map);
  }

  Future<List<LessonTemplate>> getByLevel(String levelId) =>
      getLessonsForLevel(levelId);

  Future<List<LessonTemplate>> getLessonsForLevel(String levelId) async {
    final data = await _client
        .from('lesson_templates')
        .select()
        .eq('level_id', levelId)
        .eq('is_active', true)
        .order('sort_order');

    return (data as List)
        .map((e) => _lessonFromRow(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<MaterialBlock>> getMaterialBlocks(String lessonTemplateId) async {
    final data = await _client
        .from('lesson_material_blocks')
        .select()
        .eq('lesson_template_id', lessonTemplateId)
        .order('sort_order');

    return (data as List)
        .map((e) => MaterialBlock.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
