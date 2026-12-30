# AGENTS.md

Flutter app (Dart >= 3.0.5) listing seasonal fruits, vegetables, and cereals in France. All UI copy and data are French; data is France-only.

## Commands

- Install deps: `flutter pub get`
- Static check: `flutter analyze` (uses `flutter_lints`; run before finishing)
- Tests: `flutter test` (data invariants in `test/data_test.dart`, UI smoke test in `test/widget_test.dart` using mocked `SharedPreferences`)
- Run: `flutter run` (device), `flutter run -d chrome` (web), `flutter run -d windows` (desktop)
- Build release: `flutter build apk --release`, `flutter build appbundle --release`, `flutter build web --release`
- Regenerate Android/iOS launcher icons after changing `assets/logo/` files: `dart run flutter_launcher_icons` (config in `pubspec.yaml`)

`pubspec.lock` is tracked (required for F-Droid's `flutter pub get --enforce-lockfile`); keep it committed when dependencies change. There is no CI workflow.

## Data and assets

- `lib/utils.dart` `getDataFromJsonFile(name)` loads `assets/json/<name>.json`; assets are bundled by directory, so new asset subdirectories must be added under `flutter.assets` in `pubspec.yaml`.
- `assets/json/fruits.json` is a map keyed by string id. Values need `id`, `label`, `type` (exactly `fruit`, `legume`, or `cereale` — filters switch on these), `img_path` (filename under `assets/imgs/`, `null` falls back to `default_fruit.webp`), `months` (array of month-id **strings** `"1"`–`"12"`), and `description`.
- `assets/json/months.json` maps `"1"`–`"12"` to `{id, shortLbl, label}`. Code compares ids as strings and relies on all 12 months existing.
- When adding an item, add the matching image in `assets/imgs/` and test both the calendar and list views. `assets/json/fruits_old.json` is legacy and unused.

## Architecture

- Entry: `lib/main.dart` -> `HomePage` (`lib/pages/home_page.dart`); detail screen is `lib/pages/fruit_detail_page.dart`.
- `HomePage` loads `SharedPreferences` once, then constructs the `Calendrier` and `Liste` tabs with `ValueNotifier`s for filters/sort. Preference keys: `showFruits`, `showLegumes`, `showCereales`, `sortBy` (`pertinence` or `alphabet`), `showHomeDialog`.
- `lib/components/` holds the calendar, list, tiles, month chips, and filter button; `lib/theme.dart` defines the Material 3 theme with the bundled Handlee font.
- `Liste` search is prefix-only after diacritic stripping via `formatForSearch` (`lib/utils.dart`).

## Release / F-Droid

- Version lives in `pubspec.yaml` (`X.Y.Z+N`, N is Android versionCode); tag releases as `vX.Y.Z` (metadata expects the tag in `Builds.commit`).
- F-Droid submission metadata lives in `fdroid/metadata/fr.guev.calendrier_fruits_legumes.yml` (Flutter pinned via `srclibs: flutter@3.35.6`, fixed build path, `pub get --enforce-lockfile`) — update commit tag, versionName/versionCode, and CurrentVersion fields with each release.
- Upstream store metadata (descriptions, changelogs by versionCode, icon, phone screenshots) lives in `fastlane/metadata/android/{en-US,fr-FR}/`. Add `changelogs/<versionCode>.txt` for every release.
- `docs/FDROID.md` documents local verification and the submission/tagging flow.
- Android release signing is only configured when `android/key.properties` exists (see `android/key.properties.example`); otherwise release APKs are unsigned (expected for F-Droid, which signs them itself). To install locally on an emulator/device, build debug or sign the unsigned APK with the debug keystore via `apksigner`.

### Release and F-Droid submission procedure

1. Bump `version: X.Y.Z+N` in `pubspec.yaml`.
2. Add `fastlane/metadata/android/en-US/changelogs/N.txt` and `fastlane/metadata/android/fr-FR/changelogs/N.txt` (max 500 chars).
3. Update `fdroid/metadata/fr.guev.calendrier_fruits_legumes.yml`: `Builds[0].commit` = future `vX.Y.Z` tag, `versionName` = `X.Y.Z`, `versionCode` = `N`, `CurrentVersion` = `X.Y.Z`, `CurrentVersionCode` = `N`.
4. Run `flutter pub get --enforce-lockfile`, `flutter analyze`, `flutter test`, `flutter build apk --release`; commit all changes including `pubspec.lock`.
5. Create and push tag `vX.Y.Z` (`git tag vX.Y.Z`, `git push origin main`, `git push origin vX.Y.Z`).
6. Fork `fdroid/fdroiddata` on GitLab (`https://gitlab.com/fdroid/fdroiddata/-/forks/new`) into the maintainer's account, clone it, copy `fdroid/metadata/fr.guev.calendrier_fruits_legumes.yml` to `metadata/fr.guev.calendrier_fruits_legumes.yml`, commit on a branch, and push to the fork.
7. Open a merge request from the fork branch to `fdroid/fdroiddata` `master` (stop and confirm before submitting); mention repo URL, tag `vX.Y.Z`, MIT license, and pinned Flutter version.
