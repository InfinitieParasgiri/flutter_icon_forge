import 'dart:convert';
import 'dart:io';
import 'package:image/image.dart' as img;
import 'config.dart';
import 'image_utils.dart';

class WebIconSpec {
  final int size;
  final String filename;
  final String purpose;

  const WebIconSpec({
    required this.size,
    required this.filename,
    required this.purpose,
  });
}

class WebGenerator {
  final IconForgeConfig config;

  static const List<WebIconSpec> _specs = [
    WebIconSpec(size: 16,  filename: 'favicon-16x16.png',    purpose: 'favicon'),
    WebIconSpec(size: 32,  filename: 'favicon-32x32.png',    purpose: 'favicon'),
    WebIconSpec(size: 48,  filename: 'favicon-48x48.png',    purpose: 'favicon'),
    WebIconSpec(size: 180, filename: 'apple-touch-icon.png', purpose: 'apple-touch-icon'),
    WebIconSpec(size: 192, filename: 'icon-192.png',         purpose: 'pwa'),
    WebIconSpec(size: 512, filename: 'icon-512.png',         purpose: 'pwa'),
    WebIconSpec(size: 270, filename: 'mstile-150x150.png',   purpose: 'ms-tile'),
  ];

  WebGenerator({required this.config});

  Future<void> generate(img.Image sourceImage) async {
    final basePath = config.webOutputPath ?? 'web';

    print('🌐 Generating Web icons...');

    if (!Directory(basePath).existsSync()) {
      print('   ⚠️  web/ directory not found');
      print('   ℹ️  Skipping Web (not a Flutter web project?)');
      return;
    }

    int count = 0;

    for (final spec in _specs) {
      final resized = ImageUtils.resize(sourceImage, spec.size, spec.size);
      await ImageUtils.savePng(resized, '$basePath/${spec.filename}');
      if (config.verbose) {
        print('   ✓ ${spec.filename} (${spec.size}x${spec.size})');
      }
      count++;
    }

    await _generateFaviconIco(sourceImage, basePath);
    await _generateFlutterWebIcons(sourceImage, basePath);
    await _updateManifest(basePath);
    count += 5;

    print('   ✅ Web: $count files generated in $basePath');
  }

  Future<void> _generateFaviconIco(img.Image source, String basePath) async {
    final icoBytes = img.encodeIco([
      ImageUtils.resize(source, 16, 16),
      ImageUtils.resize(source, 32, 32),
      ImageUtils.resize(source, 48, 48),
    ]);
    await File('$basePath/favicon.ico').writeAsBytes(icoBytes);
    if (config.verbose) print('   ✓ favicon.ico (16, 32, 48)');
  }

  Future<void> _generateFlutterWebIcons(img.Image source, String basePath) async {
    final iconsDir = '$basePath/icons';
    await Directory(iconsDir).create(recursive: true);
    for (final entry in [
      ['Icon-192.png', 192],
      ['Icon-512.png', 512],
      ['Icon-maskable-192.png', 192],
      ['Icon-maskable-512.png', 512],
    ]) {
      final size = entry[1] as int;
      await ImageUtils.savePng(
        ImageUtils.resize(source, size, size),
        '$iconsDir/${entry[0]}',
      );
      if (config.verbose) print('   ✓ icons/${entry[0]} (${size}x${size})');
    }
  }

  Future<void> _updateManifest(String basePath) async {
    final manifestFile = File('$basePath/manifest.json');
    Map<String, dynamic> manifest = {};
    if (manifestFile.existsSync()) {
      try {
        manifest = Map<String, dynamic>.from(
          jsonDecode(await manifestFile.readAsString()) as Map,
        );
      } catch (_) {}
    }
    manifest['icons'] = [
      {'src': 'icons/Icon-192.png',          'sizes': '192x192', 'type': 'image/png', 'purpose': 'any'},
      {'src': 'icons/Icon-512.png',          'sizes': '512x512', 'type': 'image/png', 'purpose': 'any'},
      {'src': 'icons/Icon-maskable-192.png', 'sizes': '192x192', 'type': 'image/png', 'purpose': 'maskable'},
      {'src': 'icons/Icon-maskable-512.png', 'sizes': '512x512', 'type': 'image/png', 'purpose': 'maskable'},
    ];
    await manifestFile.writeAsString(const JsonEncoder.withIndent('  ').convert(manifest));
    if (config.verbose) print('   ✓ manifest.json updated');
  }
}
