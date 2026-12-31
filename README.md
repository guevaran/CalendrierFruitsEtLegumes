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

MIT (see `LICENSE`).

The MIT License covers the source code, JSON data, application logo and icons in `assets/logo/`, and other project-created assets, except for third-party materials and assets explicitly identified below.

### Asset licensing and provenance

- `assets/imgs/` — Product illustrations and fallback image (except `kofi.webp`): generated using Stable Diffusion 1.5, released under the CreativeML OpenRAIL-M license, and edited by Nicolas GUEVARA. These images are distributed as part of this project under the MIT License, to the extent that applicable rights can be licensed, and subject to applicable laws and third-party rights. See "AI-generated images" below.
- `assets/imgs/kofi.webp` — Exception: this is the Ko-fi logo, a trademark and asset of Ko-fi. It is not covered by the MIT License and is used solely to identify and link to the Ko-fi donation service. All rights belong to their respective owners.
- `assets/logo/` — Application logo, adaptive icon and variants, prepared for this project by Nicolas GUEVARA and released under the MIT License.
- `assets/google_fonts/Handlee-Regular.ttf` — Handlee font, Copyright (c) 2011 Joe Prince, Vissol Ltd., licensed under the SIL Open Font License 1.1 (see `assets/google_fonts/OFL.txt`).
- `assets/json/` (`fruits.json`, `months.json`) — Seasonality data and descriptions created for this project and released under the MIT License.

### AI-generated images

Some images included in this application were generated using Stable Diffusion 1.5, released under the [CreativeML OpenRAIL-M license](https://github.com/CompVis/stable-diffusion/blob/main/LICENSE).

Under that license, the model's licensors do not claim ownership of the outputs generated using the model, subject to the license terms.

The generated images are distributed as part of this project under the MIT License, to the extent that applicable rights can be licensed. Their use, reproduction, modification and distribution remain subject to applicable laws and third-party rights.

AI-generated images may not qualify for copyright protection in all jurisdictions. Any applicable intellectual property rights are therefore subject to the laws of the relevant jurisdiction.

Stable Diffusion is acknowledged solely as the technology used to generate some of the visual content. This acknowledgment does not imply any endorsement, sponsorship or affiliation with Stability AI or other model contributors.

## Acknowledgements

- Google Fonts — Handlee, licensed under the SIL Open Font License 1.1.
