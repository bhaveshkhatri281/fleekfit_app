/// Category model connected to Supabase `categories` table.
class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final String? imageUrl;
  final String? description;
  final int sortOrder;
  final bool isActive;
  final DateTime? createdAt;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.imageUrl,
    this.description,
    this.sortOrder = 0,
    this.isActive = true,
    this.createdAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
      description: json['description'] as String?,
      sortOrder: json['sort_order'] as int? ?? 0,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
        'image_url': imageUrl,
        'description': description,
        'sort_order': sortOrder,
        'is_active': isActive,
      };

  CategoryModel copyWith({
    String? id,
    String? name,
    String? slug,
    String? imageUrl,
    String? description,
    int? sortOrder,
    bool? isActive,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
    );
  }

  /// Display label (uppercase).
  String get label => name.toUpperCase();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is CategoryModel && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
