import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';
import '../../features/profile/models/profile_model.dart';
import '../storage/storage_service.dart';
import '../storage/storage_paths.dart';

class ProfileRepository {
  final SupabaseClient _client = Supabase.instance.client;

  String? get _userId => _client.auth.currentUser?.id;

  /// Fetch the current user's profile
  Future<ProfileModel?> getProfile() async {
    final uid = _userId;
    if (uid == null) return null;

    try {
      final data = await _client.from('profiles').select().eq('id', uid).single();
      return ProfileModel.fromJson(data);
    } catch (e) {
      debugPrint('ProfileRepository.getProfile error: $e');
      return null;
    }
  }

  /// Update the current user's profile
  Future<void> updateProfile(Map<String, dynamic> updates) async {
    final uid = _userId;
    if (uid == null) throw Exception('User not authenticated');

    try {
      updates['id'] = uid;
      updates['updated_at'] = DateTime.now().toIso8601String();
      await _client.from('profiles').upsert(updates);
    } catch (e) {
      debugPrint('ProfileRepository.updateProfile error: $e');
      throw Exception(e.toString());
    }
  }

  /// Upload a new avatar and return the public URL
  Future<String?> uploadAvatar(File imageFile) async {
    final uid = _userId;
    if (uid == null) return null;

    try {
      final fileExtension = imageFile.path.split('.').last;
      final path = StoragePaths.avatarPath(uid, fileExtension);

      final publicUrl = await StorageService().uploadImage(
        file: imageFile,
        bucket: StoragePaths.profileAvatars,
        path: path,
        compress: true,
      );

      if (publicUrl != null) {
        await updateProfile({'avatar_url': publicUrl});
      }

      return publicUrl;
    } catch (e) {
      debugPrint('ProfileRepository.uploadAvatar error: $e');
      return null;
    }
  }
}
