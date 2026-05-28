/// Collection model connected to Supabase `product_collections` table.
class CollectionModel {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final String? imageUrl;
  final String? season;
  final int sortOrder;
  final bool isActive;
  final DateTime? createdAt;

  const CollectionModel({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.imageUrl,
    this.season,
    this.sortOrder = 0,
    this.isActive = true,
    this.createdAt,
  });

  factory CollectionModel.fromJson(Map<String, dynamic> json) {
    return CollectionModel(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
      season: json['season'] as String?,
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
        'description': description,
        'image_url': imageUrl,
        'season': season,
        'sort_order': sortOrder,
        'is_active': isActive,
      };

  CollectionModel copyWith({
    String? id,
    String? name,
    String? slug,
    String? description,
    String? imageUrl,
    String? season,
    int? sortOrder,
    bool? isActive,
  }) {
    return CollectionModel(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      season: season ?? this.season,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
    );
  }

  /// Season label for display (uppercase).
  String get seasonLabel => (season ?? '').toUpperCase();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is CollectionModel && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
