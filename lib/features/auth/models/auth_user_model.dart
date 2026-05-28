/// A lightweight model representing the authenticated user.
class AuthUserModel {
  final String id;
  final String email;
  final String? fullName;
  final String? avatarUrl;
  final String providerType;
  final DateTime? createdAt;

  const AuthUserModel({
    required this.id,
    required this.email,
    this.fullName,
    this.avatarUrl,
    this.providerType = 'email',
    this.createdAt,
  });

  /// Creates an [AuthUserModel] from a Supabase [User] map.
  factory AuthUserModel.fromSupabaseUser(Map<String, dynamic> json) {
    final metadata = json['user_metadata'] as Map<String, dynamic>? ?? {};
    return AuthUserModel(
      id: json['id'] as String,
      email: json['email'] as String? ?? '',
      fullName: metadata['full_name'] as String?,
      avatarUrl: metadata['avatar_url'] as String?,
      providerType: json['app_metadata']?['provider'] as String? ?? 'email',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  /// The user's initials for avatar placeholders.
  String get initials {
    if (fullName != null && fullName!.isNotEmpty) {
      final parts = fullName!.trim().split(' ');
      if (parts.length >= 2) {
        return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
      }
      return parts.first[0].toUpperCase();
    }
    if (email.isNotEmpty) {
      return email[0].toUpperCase();
    }
    return '?';
  }

  /// Display name — full name if available, otherwise the email prefix.
  String get displayName {
    if (fullName != null && fullName!.isNotEmpty) return fullName!;
    return email.split('@').first;
  }
}
