# AGENTS.md

Flutter app (Dart >= 3.0.5) listing seasonal fruits, vegetables, and cereals in France. All UI copy and data are French; data is France-only.

## Commands

- Install deps: `flutter pub get`
- Static check: `flutter analyze` (uses `flutter_lints`; run before finishing)
- Tests: `flutter test` (data invariants in `test/data_test.dart`, UI smoke test in `test/widget_test.dart` using mocked `SharedPreferences`)
- Run: `flutter run` (device), `flutter run -d chrome` (web), `flutter run -d windows` (desktop)
- Build release: `flutter build apk --release`, `flutter build appbundle --release`, `flutter build web --release`
- Regenerate Android/iOS launcher icons after changing `assets/logo/` files: `dart run flutter_launcher_icons` (config in `pubspec.yaml`)

`pubspec.lock` is tracked (required for F-Droid's `flutter pub get --enforce-lockfile`); keep it committed when dependencies change. `.github/workflows/release.yml` builds split release APKs on `v*` tags and pins the Flutter version (`flutter-version: '...'`) that the F-Droid recipe extracts.

## Data and assets

- `lib/utils.dart` `getDataFromJsonFile(name)` loads `assets/json/<name>.json`; assets are bundled by directory, so new asset subdirectories must be added under `flutter.assets` in `pubspec.yaml`.
- `assets/json/fruits.json` is a map keyed by string id. Values need `id`, `label`, `type` (exactly `fruit`, `legume`, or `cereale` — filters switch on these), `img_path` (filename under `assets/imgs/`, `null` falls back to `default_fruit.webp`), `months` (array of month-id **strings** `"1"`–`"12"`), and `description`.
- `assets/json/months.json` maps `"1"`–`"12"` to `{id, shortLbl, label}`. Code compares ids as strings and relies on all 12 months existing.
- When adding an item, add the matching image in `assets/imgs/` and test both the calendar and list views. `assets/json/fruits_old.json` is legacy and unused.

## Architecture

- Entry: `lib/main.dart` -> `HomePage` (`lib/pages/home_page.dart`); detail screen is `lib/pages/fruit_detail_page.dart`.
- `HomePage` loads `SharedPreferences` once, then constructs the `Calendrier` and `Liste` tabs with `ValueNotifier`s for filters/sort, shown via `IndexedStack` so both tabs keep state across switches. Preference keys: `showFruits`, `showLegumes`, `showCereales`, `sortBy` (`pertinence` or `alphabet`), `showHomeDialog`.
- `lib/components/` holds the calendar, list, tiles, month chips, and filter button; `lib/theme.dart` defines the Material 3 theme with the bundled Handlee font.
- `Liste` search is prefix-only after diacritic stripping via `formatForSearch`; A–Z sorting uses `compareLabelsAlphabetically` (`lib/utils.dart`). Listeners in `Liste` must preserve the current search text (pass `_searchController.text` or default to it).

## Release / F-Droid

- Version lives in `pubspec.yaml` (`X.Y.Z+N`, N is Android versionCode); tag releases as `vX.Y.Z`.
- F-Droid submission metadata lives in `fdroid/metadata/fr.guev.calendrier_fruits_legumes.yml`: Flutter `srclibs: flutter@stable` with the version read from `.github/workflows/release.yml` and checked out in prebuild; `pub get --enforce-lockfile`; three ABI-split builds (`android-arm`, `android-arm64`, `android-x64`) with outputs `app-{armeabi-v7a,arm64-v8a,x86_64}-release.apk`, versionCodes `N*10+1`/`N*10+2`/`N*10+3` (ABI codes 1/2/3 set in `android/app/build.gradle`), and `CurrentVersionCode` = `N*10+3`. Reproducible builds are not enabled, so no fixed `/upstream` path is used. `Builds[].commit` must be the full 40-char release commit hash (not a tag/branch).
- Upstream store metadata (descriptions, changelogs by versionCode, icon, phone screenshots) lives in `fastlane/metadata/android/{en-US,fr-FR}/`. Add `changelogs/<versionCode>.txt` for every release.
- Asset licensing is documented in `README.md`: product illustrations/fallback are AI-generated with Stable Diffusion 1.5 and edited by the author, `kofi.webp` is a Ko-fi logo exception, Handlee font is SIL OFL 1.1 (`assets/google_fonts/OFL.txt`).
- Do **not** put `Summary`, `Description`, images, or changelogs in the fdroiddata metadata file; they belong upstream in `fastlane/`. Fdroiddata CI (`make-summary-translatable.py`) fails if `Summary` is present.
- `docs/FDROID.md` documents local verification and the submission/tagging flow.
- Android release signing is only configured when `android/key.properties` exists (see `android/key.properties.example`); otherwise release APKs are unsigned (expected for F-Droid, which signs them itself). To install locally on an emulator/device, build debug or sign the unsigned APK with the debug keystore via `apksigner`.

### Release and F-Droid submission procedure

1. Bump `version: X.Y.Z+N` in `pubspec.yaml`.
2. Add `fastlane/metadata/android/en-US/changelogs/N.txt` and `fastlane/metadata/android/fr-FR/changelogs/N.txt` (max 500 chars).
3. Run `flutter pub get --enforce-lockfile`, `flutter analyze`, `flutter test`, `flutter build apk --release --split-per-abi`.
4. Commit all release changes including `pubspec.lock`; the resulting full 40-char commit hash is the build commit used by F-Droid.
5. Update `fdroid/metadata/fr.guev.calendrier_fruits_legumes.yml`: all three `Builds[].commit` = the full 40-char release commit hash (fdroiddata requires a full hash, never a tag/branch), `versionName` = `X.Y.Z`, `versionCode` = `N*10+1`/`N*10+2`/`N*10+3`, `CurrentVersion` = `X.Y.Z`, `CurrentVersionCode` = `N*10+3`; commit this metadata update.
6. Create and push tag `vX.Y.Z` (`git tag vX.Y.Z`, `git push origin main`, `git push origin vX.Y.Z`).
7. Update the fork `guevaran/f-droid-data` (local clone at `C:\Users\guevaran\Projets\f-droid-data`): fast-forward `master` to upstream `fdroid/fdroiddata` `master`, reset/update branch `guev-calendrier-fruits-legumes` from latest `master`, copy `fdroid/metadata/fr.guev.calendrier_fruits_legumes.yml` to `metadata/fr.guev.calendrier_fruits_legumes.yml`, commit (`New app: fr.guev.calendrier_fruits_legumes`), and push to `origin`.
8. Create a merge request from `guevaran/f-droid-data:guev-calendrier-fruits-legumes` to `fdroid/fdroiddata:master`; include repo URL, release commit hash/tag, MIT license, Flutter version, and explain reproducibility status. Stop and confirm before submitting the MR.
