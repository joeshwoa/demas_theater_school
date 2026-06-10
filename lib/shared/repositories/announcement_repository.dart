import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/announcement.dart';

class AnnouncementRepository {
  AnnouncementRepository(this._client);

  final SupabaseClient _client;

  Future<List<Announcement>> getAnnouncements({String? waveId}) async {
    var query = _client
        .from('announcements')
        .select()
        .order('published_at', ascending: false);

    final data = await query;
    final now = DateTime.now();

    return (data as List)
        .map((e) => Announcement.fromJson(e as Map<String, dynamic>))
        .where((a) {
          if (a.expiresAt != null && a.expiresAt!.isBefore(now)) return false;
          if (waveId != null && a.waveId != null && a.waveId != waveId) {
            return false;
          }
          return a.waveId == null || a.waveId == waveId;
        })
        .toList();
  }

  Future<Announcement> create(Map<String, dynamic> payload) async {
    final data = await _client
        .from('announcements')
        .insert(payload)
        .select()
        .single();
    return Announcement.fromJson(data);
  }

  Future<Announcement> update(String id, Map<String, dynamic> updates) async {
    final data = await _client
        .from('announcements')
        .update(updates)
        .eq('id', id)
        .select()
        .single();
    return Announcement.fromJson(data);
  }

  Future<void> delete(String id) async {
    await _client.from('announcements').delete().eq('id', id);
  }
}
