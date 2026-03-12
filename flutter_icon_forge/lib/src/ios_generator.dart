import 'dart:convert';
import 'dart:io';
import 'package:image/image.dart' as img;
import 'config.dart';
import 'image_utils.dart';

class IosIconSpec {
  final String idiom;
  final double size;
  final double scale;
  final String? platform;

  const IosIconSpec({
    required this.idiom,
    required this.size,
    required this.scale,
    this.platform,
  });

  int get pixelSize => (size * scale).round();
  String get filename => 'Icon-${size.toStringAsFixed(size == size.roundToDouble() ? 0 : 1)}@${scale.toInt()}x.png'
      .replaceAll('.0@', '@');
}

class IosGenerator {
  final IconForgeConfig config;

  // All required iOS icon sizes per Apple's guidelines
  static const List<IosIconSpec> _specs = [
    // iPhone
    IosIconSpec(idiom: 'iphone', size: 20,   scale: 2, platform: 'ios'),
    IosIconSpec(idiom: 'iphone', size: 20,   scale: 3, platform: 'ios'),
    IosIconSpec(idiom: 'iphone', size: 29,   scale: 2, platform: 'ios'),
    IosIconSpec(idiom: 'iphone', size: 29,   scale: 3, platform: 'ios'),
    IosIconSpec(idiom: 'iphone', size: 40,   scale: 2, platform: 'ios'),
    IosIconSpec(idiom: 'iphone', size: 40,   scale: 3, platform: 'ios'),
    IosIconSpec(idiom: 'iphone', size: 60,   scale: 2, platform: 'ios'),
    IosIconSpec(idiom: 'iphone', size: 60,   scale: 3, platform: 'ios'),
    // iPad
    IosIconSpec(idiom: 'ipad',   size: 20,   scale: 1, platform: 'ios'),
    IosIconSpec(idiom: 'ipad',   size: 20,   scale: 2, platform: 'ios'),
    IosIconSpec(idiom: 'ipad',   size: 29,   scale: 1, platform: 'ios'),
    IosIconSpec(idiom: 'ipad',   size: 29,   scale: 2, platform: 'ios'),
    IosIconSpec(idiom: 'ipad',   size: 40,   scale: 1, platform: 'ios'),
    IosIconSpec(idiom: 'ipad',   size: 40,   scale: 2, platform: 'ios'),
    IosIconSpec(idiom: 'ipad',   size: 76,   scale: 1, platform: 'ios'),
    IosIconSpec(idiom: 'ipad',   size: 76,   scale: 2, platform: 'ios'),
    IosIconSpec(idiom: 'ipad',   size: 83.5, scale: 2, platform: 'ios'),
    // App Store
    IosIconSpec(idiom: 'ios-marketing', size: 1024, scale: 1, platform: 'ios'),
  ];

  IosGenerator({required this.config});

  Future<void> generate(img.Image sourceImage) async {
    final basePath = config.iosOutputPath ??
        'ios/Runner/Assets.xcassets/AppIcon.appiconset';

    print('🍎 Generating iOS icons...');

    if (!Directory('ios').existsSync()) {
      print('   ⚠️  iOS directory not found');
      print('   ℹ️  Skipping iOS (not a Flutter iOS project?)');
      return;
    }

    await Directory(basePath).create(recursive: true);

    // iOS icons must NOT have alpha channel
    img.Image processedImage = sourceImage;
    if (config.removeAlphaIos) {
      final color = ImageUtils.parseHexColor(config.backgroundColor);
      processedImage = ImageUtils.removeAlpha(
        sourceImage,
        r: color['r']!,
        g: color['g']!,
        b: color['b']!,
      );
    }

    int count = 0;
    final generatedFiles = <Map<String, dynamic>>[];

    for (final spec in _specs) {
      final size = spec.pixelSize;
      final resized = ImageUtils.resize(processedImage, size, size);
      final filename = _buildFilename(spec);
      final outputPath = '$basePath/$filename';
      await ImageUtils.savePng(resized, outputPath);

      generatedFiles.add({
        'filename': filename,
        'spec': spec,
      });

      if (config.verbose) {
        print('   ✓ $filename (${size}x${size})');
      }
      count++;
    }

    // Write Contents.json (required by Xcode)
    await _writeContentsJson(basePath, generatedFiles);

    print('   ✅ iOS: $count icons generated in $basePath');
  }

  String _buildFilename(IosIconSpec spec) {
    final sizeStr = spec.size == spec.size.roundToDouble()
        ? spec.size.toInt().toString()
        : spec.size.toString();
    final scaleStr = spec.scale.toInt();
    return 'Icon-App-${sizeStr}x${sizeStr}@${scaleStr}x.png';
  }

  Future<void> _writeContentsJson(
    String basePath,
    List<Map<String, dynamic>> files,
  ) async {
    final images = <Map<String, dynamic>>[];

    for (int i = 0; i < _specs.length; i++) {
      final spec = _specs[i];
      final filename = files[i]['filename'] as String;
      final sizeStr = spec.size == spec.size.roundToDouble()
          ? '${spec.size.toInt()}x${spec.size.toInt()}'
          : '${spec.size}x${spec.size}';

      final entry = <String, dynamic>{
        'filename': filename,
        'idiom': spec.idiom,
        'scale': '${spec.scale.toInt()}x',
        'size': sizeStr,
      };

      if (spec.platform != null) {
        entry['platform'] = spec.platform;
      }

      images.add(entry);
    }

    final contentsJson = {
      'images': images,
      'info': {
        'author': 'flutter_icon_forge',
        'version': 1,
      },
    };

    final jsonFile = File('$basePath/Contents.json');
    await jsonFile.writeAsString(
      const JsonEncoder.withIndent('  ').convert(contentsJson),
    );

    if (config.verbose) {
      print('   ✓ Contents.json written');
    }
  }
}
