import 'dart:io';
import 'package:image/image.dart' as img;
import 'config.dart';
import 'image_utils.dart';

class AndroidIconSpec {
  final String density;
  final int size;
  final String folder;

  const AndroidIconSpec({
    required this.density,
    required this.size,
    required this.folder,
  });
}

class AndroidGenerator {
  final IconForgeConfig config;

  // All required Android mipmap sizes
  static const List<AndroidIconSpec> _specs = [
    AndroidIconSpec(density: 'mdpi',    size: 48,  folder: 'mipmap-mdpi'),
    AndroidIconSpec(density: 'hdpi',    size: 72,  folder: 'mipmap-hdpi'),
    AndroidIconSpec(density: 'xhdpi',   size: 96,  folder: 'mipmap-xhdpi'),
    AndroidIconSpec(density: 'xxhdpi',  size: 144, folder: 'mipmap-xxhdpi'),
    AndroidIconSpec(density: 'xxxhdpi', size: 192, folder: 'mipmap-xxxhdpi'),
  ];

  // Adaptive icon foreground/background sizes (for Android 8.0+)
  static const List<AndroidIconSpec> _adaptiveSpecs = [
    AndroidIconSpec(density: 'mdpi',    size: 108, folder: 'mipmap-mdpi'),
    AndroidIconSpec(density: 'hdpi',    size: 162, folder: 'mipmap-hdpi'),
    AndroidIconSpec(density: 'xhdpi',   size: 216, folder: 'mipmap-xhdpi'),
    AndroidIconSpec(density: 'xxhdpi',  size: 324, folder: 'mipmap-xxhdpi'),
    AndroidIconSpec(density: 'xxxhdpi', size: 432, folder: 'mipmap-xxxhdpi'),
  ];

  AndroidGenerator({required this.config});

  Future<void> generate(img.Image sourceImage) async {
    final basePath = config.androidOutputPath ?? 'android/app/src/main/res';

    print('🤖 Generating Android icons...');

    if (!Directory(basePath).existsSync()) {
      print('   ⚠️  Android directory not found at $basePath');
      print('   ℹ️  Skipping Android (not a Flutter Android project?)');
      return;
    }

    int count = 0;

    // Generate standard launcher icons
    for (final spec in _specs) {
      final resized = ImageUtils.resize(sourceImage, spec.size, spec.size);
      final outputPath = '$basePath/${spec.folder}/ic_launcher.png';
      await ImageUtils.savePng(resized, outputPath);
      if (config.verbose) {
        print('   ✓ ${spec.folder}/ic_launcher.png (${spec.size}x${spec.size})');
      }
      count++;
    }

    // Generate round icons (same image, Android uses them for circular launchers)
    for (final spec in _specs) {
      final resized = ImageUtils.resize(sourceImage, spec.size, spec.size);
      final outputPath = '$basePath/${spec.folder}/ic_launcher_round.png';
      await ImageUtils.savePng(resized, outputPath);
      if (config.verbose) {
        print('   ✓ ${spec.folder}/ic_launcher_round.png (${spec.size}x${spec.size})');
      }
      count++;
    }

    // Generate adaptive icon foreground layers
    for (final spec in _adaptiveSpecs) {
      final resized = ImageUtils.resize(sourceImage, spec.size, spec.size);
      final outputPath = '$basePath/${spec.folder}/ic_launcher_foreground.png';
      await ImageUtils.savePng(resized, outputPath);
      if (config.verbose) {
        print('   ✓ ${spec.folder}/ic_launcher_foreground.png (${spec.size}x${spec.size})');
      }
      count++;
    }

    // Write adaptive icon XML files
    await _writeAdaptiveIconXml(basePath);

    print('   ✅ Android: $count icons generated in $basePath');
  }

  Future<void> _writeAdaptiveIconXml(String basePath) async {
    // mipmap-anydpi-v26 for adaptive icons
    final anydpiDir = '$basePath/mipmap-anydpi-v26';
    await Directory(anydpiDir).create(recursive: true);

    const adaptiveXml = '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
''';

    await File('$anydpiDir/ic_launcher.xml').writeAsString(adaptiveXml);
    await File('$anydpiDir/ic_launcher_round.xml').writeAsString(adaptiveXml);

    // Write color resource for adaptive icon background
    final valuesDir = '$basePath/../values';
    await Directory(valuesDir).create(recursive: true);
    final colorsFile = File('$valuesDir/ic_launcher_background.xml');

    const colorsXml = '''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#FFFFFF</color>
</resources>
''';

    // Only write if it doesn't exist to avoid overwriting user customizations
    if (!colorsFile.existsSync()) {
      await colorsFile.writeAsString(colorsXml);
    }

    if (config.verbose) {
      print('   ✓ Adaptive icon XML files written');
    }
  }
}
