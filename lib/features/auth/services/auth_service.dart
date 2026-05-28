import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../core/services/supabase_service.dart';

/// Service layer that handles direct communication with Supabase auth API.
/// Isolated from UI — used by [AuthProvider] only.
class AuthService {
  final SupabaseService _supabase = SupabaseService();

  SupabaseClient get _client => _supabase.client;

  // ─── Session & user getters ───

  /// The currently authenticated Supabase user, if any.
  User? get currentUser => _client.auth.currentUser;

  /// The current session, if any.
  Session? get currentSession => _client.auth.currentSession;

  /// Whether a valid session exists.
  bool get hasSession => currentSession != null;

  /// Stream of auth state changes.
  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  // ─── Email authentication ───

  /// Sign in with email and password.
  Future<AuthResponse> signInWithEmail(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Sign up with email and password, with optional metadata.
  Future<AuthResponse> signUpWithEmail(
    String email,
    String password, {
    String? fullName,
  }) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
      data: fullName != null ? {'full_name': fullName} : null,
    );
  }

  // ─── Google authentication ───

  /// Sign in with Google using the native Google Sign-In SDK.
  /// Returns an [AuthResponse] on success.
  Future<AuthResponse> signInWithGoogle() async {
    // On web, use OAuth popup flow
    if (kIsWeb) {
      return _signInWithGoogleWeb();
    }

    // On mobile, use native Google Sign-In
    return _signInWithGoogleNative();
  }

  Future<AuthResponse> _signInWithGoogleNative() async {
    final webClientId = dotenv.env['GOOGLE_WEB_CLIENT_ID'];
    
    final GoogleSignIn googleSignIn = GoogleSignIn(
      serverClientId: webClientId,
      scopes: ['email', 'profile'],
    );

    try {
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        throw const AuthException('Google sign-in was cancelled.');
      }

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      final accessToken = googleAuth.accessToken;

      if (idToken == null) {
        throw const AuthException('Could not retrieve Google credentials.');
      }

      return await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );
    } on PlatformException catch (e) {
      throw AuthException('Native Sign In Error: ${e.code} - ${e.message}');
    }
  }

  Future<AuthResponse> _signInWithGoogleWeb() async {
    // For web, use Supabase OAuth which opens a popup
    await _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb ? Uri.base.origin : null,
    );

    // On web, the page will redirect. Return a placeholder response.
    // The auth state listener will pick up the session change.
    return AuthResponse(session: currentSession, user: currentUser);
  }

  // ─── Logout ───

  /// Signs out the current user.
  Future<void> signOut() async {
    // Also sign out of Google to clear cached credentials
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      if (await googleSignIn.isSignedIn()) {
        await googleSignIn.signOut();
      }
    } catch (_) {
      // Google sign-out failure is non-critical
    }

    await _client.auth.signOut();
  }

  // ─── Profile sync ───

  /// Ensures a profile row exists for the given user.
  /// This is a safety net in case the database trigger fails.
  Future<void> ensureProfileExists(User user) async {
    try {
      final existing = await _client
          .from('profiles')
          .select('id')
          .eq('id', user.id)
          .maybeSingle();

      if (existing == null) {
        await _client.from('profiles').upsert({
          'id': user.id,
          'email': user.email,
          'full_name': user.userMetadata?['full_name'],
          'avatar_url': user.userMetadata?['avatar_url'],
        });
      }
    } catch (e) {
      // Non-critical — the trigger should handle this
      debugPrint('Profile sync fallback: $e');
    }
  }
}
