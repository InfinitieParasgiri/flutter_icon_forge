import 'dart:io';
import 'package:yaml/yaml.dart';
import 'package:path/path.dart' as p;

class IconForgeConfig {
  final String? imagePath;
  final bool generateAndroid;
  final bool generateIos;
  final bool generateMacos;
  final bool generateWeb;
  final bool verbose;
  final String? androidOutputPath;
  final String? iosOutputPath;
  final String? macosOutputPath;
  final String? webOutputPath;
  final bool removeAlphaIos; // iOS icons must not have alpha
  final String backgroundColor; // for platforms that don't support transparency

  IconForgeConfig({
    this.imagePath,
    this.generateAndroid = true,
    this.generateIos = true,
    this.generateMacos = true,
    this.generateWeb = true,
    this.verbose = false,
    this.androidOutputPath,
    this.iosOutputPath,
    this.macosOutputPath,
    this.webOutputPath,
    this.removeAlphaIos = true,
    this.backgroundColor = '#ffffff',
  });

  static Future<IconForgeConfig> load({
    required String configPath,
    String? imagePath,
    bool generateAndroid = true,
    bool generateIos = true,
    bool generateMacos = true,
    bool generateWeb = true,
    bool verbose = false,
  }) async {
    final configFile = File(configPath);
    Map yamlConfig = {};

    if (configFile.existsSync()) {
      print('📋 Loading config from $configPath');
      final content = await configFile.readAsString();
      final yaml = loadYaml(content);
      if (yaml is Map) yamlConfig = yaml;
    }

    // CLI args override config file
    return IconForgeConfig(
      imagePath: imagePath ?? yamlConfig['image']?.toString(),
      generateAndroid: yamlConfig['android'] != false && generateAndroid,
      generateIos: yamlConfig['ios'] != false && generateIos,
      generateMacos: yamlConfig['macos'] != false && generateMacos,
      generateWeb: yamlConfig['web'] != false && generateWeb,
      verbose: yamlConfig['verbose'] == true || verbose,
      androidOutputPath: yamlConfig['android_output']?.toString(),
      iosOutputPath: yamlConfig['ios_output']?.toString(),
      macosOutputPath: yamlConfig['macos_output']?.toString(),
      webOutputPath: yamlConfig['web_output']?.toString(),
      removeAlphaIos: yamlConfig['remove_alpha_ios'] != false,
      backgroundColor: yamlConfig['background_color']?.toString() ?? '#ffffff',
    );
  }
}
