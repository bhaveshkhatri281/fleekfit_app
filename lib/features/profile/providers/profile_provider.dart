import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';
import '../../../core/repositories/profile_repository.dart';
import '../../../core/realtime/realtime_service.dart';
import '../models/profile_model.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileRepository _repo = ProfileRepository();

  ProfileModel? _profile;
  bool _isLoading = false;
  String? _errorMessage;

  ProfileModel? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  StreamSubscription? _realtimeSub;

  ProfileProvider() {
    _initAuthListener();
    _initRealtimeListener();
  }

  void _initRealtimeListener() {
    _realtimeSub = RealtimeService().eventStream.listen((event) {
      if (event.table == 'profiles') {
        fetchProfile();
      }
    });
  }

  void _initAuthListener() {
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.session != null) {
        fetchProfile();
      } else {
        _profile = null;
        notifyListeners();
      }
    });
  }

  Future<void> fetchProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    ProfileModel? dbProfile = await _repo.getProfile();
    final user = Supabase.instance.client.auth.currentUser;

    if (user != null) {
      // Create a hybrid profile mapping if DB fetch failed or fields are missing
      final metaName = user.userMetadata?['full_name'] as String?;
      final metaAvatar = user.userMetadata?['avatar_url'] as String?;
      
      if (dbProfile == null) {
        dbProfile = ProfileModel(
          id: user.id,
          email: user.email,
          fullName: metaName,
          avatarUrl: metaAvatar,
        );
      } else {
        // Only override if DB is missing data
        dbProfile = ProfileModel(
          id: dbProfile.id,
          email: dbProfile.email ?? user.email,
          fullName: dbProfile.fullName ?? metaName,
          avatarUrl: dbProfile.avatarUrl ?? metaAvatar,
          phoneNumber: dbProfile.phoneNumber,
          gender: dbProfile.gender,
          country: dbProfile.country,
          language: dbProfile.language,
          preferredStyles: dbProfile.preferredStyles,
          preferredCategories: dbProfile.preferredCategories,
          preferredSizes: dbProfile.preferredSizes,
          notificationPreferences: dbProfile.notificationPreferences,
          marketingPreferences: dbProfile.marketingPreferences,
          role: dbProfile.role,
        );
      }
    }

    _profile = dbProfile;
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> updateProfile(Map<String, dynamic> updates) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repo.updateProfile(updates);
      await fetchProfile(); // refresh
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> uploadAvatar(File image) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final publicUrl = await _repo.uploadAvatar(image);
    if (publicUrl != null) {
      await fetchProfile(); // refresh to get new avatar URL
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _errorMessage = 'Unable to upload avatar right now.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _realtimeSub?.cancel();
    super.dispose();
  }
}
