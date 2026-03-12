import 'dart:io';
import 'package:image/image.dart' as img;

class ImageUtils {
  /// Load image from file path
  static Future<img.Image> loadImage(String path) async {
    final bytes = await File(path).readAsBytes();
    final image = img.decodeImage(bytes);
    if (image == null) {
      throw Exception('Could not decode image at $path. Ensure it is a valid PNG or JPG.');
    }
    return image;
  }

  /// Resize image to given dimensions
  static img.Image resize(img.Image source, int width, int height) {
    return img.copyResize(
      source,
      width: width,
      height: height,
      interpolation: img.Interpolation.cubic,
    );
  }

  /// Remove alpha channel by compositing onto a solid background
  static img.Image removeAlpha(img.Image source, {int r = 255, int g = 255, int b = 255}) {
    final background = img.Image(width: source.width, height: source.height);
    img.fill(background, color: img.ColorRgb8(r, g, b));
    img.compositeImage(background, source);
    return background;
  }

  /// Save image as PNG to given path, creating directories as needed
  static Future<void> savePng(img.Image image, String outputPath) async {
    final file = File(outputPath);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(img.encodePng(image));
  }

  /// Save image as ICO format for web favicon
  static Future<void> saveIco(img.Image image, String outputPath) async {
    final file = File(outputPath);
    await file.parent.create(recursive: true);
    // ICO format: encode as PNG inside ICO container
    await file.writeAsBytes(img.encodeIco([image]));
  }

  /// Parse hex color string to RGB components
  static Map<String, int> parseHexColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 3) {
      hex = hex.split('').map((c) => '$c$c').join();
    }
    return {
      'r': int.parse(hex.substring(0, 2), radix: 16),
      'g': int.parse(hex.substring(2, 4), radix: 16),
      'b': int.parse(hex.substring(4, 6), radix: 16),
    };
  }

  /// Validate source image is large enough
  static void validateSize(img.Image image, {int minSize = 512}) {
    if (image.width < minSize || image.height < minSize) {
      print('⚠️  Warning: Source image is ${image.width}x${image.height}. '
          'Recommended minimum is ${minSize}x${minSize} for best quality.');
    }
    if (image.width != image.height) {
      print('⚠️  Warning: Source image is not square (${image.width}x${image.height}). '
          'Icons will be stretched to be square.');
    }
  }
}
