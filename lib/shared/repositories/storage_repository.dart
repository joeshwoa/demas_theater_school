import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

class StorageRepository {
  StorageRepository(this._client);

  final SupabaseClient _client;

  Future<String> uploadAvatar({
    required String userId,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final path = '$userId/$fileName';
    await _client.storage.from('avatars').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
    return _client.storage.from('avatars').getPublicUrl(path);
  }

  Future<String> uploadLessonMedia({
    required String lessonId,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final path = '$lessonId/$fileName';
    await _client.storage.from('lesson-media').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
    return _client.storage.from('lesson-media').getPublicUrl(path);
  }

  Future<String> uploadPdf({
    required String lessonId,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final path = '$lessonId/$fileName';
    await _client.storage.from('pdfs').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
    return _client.storage.from('pdfs').createSignedUrl(path, 3600);
  }

  Future<void> deleteFile(String bucket, String path) async {
    await _client.storage.from(bucket).remove([path]);
  }

  String getPublicUrl(String bucket, String path) {
    return _client.storage.from(bucket).getPublicUrl(path);
  }
}
