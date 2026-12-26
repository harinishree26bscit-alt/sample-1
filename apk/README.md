# apk/ — Vaulta Release Artifacts

Release APKs built from [`Source-Code/`](../Source-Code/) are copied here for easy sideloading. Generated `.apk` / `.aab` binaries are kept local and excluded from Git commits.

## Latest Local Build

- **Artifact:** `vaulta-1.0.0.apk` (`51.01 MB`, `53,488,860` bytes)
- **Package ID:** `com.example.vaulta`
- **Version:** `1.0.0` (`+1`)

## Rebuild & Install

```powershell
cd ..\Source-Code
flutter build apk --release
Copy-Item .\build\app\outputs\flutter-apk\app-release.apk ..\apk\vaulta-1.0.0.apk

# Install onto a connected Android device
adb install -r ..\apk\vaulta-1.0.0.apk
```

Release builds currently use the Flutter debug signing config for easy testing. Configure a dedicated release keystore before publishing to the Play Store.
