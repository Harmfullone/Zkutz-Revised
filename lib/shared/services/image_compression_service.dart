import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:zkutz_barber/config/logger.dart';

class ImageCompressionService {
  /// Compress image to reduce file size
  /// Returns compressed image file, or null if compression fails
  static Future<File?> compressImage(
    File imageFile, {
    int quality = 85,
    int maxWidth = 1200,
    int maxHeight = 1200,
  }) async {
    try {
      AppLogger.info('Starting image compression: ${imageFile.path}');

      // Read the image
      final bytes = await imageFile.readAsBytes();
      AppLogger.info(
        'Original image size: ${(bytes.length / 1024 / 1024).toStringAsFixed(2)} MB',
      );

      // Decode the image
      final image = img.decodeImage(bytes);
      if (image == null) {
        AppLogger.error('Failed to decode image');
        return null;
      }

      // Resize if necessary
      late img.Image resized;
      if (image.width > maxWidth || image.height > maxHeight) {
        resized = img.copyResize(
          image,
          width: maxWidth,
          height: maxHeight,
          interpolation: img.Interpolation.linear,
        );
        AppLogger.info(
          'Image resized from ${image.width}x${image.height} to ${resized.width}x${resized.height}',
        );
      } else {
        resized = image;
      }

      // Encode to JPEG with quality setting
      final compressed = img.encodeJpg(resized, quality: quality);
      AppLogger.info(
        'Compressed image size: ${(compressed.length / 1024 / 1024).toStringAsFixed(2)} MB',
      );

      // Create a new file for the compressed image
      final compressedFile = File(
        '${imageFile.parent.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await compressedFile.writeAsBytes(compressed);

      AppLogger.info('Image compression successful: ${compressedFile.path}');
      return compressedFile;
    } catch (e) {
      AppLogger.error('Error compressing image', e);
      return null;
    }
  }
}
