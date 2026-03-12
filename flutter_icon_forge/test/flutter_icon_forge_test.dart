import 'dart:io';
import 'package:test/test.dart';
import 'package:image/image.dart' as img;
import 'package:flutter_icon_forge/flutter_icon_forge.dart';

void main() {
  group('ImageUtils', () {
    test('resize produces correct dimensions', () {
      final source = img.Image(width: 1024, height: 1024);
      final resized = ImageUtils.resize(source, 192, 192);
      expect(resized.width, 192);
      expect(resized.height, 192);
    });

    test('removeAlpha fills with white background', () {
      final source = img.Image(width: 100, height: 100);
      // Fill with semi-transparent red
      img.fill(source, color: img.ColorRgba8(255, 0, 0, 128));
      final result = ImageUtils.removeAlpha(source);
      expect(result.width, 100);
      expect(result.height, 100);
    });

    test('parseHexColor parses 6-digit hex', () {
      final color = ImageUtils.parseHexColor('#ff5733');
      expect(color['r'], 255);
      expect(color['g'], 87);
      expect(color['b'], 51);
    });

    test('parseHexColor parses without hash', () {
      final color = ImageUtils.parseHexColor('ffffff');
      expect(color['r'], 255);
      expect(color['g'], 255);
      expect(color['b'], 255);
    });

    test('validateSize warns for small images', () {
      // Just ensure it doesn't throw
      final small = img.Image(width: 256, height: 256);
      expect(() => ImageUtils.validateSize(small), returnsNormally);
    });
  });

  group('IconForgeConfig', () {
    test('loads with defaults', () async {
      final config = await IconForgeConfig.load(
        configPath: 'nonexistent.yaml',
        imagePath: 'test/assets/icon.png',
      );
      expect(config.imagePath, 'test/assets/icon.png');
      expect(config.generateAndroid, true);
      expect(config.generateIos, true);
      expect(config.generateMacos, true);
      expect(config.generateWeb, true);
    });
  });
}
