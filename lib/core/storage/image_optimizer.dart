import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';

class ImageOptimizer {
  static Future<File?> compressImage(File file, {int quality = 75, int minWidth = 1080, int minHeight = 1080}) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final extension = file.path.split('.').last.toLowerCase();
      
      if (extension != 'jpg' && extension != 'jpeg' && extension != 'png' && extension != 'webp') {
        return null;
      }

      final outPath = '${tempDir.path}/comp_${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      final result = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        outPath,
        quality: quality,
        minWidth: minWidth,
        minHeight: minHeight,
        format: CompressFormat.jpeg,
      );
      
      if (result != null) {
        return File(result.path);
      }
      return null;
    } catch (e) {
      debugPrint('ImageOptimizer error: $e');
      return null;
    }
  }
}
