import 'dart:io';
import 'package:args/args.dart';
import 'package:flutter_icon_forge/flutter_icon_forge.dart';

void main(List<String> arguments) async {
  final parser = ArgParser()
    ..addOption('image', abbr: 'i', help: 'Path to source image (min 1024x1024 recommended)')
    ..addOption('config', abbr: 'c', defaultsTo: 'flutter_icon_forge.yaml', help: 'Path to config file')
    ..addFlag('android', defaultsTo: true, help: 'Generate Android icons')
    ..addFlag('ios', defaultsTo: true, help: 'Generate iOS icons')
    ..addFlag('macos', defaultsTo: true, help: 'Generate macOS icons')
    ..addFlag('web', defaultsTo: true, help: 'Generate Web favicon')
    ..addFlag('verbose', abbr: 'v', defaultsTo: false, help: 'Show detailed output')
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Show usage');

  ArgResults args;
  try {
    args = parser.parse(arguments);
  } catch (e) {
    printError('Invalid arguments: $e');
    print(parser.usage);
    exit(1);
  }

  if (args['help']) {
    printBanner();
    print(parser.usage);
    exit(0);
  }

  printBanner();

  // Load config
  final config = await IconForgeConfig.load(
    configPath: args['config'],
    imagePath: args['image'],
    generateAndroid: args['android'],
    generateIos: args['ios'],
    generateMacos: args['macos'],
    generateWeb: args['web'],
    verbose: args['verbose'],
  );

  if (config.imagePath == null || config.imagePath!.isEmpty) {
    printError('No image specified! Use --image flag or set "image" in flutter_icon_forge.yaml');
    print('\nExample:');
    print('  dart run flutter_icon_forge --image assets/icon.png');
    print('\nOr create flutter_icon_forge.yaml:');
    print('  image: assets/icon.png');
    exit(1);
  }

  final imageFile = File(config.imagePath!);
  if (!imageFile.existsSync()) {
    printError('Image not found: ${config.imagePath}');
    exit(1);
  }

  // Check we're in a Flutter project
  if (!File('pubspec.yaml').existsSync()) {
    printError('No pubspec.yaml found. Run this command from your Flutter project root.');
    exit(1);
  }

  print('📁 Source image: ${config.imagePath}');
  print('');

  final generator = IconGenerator(config: config);
  await generator.generate();

  print('');
  print('✅ Done! All icons generated successfully.');
  print('');
  print('💡 Tip: Run "flutter clean && flutter run" to see your new icons.');
}

void printBanner() {
  print('');
  print('╔══════════════════════════════════════╗');
  print('║        Flutter Icon Forge 🔥         ║');
  print('║   Auto-generate icons for all        ║');
  print('║   platforms from one image           ║');
  print('╚══════════════════════════════════════╝');
  print('');
}

void printError(String message) {
  print('\n❌ Error: $message\n');
}
