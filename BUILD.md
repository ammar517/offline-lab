# BUILD

## Debug APK

```bash
flutter build apk --debug
```

## Release APK

```bash
flutter build apk --release
```

## GitHub Actions

The workflow automatically builds on push to `main`:

1. Checkout code
2. Setup Java 17
3. Setup Flutter 3.24
4. Install dependencies
5. Static analysis
6. Run tests
7. Build debug APK
8. Upload artifact

Artifact name: `offline-lab-v0.1.0-debug`