# 🔥 Flutter Icon Forge

> Generate app icons for **Android, iOS, macOS, and Web** from a single image — in one command.

[![pub.dev](https://img.shields.io/pub/v/flutter_icon_forge.svg)](https://pub.dev/packages/flutter_icon_forge)
[![CI](https://github.com/yourusername/flutter_icon_forge/actions/workflows/ci.yml/badge.svg)](https://github.com/yourusername/flutter_icon_forge/actions)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

---

## ✨ Features

- 🤖 **Android** — All mipmap densities (mdpi → xxxhdpi) + adaptive icons
- 🍎 **iOS** — All required sizes + `Contents.json` for Xcode
- 🖥️  **macOS** — Full icon set + `Contents.json` for Xcode
- 🌐 **Web** — Favicon, PWA icons, Apple touch icon, manifest.json update
- ⚡ **One command** — Just run `dart run flutter_icon_forge`
- 📋 **YAML config** — Simple `flutter_icon_forge.yaml` in your project root

---

## 🚀 Quick Start

### 1. Add to your Flutter project

```yaml
# pubspec.yaml
dev_dependencies:
  flutter_icon_forge:
    git:
      url: https://github.com/yourusername/flutter_icon_forge.git
```



### 2. Create your config

Create `flutter_icon_forge.yaml` in your Flutter project root:

```yaml
image: assets/icon.png   # Path to your source image (1024x1024 recommended)
android: true
ios: true
macos: true
web: true
```

### 3. Run it!

```bash
dart run flutter_icon_forge
```

That's it. ✅ All icons are generated and placed in the correct locations.

---

## 📁 What Gets Generated

### Android
```
android/app/src/main/res/
  mipmap-mdpi/     ic_launcher.png (48x48)
  mipmap-hdpi/     ic_launcher.png (72x72)
  mipmap-xhdpi/    ic_launcher.png (96x96)
  mipmap-xxhdpi/   ic_launcher.png (144x144)
  mipmap-xxxhdpi/  ic_launcher.png (192x192)
  mipmap-anydpi-v26/ ic_launcher.xml (adaptive icon)
  + round icons and adaptive foreground layers
```

### iOS
```
ios/Runner/Assets.xcassets/AppIcon.appiconset/
  Icon-App-20x20@2x.png ... Icon-App-1024x1024@1x.png
  Contents.json
```

### macOS
```
macos/Runner/Assets.xcassets/AppIcon.appiconset/
  app_icon_16.png ... app_icon_1024.png
  Contents.json
```

### Web
```
web/
  favicon.ico            (multi-size: 16, 32, 48)
  favicon-16x16.png
  favicon-32x32.png
  apple-touch-icon.png   (180x180)
  icon-192.png
  icon-512.png
  icons/
    Icon-192.png
    Icon-512.png
    Icon-maskable-192.png
    Icon-maskable-512.png
  manifest.json          (icons section updated)
```

---

## ⚙️ Configuration

Full `flutter_icon_forge.yaml` options:

```yaml
# Source image (required)
image: assets/icon.png

# Platforms
android: true
ios: true
macos: true
web: true

# iOS transparency handling
# iOS icons must not have alpha channel
remove_alpha_ios: true
background_color: "#ffffff"   # Background to composite transparent icons onto

# Custom output paths (optional)
# android_output: android/app/src/main/res
# ios_output: ios/Runner/Assets.xcassets/AppIcon.appiconset
# macos_output: macos/Runner/Assets.xcassets/AppIcon.appiconset
# web_output: web

# Verbose output
verbose: false
```

---

## 🖥️ CLI Options

You can also pass options directly without a config file:

```bash
# Specify image directly
dart run flutter_icon_forge --image assets/my_icon.png

# Only generate for specific platforms
dart run flutter_icon_forge --image assets/icon.png --no-macos --no-web

# Verbose output
dart run flutter_icon_forge --image assets/icon.png --verbose

# Use a custom config file
dart run flutter_icon_forge --config my_config.yaml

# Help
dart run flutter_icon_forge --help
```

---

## 🖼️ Source Image Guidelines

| Requirement | Detail |
|-------------|--------|
| **Format** | PNG recommended (supports transparency) |
| **Size** | 1024×1024px minimum |
| **Shape** | Square (1:1 aspect ratio) |
| **iOS note** | Transparent areas will be filled with `background_color` |

---

## 🔧 How It Works

```
Your icon.png (1024×1024)
       │
       ├─── Android Generator ──► Resizes to 6 densities, writes adaptive XML
       ├─── iOS Generator     ──► Resizes to 18 sizes, writes Contents.json  
       ├─── macOS Generator   ──► Resizes to 13 sizes, writes Contents.json
       └─── Web Generator     ──► Favicons, PWA icons, updates manifest.json
```




## 📄 License

MIT © [Your Name](https://github.com/yourusername)

---

## 🙏 Inspiration

Inspired by [appicon.co](https://www.appicon.co/) — but fully automated, offline, and integrated into your Flutter workflow.
