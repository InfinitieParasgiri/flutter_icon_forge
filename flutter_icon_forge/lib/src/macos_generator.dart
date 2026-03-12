import 'dart:convert';
import 'dart:io';
import 'package:image/image.dart' as img;
import 'config.dart';
import 'image_utils.dart';

class MacosIconSpec {
  final int size;
  final int scale;

  const MacosIconSpec({required this.size, required this.scale});

  int get pixelSize => size * scale;
  String get filename => 'app_icon_${pixelSize}.png';
}

class MacosGenerator {
  final IconForgeConfig config;

  static const List<MacosIconSpec> _specs = [
    MacosIconSpec(size: 16,   scale: 1),
    MacosIconSpec(size: 16,   scale: 2),
    MacosIconSpec(size: 32,   scale: 1),
    MacosIconSpec(size: 32,   scale: 2),
    MacosIconSpec(size: 64,   scale: 1),
    MacosIconSpec(size: 64,   scale: 2),
    MacosIconSpec(size: 128,  scale: 1),
    MacosIconSpec(size: 128,  scale: 2),
    MacosIconSpec(size: 256,  scale: 1),
    MacosIconSpec(size: 256,  scale: 2),
    MacosIconSpec(size: 512,  scale: 1),
    MacosIconSpec(size: 512,  scale: 2),
    MacosIconSpec(size: 1024, scale: 1),
  ];

  MacosGenerator({required this.config});

  Future<void> generate(img.Image sourceImage) async {
    final basePath = config.macosOutputPath ??
        'macos/Runner/Assets.xcassets/AppIcon.appiconset';

    print('🖥️  Generating macOS icons...');

    if (!Directory('macos').existsSync()) {
      print('   ⚠️  macOS directory not found');
      print('   ℹ️  Skipping macOS (not a Flutter macOS project?)');
      return;
    }

    await Directory(basePath).create(recursive: true);

    int count = 0;
    final imageEntries = <Map<String, dynamic>>[];

    for (final spec in _specs) {
      final resized = ImageUtils.resize(sourceImage, spec.pixelSize, spec.pixelSize);
      final outputPath = '$basePath/${spec.filename}';
      await ImageUtils.savePng(resized, outputPath);

      imageEntries.add({
        'filename': spec.filename,
        'size': spec.size,
        'scale': spec.scale,
      });

      if (config.verbose) {
        print('   ✓ ${spec.filename} (${spec.pixelSize}x${spec.pixelSize})');
      }
      count++;
    }

    await _writeContentsJson(basePath, imageEntries);

    print('   ✅ macOS: $count icons generated in $basePath');
  }

  Future<void> _writeContentsJson(
    String basePath,
    List<Map<String, dynamic>> entries,
  ) async {
    final images = entries.map((e) {
      final size = e['size'] as int;
      final scale = e['scale'] as int;
      return {
        'filename': e['filename'],
        'idiom': 'mac',
        'scale': '${scale}x',
        'size': '${size}x${size}',
      };
    }).toList();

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
