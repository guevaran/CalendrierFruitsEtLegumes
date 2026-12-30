# F-Droid packaging notes

This app is prepared for inclusion in F-Droid.

- License: MIT (see `LICENSE`); bundled Handlee font is under SIL OFL 1.1 (`assets/google_fonts/OFL.txt`)
- No proprietary services, tracking, or ads; `url_launcher` only opens the Ko-fi donation page
- `pubspec.lock` is tracked so F-Droid builds resolve identical dependency versions
- Static JSON data and WebP images are bundled; the app works offline
- Reproducibility: builds run from a fixed path and ART/baseline profile tasks are disabled; F-Droid runs its own reproducibility verification

## Metadata

The submission metadata file for fdroiddata is kept at
`fdroid/metadata/fr.guev.calendrier_fruits_legumes.yml`.

Key fields:
- package id: `fr.guev.calendrier_fruits_legumes`
- Flutter version pinned via `srclibs: flutter@3.35.6`
- build: `flutter build apk --release --no-pub`
- output: `build/app/outputs/flutter-apk/app-release.apk`
- upstream store metadata: `fastlane/metadata/android/{en-US,fr-FR}/`

The build enables `--enforce-lockfile`, so `pubspec.lock` must be committed and current before tagging.

## Tagging and releases

1. Update `version` in `pubspec.yaml` (`X.Y.Z+N`; `N` is the Android versionCode).
2. Add a changelog file `fastlane/metadata/android/<locale>/changelogs/<N>.txt` (max 500 chars) for each locale.
3. Run `flutter pub get`, `flutter analyze`, `flutter test`, and `flutter build apk --release` on a clean tree.
4. Commit and create an annotated/lightweight tag `vX.Y.Z`; push the tag.
5. Update `fdroid/metadata/fr.guev.calendrier_fruits_legumes.yml` (`Builds.commit`, `versionName`, `versionCode`, `CurrentVersion`, `CurrentVersionCode`) and push a merge request to `fdroiddata` adding that file as `metadata/fr.guev.calendrier_fruits_legumes.yml`.

## Local verification

PowerShell:

```powershell
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

The release APK is written to `build/app/outputs/flutter-apk/app-release.apk`.
Without `android/key.properties` the APK is unsigned (F-Droid re-signs its own builds).

To approximate F-Droid's build, run the build from a fixed path and with a local pub cache:

```powershell
$env:PUB_CACHE = "$PWD\.pub-cache"
flutter config --no-analytics
flutter pub get --enforce-lockfile
flutter build apk --release --no-pub
```

Note: local clean builds produced different APK hashes on Windows (likely build metadata/timestamps), so do not rely on hash equality alone; F-Droid's buildserver runs its own verification. If reproducibility becomes a blocker, inspect APK differences with `diffoscope` or `apksigner verify`/unzip comparisons.
