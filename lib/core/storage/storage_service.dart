import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'image_optimizer.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  final SupabaseClient _client = Supabase.instance.client;

  Future<String?> uploadImage({
    required File file,
    required String bucket,
    required String path,
    bool compress = true,
  }) async {
    try {
      File fileToUpload = file;
      if (compress) {
        final compressed = await ImageOptimizer.compressImage(file);
        if (compressed != null) {
          fileToUpload = compressed;
        } else {
          return null; // Reject if compression failed
        }
      }

      await _client.storage.from(bucket).upload(
        path,
        fileToUpload,
        fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
      );

      return _client.storage.from(bucket).getPublicUrl(path);
    } catch (e) {
      debugPrint('StorageService.uploadImage error: $e');
      return null;
    }
  }
  
  String getPublicUrl(String bucket, String path) {
    return _client.storage.from(bucket).getPublicUrl(path);
  }
}
