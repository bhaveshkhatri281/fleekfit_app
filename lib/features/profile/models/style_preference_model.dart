class StylePreferenceModel {
  final String id;
  final String userId;
  final String styleKey;
  final DateTime? createdAt;

  const StylePreferenceModel({
    required this.id,
    required this.userId,
    required this.styleKey,
    this.createdAt,
  });

  factory StylePreferenceModel.fromJson(Map<String, dynamic> json) {
    return StylePreferenceModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      styleKey: json['style_key'] as String,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'style_key': styleKey,
    };
  }
}
