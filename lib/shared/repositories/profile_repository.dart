import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/enums.dart';
import '../models/profile.dart';

class ProfileRepository {
  ProfileRepository(this._client);

  final SupabaseClient _client;

  Future<Profile?> getCurrentProfile() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;
    return getProfile(userId);
  }

  Future<Profile?> getProfile(String userId) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (data == null) return null;
    return Profile.fromJson(data);
  }

  Future<Profile?> getByQrToken(String qrToken) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('qr_token', qrToken)
        .maybeSingle();
    if (data == null) return null;
    return Profile.fromJson(data);
  }

  Future<List<Profile>> getAllProfiles() async {
    final data = await _client
        .from('profiles')
        .select()
        .order('created_at', ascending: false);
    return (data as List)
        .map((e) => Profile.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Profile>> getAllStudents() async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('role', UserRole.student.value)
        .order('created_at', ascending: false);
    return (data as List)
        .map((e) => Profile.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> updateLocale(String locale) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    await _client.from('profiles').update({'locale': locale}).eq('id', userId);
  }

  Future<Profile> updateProfile({
    required String userId,
    required String fullName,
    required int age,
    required String address,
    required String phone,
    required Gender gender,
    String? avatarUrl,
    bool profileCompleted = true,
  }) async {
    return adminUpdateProfile(
      userId: userId,
      fullName: fullName,
      age: age,
      address: address,
      phone: phone,
      gender: gender,
      avatarUrl: avatarUrl,
      profileCompleted: profileCompleted,
    );
  }

  Future<Profile> adminUpdateProfile({
    required String userId,
    required String fullName,
    int? age,
    String? address,
    String? phone,
    Gender? gender,
    UserRole? role,
    String? avatarUrl,
    bool? profileCompleted,
  }) async {
    final payload = <String, dynamic>{
      'full_name': fullName,
      if (age != null) 'age': age,
      if (address != null) 'address': address,
      if (phone != null) 'phone': phone,
      if (gender != null) 'gender': gender.value,
      if (role != null) 'role': role.value,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (profileCompleted != null) 'profile_completed': profileCompleted,
    };

    final data = await _client
        .from('profiles')
        .update(payload)
        .eq('id', userId)
        .select()
        .single();

    return Profile.fromJson(data);
  }

  Future<String> createUserAsAdmin({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
  }) async {
    final response = await _client.functions.invoke(
      'admin-create-user',
      body: {
        'email': email,
        'password': password,
        'fullName': fullName,
        'role': role.value,
      },
    );

    if (response.status != 200) {
      final error = response.data is Map
          ? (response.data as Map)['error']?.toString()
          : null;
      throw Exception(error ?? 'Failed to create user');
    }

    final data = response.data as Map<String, dynamic>;
    return data['userId'] as String;
  }
}
