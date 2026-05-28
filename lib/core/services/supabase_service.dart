import 'package:supabase_flutter/supabase_flutter.dart';

/// A helper class that provides easy access to the Supabase client
/// and common auth-related getters.
class SupabaseService {
  // Private constructor for singleton pattern
  SupabaseService._();

  /// Singleton instance
  static final SupabaseService _instance = SupabaseService._();

  /// Factory constructor returns the singleton instance
  factory SupabaseService() => _instance;

  /// The main Supabase client instance.
  SupabaseClient get client => Supabase.instance.client;

  /// The currently logged-in user, or null if not authenticated.
  User? get currentUser => client.auth.currentUser;

  /// The current auth session, or null if not authenticated.
  Session? get currentSession => client.auth.currentSession;

  /// Returns true if the user has an active session.
  bool get isLoggedIn => currentSession != null;
}
