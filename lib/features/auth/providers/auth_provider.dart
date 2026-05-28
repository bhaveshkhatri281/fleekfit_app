import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/auth_user_model.dart';
import '../services/auth_service.dart';

/// Global authentication state management provider.
///
/// Responsibilities:
/// - current user state
/// - loading / error states
/// - login, signup, Google sign-in, logout
/// - session restore
/// - auth state listener
/// - automatic profile creation sync
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthUserModel? _authUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isInitialized = false;
  StreamSubscription<AuthState>? _authSubscription;

  // ─── Public getters ───

  /// The current authenticated user model.
  AuthUserModel? get authUser => _authUser;

  /// Whether the user is currently logged in.
  bool get isLoggedIn => _authUser != null;

  /// Whether an auth operation is in progress.
  bool get isLoading => _isLoading;

  /// The last error message, if any.
  String? get errorMessage => _errorMessage;

  /// Whether the provider has completed initialization (session restore).
  bool get isInitialized => _isInitialized;

  // ─── Initialization ───

  AuthProvider() {
    _initialize();
  }

  /// Restores the session and starts listening to auth state changes.
  Future<void> _initialize() async {
    // Restore existing session
    final currentUser = _authService.currentUser;
    if (currentUser != null) {
      _authUser = _mapUser(currentUser);
    }

    // Listen to auth state changes
    _authSubscription = _authService.onAuthStateChange.listen(
      _handleAuthStateChange,
    );

    _isInitialized = true;
    notifyListeners();
  }

  /// Handles Supabase auth state change events.
  void _handleAuthStateChange(AuthState authState) {
    final event = authState.event;
    final session = authState.session;

    switch (event) {
      case AuthChangeEvent.signedIn:
      case AuthChangeEvent.tokenRefreshed:
      case AuthChangeEvent.userUpdated:
        if (session?.user != null) {
          _authUser = _mapUser(session!.user);
          _errorMessage = null;
          // Ensure profile row exists (safety net)
          _authService.ensureProfileExists(session.user);
        }
        break;
      case AuthChangeEvent.signedOut:
        _authUser = null;
        break;
      default:
        break;
    }
    notifyListeners();
  }

  // ─── Email Sign In ───

  /// Sign in with email and password.
  Future<bool> signInWithEmail(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _authService.signInWithEmail(email, password);
      if (response.user != null) {
        _authUser = _mapUser(response.user!);
      }
      _setLoading(false);
      return true;
    } on AuthException catch (e) {
      _setError(_humanizeAuthError(e.message));
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Something went wrong. Please try again.');
      _setLoading(false);
      return false;
    }
  }

  // ─── Email Sign Up ───

  /// Sign up with email and password.
  Future<bool> signUpWithEmail(
    String email,
    String password, {
    String? fullName,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _authService.signUpWithEmail(
        email,
        password,
        fullName: fullName,
      );

      if (response.user != null) {
        _authUser = _mapUser(response.user!);
        // Ensure profile row exists
        await _authService.ensureProfileExists(response.user!);
      }

      _setLoading(false);
      return true;
    } on AuthException catch (e) {
      _setError(_humanizeAuthError(e.message));
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Something went wrong. Please try again.');
      _setLoading(false);
      return false;
    }
  }

  // ─── Google Sign In ───

  /// Sign in with Google.
  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _authService.signInWithGoogle();
      if (response.user != null) {
        _authUser = _mapUser(response.user!);
      }
      _setLoading(false);
      return true;
    } on AuthException catch (e) {
      final msg = e.message;
      // User cancellation is not an error to show
      if (msg.toLowerCase().contains('cancel')) {
        _setLoading(false);
        return false;
      }
      _setError(_humanizeAuthError(msg));
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Google sign-in is temporarily unavailable.');
      _setLoading(false);
      return false;
    }
  }

  // ─── Sign Out ───

  /// Sign out the current user.
  Future<void> signOut() async {
    _setLoading(true);
    _clearError();

    try {
      await _authService.signOut();
      _authUser = null;
      _setLoading(false);
    } catch (e) {
      // Force local sign-out even if remote fails
      _authUser = null;
      _setLoading(false);
    }
  }

  // ─── Helpers ───

  /// Clears the current error message.
  void clearError() {
    _clearError();
    notifyListeners();
  }

  /// Maps a Supabase [User] to our [AuthUserModel].
  AuthUserModel _mapUser(User user) {
    return AuthUserModel(
      id: user.id,
      email: user.email ?? '',
      fullName: user.userMetadata?['full_name'] as String?,
      avatarUrl: user.userMetadata?['avatar_url'] as String?,
      providerType: user.appMetadata['provider'] as String? ?? 'email',
      createdAt: user.createdAt.isNotEmpty
          ? DateTime.tryParse(user.createdAt)
          : null,
    );
  }

  /// Converts raw Supabase auth errors into user-friendly messages.
  String _humanizeAuthError(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('invalid login credentials') ||
        lower.contains('invalid_credentials')) {
      return 'Incorrect email or password.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Please verify your email before signing in.';
    }
    if (lower.contains('user already registered') ||
        lower.contains('already been registered')) {
      return 'An account with this email already exists.';
    }
    if (lower.contains('password') && lower.contains('short')) {
      return 'Password must be at least 6 characters.';
    }
    if (lower.contains('rate limit') || lower.contains('too many requests')) {
      return 'Too many attempts. Please try again later.';
    }
    if (lower.contains('network') || lower.contains('connection')) {
      return 'No internet connection. Please check your network.';
    }
    return raw;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
