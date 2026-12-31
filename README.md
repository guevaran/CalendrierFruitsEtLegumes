<p align="center">
	<img src="assets/logo/logo.png" alt="Calendrier Fruits et Légumes" height="120" />
</p>

# Calendrier Fruits et Légumes

Free mobile application to find fruits, vegetables, and cereals that are in season in France.

Note: Data is France-focused. Results are not suitable outside France.

## Features

-   Seasonal calendar view by month
-   List view with search and A–Z sorting
-   Filters: Fruits, Vegetables, Cereals
-   Local preferences saved on device (show/hide filters, sort)
-   Detail pages with description and seasonality per item

## Tech stack

-   Flutter 3.35.6 (pinned in `.github/workflows/release.yml`), Dart >= 3.0.5
-   Packages: shared_preferences, url_launcher, scrollable_positioned_list, linked_scroll_controller, simple_icons
-   Assets: images in `assets/imgs/`, JSON data in `assets/json/`

## Getting started

Prerequisites:

-   Flutter installed and on PATH
-   A device/emulator (Android/iOS) or a desktop/web target enabled

Install dependencies:

```powershell
flutter pub get
```

Run (pick a connected device or target):

```powershell
# Mobile (auto-detects a connected device)
flutter run

# Web
flutter run -d chrome

# Windows desktop (if enabled)
flutter config --enable-windows-desktop; flutter run -d windows
```

## Build

```powershell
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS (on macOS with Xcode)
flutter build ios --release

# Web
flutter build web --release

# Windows
flutter build windows --release
```

Outputs are generated under `build/`.

## Project structure (partial)

-   `lib/` — Flutter code (pages, components, theme, utils)
    -   `pages/` — Home and detail screens
    -   `components/` — UI widgets (calendar, list, tiles)
    -   `theme.dart` — Color scheme and fonts (bundled Handlee)
-   `assets/json/` — Data files (`months.json`, `fruits.json`)
-   `assets/imgs/` — Product images (fallback provided)
-   `assets/logo/` — App icons and logo

## Data and privacy

-   The app reads static JSON from `assets/json/` and stores simple preferences locally (`shared_preferences`).
-   No tracking, analytics, or external data collection. External links may open your browser (Ko‑fi).

## Contributing

Issues and PRs are welcome. If you add items, update both the JSON data and images, and test calendar and list views.

## License

MIT (see `LICENSE`). This covers the source code, the JSON data, the original product
illustrations in `assets/imgs/`, and the app logo/icons in `assets/logo/`.

### Asset licensing and provenance

-   `assets/imgs/` (product illustrations and fallback image) and `assets/logo/` (logo, adaptive
    icon and variants): original works created by Nicolas GUEVARA for this project and released
    under the MIT License.
-   `assets/google_fonts/Handlee-Regular.ttf`: Handlee font, Copyright (c) 2011 Joe Prince,
    Vissol Ltd., licensed under the SIL Open Font License 1.1 (see
    `assets/google_fonts/OFL.txt`).
-   `assets/json/` (`fruits.json`, `months.json`): seasonality data and descriptions created for
    this project and released under the MIT License.

## Acknowledgements

-   Google Fonts (Handlee) — SIL Open Font License 1.1
