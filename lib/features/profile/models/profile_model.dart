class ProfileModel {
  final String id;
  final String? fullName;
  final String? username;
  final String? bio;
  final String? email;
  final String? avatarUrl;
  final String? phoneNumber;
  final String? gender;
  final String? country;
  final String? language;
  final List<String> preferredStyles;
  final List<String> preferredCategories;
  final List<String> preferredSizes;
  final Map<String, dynamic> notificationPreferences;
  final Map<String, dynamic> marketingPreferences;
  final String role;

  const ProfileModel({
    required this.id,
    this.fullName,
    this.username,
    this.bio,
    this.email,
    this.avatarUrl,
    this.phoneNumber,
    this.gender,
    this.country,
    this.language,
    this.preferredStyles = const [],
    this.preferredCategories = const [],
    this.preferredSizes = const [],
    this.notificationPreferences = const {},
    this.marketingPreferences = const {},
    this.role = 'customer',
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String,
      fullName: json['full_name'] as String?,
      username: json['username'] as String?,
      bio: json['bio'] as String?,
      email: json['email'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      phoneNumber: json['phone_number'] as String?,
      gender: json['gender'] as String?,
      country: json['country'] as String?,
      language: json['language'] as String?,
      preferredStyles: (json['preferred_styles'] as List?)?.cast<String>() ?? [],
      preferredCategories: (json['preferred_categories'] as List?)?.cast<String>() ?? [],
      preferredSizes: (json['preferred_sizes'] as List?)?.cast<String>() ?? [],
      notificationPreferences: json['notification_preferences'] as Map<String, dynamic>? ?? {},
      marketingPreferences: json['marketing_preferences'] as Map<String, dynamic>? ?? {},
      role: json['role'] as String? ?? 'customer',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'username': username,
      'bio': bio,
      'phone_number': phoneNumber,
      'gender': gender,
      'country': country,
      'language': language,
      'preferred_styles': preferredStyles,
      'preferred_categories': preferredCategories,
      'preferred_sizes': preferredSizes,
      'notification_preferences': notificationPreferences,
      'marketing_preferences': marketingPreferences,
      'role': role,
    };
  }
}
