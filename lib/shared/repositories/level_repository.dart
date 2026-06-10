import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/level_template.dart';

class LevelRepository {
  LevelRepository(this._client);

  final SupabaseClient _client;

  Future<List<LevelTemplate>> getAll({bool activeOnly = true}) async {
    var query = _client.from('level_templates').select();
    if (activeOnly) {
      query = query.eq('is_active', true);
    }
    final data = await query.order('sort_order');
    return (data as List).map((e) => LevelTemplate.fromJson(e)).toList();
  }

  Future<LevelTemplate?> getById(String id) async {
    final data = await _client
        .from('level_templates')
        .select()
        .eq('id', id)
        .maybeSingle();
    if (data == null) return null;
    return LevelTemplate.fromJson(data);
  }

  Future<LevelTemplate> create(Map<String, dynamic> payload) async {
    final data = await _client
        .from('level_templates')
        .insert(payload)
        .select()
        .single();
    return LevelTemplate.fromJson(data);
  }

  Future<LevelTemplate> update(String id, Map<String, dynamic> updates) async {
    final data = await _client
        .from('level_templates')
        .update(updates)
        .eq('id', id)
        .select()
        .single();
    return LevelTemplate.fromJson(data);
  }

  Future<void> delete(String id) async {
    await _client.from('level_templates').delete().eq('id', id);
  }
}
