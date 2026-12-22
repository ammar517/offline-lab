# OFFLINE LAB

**Android Game Offline Conversion Platform**

Version: 0.1.0

---

## Overview

OFFLINE LAB is a professional Android application for analyzing game packages, evaluating offline compatibility, creating local game simulations, and exporting standalone APK packages.

## Pipeline

```
INPUT → ANALYSIS → OFFLINE DEVELOPMENT → SIMULATION → TEST → BUILD → OFFLINE APK
```

## Features (v0.1.0)

- ✅ Splash Screen with system initialization
- ✅ Setup Wizard with permission management
- ✅ Dashboard with system status
- ✅ New Project (APK/OBB/Files import)
- ✅ Project Manager
- ✅ Game Analyzer (engine detection, compatibility scan)
- ✅ Task Manager
- ✅ Log Center
- ✅ Settings (TR/EN)
- 🔄 Offline Engine (BETA — future version)
- 🔄 AI Bot Lab (BETA — future version)
- 🔄 Build Center (BETA — future version)

## Tech Stack

- **Frontend:** Flutter / Dart
- **Android Integration:** Kotlin
- **Build Automation:** GitHub Actions
- **Min Android:** API 24 (Android 7.0)
- **Target Android:** API 34

## Project Structure

```
lib/
├── core/           # Constants, localizations
├── theme/          # Colors, theme
├── navigation/     # App navigation, routes
├── models/         # Data models
├── services/       # Business logic services
├── widgets/        # Reusable UI components
└── screens/        # All app screens
    ├── splash/
    ├── setup/
    ├── dashboard/
    ├── projects/
    ├── analyzer/
    ├── offline_engine/
    ├── bot_lab/
    ├── build_center/
    ├── tasks/
    ├── logs/
    └── settings/
```

## Building

### Local Build
```bash
flutter pub get
flutter build apk --debug
```

### GitHub Actions
Push to `main` branch — APK is automatically built and uploaded as artifact.

## License

MIT License