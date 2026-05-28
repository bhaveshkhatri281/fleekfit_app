class StoragePaths {
  static const String productImages = 'product-images';
  static const String profileAvatars = 'profile-avatars';
  static const String editorialBanners = 'editorial-banners';
  static const String collectionAssets = 'collection-assets';

  static String avatarPath(String userId, String extension) {
    return '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.$extension';
  }
}
