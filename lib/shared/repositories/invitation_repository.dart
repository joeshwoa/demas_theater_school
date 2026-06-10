import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/invitation_code.dart';

class InvitationRepository {
  InvitationRepository(this._client);

  final SupabaseClient _client;

  Future<InvitationCode?> validateCode(String code) async {
    final data = await _client
        .from('invitation_codes')
        .select()
        .eq('code', code)
        .eq('is_active', true)
        .maybeSingle();
    if (data == null) return null;
    final invitation = InvitationCode.fromJson(data);
    return invitation.isValid ? invitation : null;
  }

  Future<bool> useInvitationCode(String code, String userId) async {
    final result = await _client.rpc<bool>(
      'use_invitation_code',
      params: {'p_code': code, 'p_user_id': userId},
    );
    return result ?? false;
  }

  Future<List<InvitationCode>> getAll() async {
    final data = await _client
        .from('invitation_codes')
        .select()
        .order('created_at', ascending: false);
    return (data as List).map((e) => InvitationCode.fromJson(e)).toList();
  }

  Future<InvitationCode> create({
    required String code,
    int maxUses = 1,
    DateTime? expiresAt,
  }) async {
    final data = await _client
        .from('invitation_codes')
        .insert({
          'code': code,
          'max_uses': maxUses,
          if (expiresAt != null) 'expires_at': expiresAt.toIso8601String(),
        })
        .select()
        .single();
    return InvitationCode.fromJson(data);
  }

  Future<void> deactivate(String id) async {
    await _client
        .from('invitation_codes')
        .update({'is_active': false})
        .eq('id', id);
  }
}
