import 'dart:io';
import 'package:image/image.dart' as img;
import 'config.dart';
import 'image_utils.dart';
import 'android_generator.dart';
import 'ios_generator.dart';
import 'macos_generator.dart';
import 'web_generator.dart';

class IconGenerator {
  final IconForgeConfig config;

  IconGenerator({required this.config});

  Future<void> generate() async {
    // Load and validate source image
    print('🔍 Loading source image: ${config.imagePath}');
    final img.Image sourceImage;
    try {
      sourceImage = await ImageUtils.loadImage(config.imagePath!);
    } catch (e) {
      print('❌ Failed to load image: $e');
      exit(1);
    }

    print('   Size: ${sourceImage.width}x${sourceImage.height}');
    ImageUtils.validateSize(sourceImage);

    final stopwatch = Stopwatch()..start();

    // Run enabled generators
    if (config.generateAndroid) {
      final generator = AndroidGenerator(config: config);
      await generator.generate(sourceImage);
      print('');
    }

    if (config.generateIos) {
      final generator = IosGenerator(config: config);
      await generator.generate(sourceImage);
      print('');
    }

    if (config.generateMacos) {
      final generator = MacosGenerator(config: config);
      await generator.generate(sourceImage);
      print('');
    }

    if (config.generateWeb) {
      final generator = WebGenerator(config: config);
      await generator.generate(sourceImage);
      print('');
    }

    stopwatch.stop();
    print('⏱️  Completed in ${stopwatch.elapsedMilliseconds}ms');
  }
}
