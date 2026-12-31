# F-Droid packaging notes

This app is prepared for inclusion in F-Droid.

- License: MIT (see `LICENSE`); bundled Handlee font is under SIL OFL 1.1 (`assets/google_fonts/OFL.txt`)
- No proprietary services, tracking, or ads; `url_launcher` only opens the Ko-fi donation page
- `pubspec.lock` is tracked so F-Droid builds resolve identical dependency versions
- Static JSON data and WebP images are bundled; the app works offline
- Reproducible builds are not enabled (F-Droid signs the APKs); the recipe does not need a fixed `/upstream` path. ART/baseline profile tasks are still disabled in `android/app/build.gradle`
- Release builds are split per ABI: `armeabi-v7a`, `arm64-v8a`, and `x86_64`
- Flutter version is pinned in `.github/workflows/release.yml` (`flutter-version: '3.35.6'`), read by the F-Droid recipe (`srclibs: flutter@stable` + checkout in prebuild)
- Asset licensing: original illustrations/logo are MIT; Handlee font is SIL OFL 1.1 (`assets/google_fonts/OFL.txt`); see README

## Metadata

The submission metadata file for fdroiddata is kept at
`fdroid/metadata/fr.guev.calendrier_fruits_legumes.yml`.

Key fields:
- package id: `fr.guev.calendrier_fruits_legumes`
- Flutter version: `srclibs: flutter@stable`, checked out from the value in `.github/workflows/release.yml`
- build: `flutter build apk --release --no-pub --split-per-abi --target-platform=<abi>` for `android-arm`, `android-arm64`, and `android-x64`
- outputs: `build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk`, `app-arm64-v8a-release.apk`, `app-x86_64-release.apk`
- version codes: Flutter `--split-per-abi` adds ABI offsets (`armeabi-v7a` +1000, `arm64-v8a` +2000, `x86_64` +4000), so `VercodeOperation` is `%c + 1000/2000/4000` (e.g. pubspec `1.0.2+5` → `1005`, `2005`, `4005`; `CurrentVersionCode: 4005`)
- upstream store metadata: `fastlane/metadata/android/{en-US,fr-FR}/`

The build enables `--enforce-lockfile`, so `pubspec.lock` must be committed and current before tagging.

## Tagging and releases

1. Update `version` in `pubspec.yaml` (`X.Y.Z+N`; `N` is the Android versionCode).
2. Add a changelog file `fastlane/metadata/android/<locale>/changelogs/<N>.txt` (max 500 chars) for each locale.
3. Run `flutter pub get --enforce-lockfile`, `flutter analyze`, `flutter test`, and `flutter build apk --release --split-per-abi` on a clean tree.
4. Commit all release changes and record the full 40-char commit hash.
5. Update `fdroid/metadata/fr.guev.calendrier_fruits_legumes.yml` (all `Builds[].commit` = full commit hash, not a tag/branch; `versionName` = `X.Y.Z`; `versionCode` = `N+1000`/`N+2000`/`N+4000`; `CurrentVersion` = `X.Y.Z`; `CurrentVersionCode` = `N+4000`), commit, create tag `vX.Y.Z`, and push `main` and the tag.
6. Update the fork `guevaran/f-droid-data` from upstream `master`, copy the metadata file to `metadata/fr.guev.calendrier_fruits_legumes.yml`, commit, push a branch, and open a merge request against `fdroid/fdroiddata` `master`.

## Local verification

PowerShell:

```powershell
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build apk --release --split-per-abi
```

The split release APKs are written to `build/app/outputs/flutter-apk/`
(`app-armeabi-v7a-release.apk`, `app-arm64-v8a-release.apk`, `app-x86_64-release.apk`).
Without `android/key.properties` the APKs are unsigned (F-Droid re-signs its own builds).

To approximate F-Droid's build with a local pub cache:

```powershell
$env:PUB_CACHE = "$PWD\.pub-cache"
flutter config --no-analytics
flutter pub get --enforce-lockfile
flutter build apk --release --no-pub --split-per-abi
```
