# World Passport

World Passport is a Flutter educational geography and travel app. Explore countries and territories, discover landmarks, collect virtual passport stamps, and test your flag knowledge.

## Features
- Demo login, validated form, Remember Me and a protected GoRouter home route.
- Country catalogue with server-side pages of 50, automatic loading near the bottom, and retry.
- Search by country or capital and region filtering across the full catalogue.
- Country details, bundled landmark photos with attribution, local capital time, interactive map.
- Passport stamps, flag challenge, XP, achievements and light/dark theme.
- Local progress and preferences, retained across app restarts.

## Architecture
- `lib/main.dart`: entry point and app root.
- `lib/models/`: Country model, with `Country.fromJson`.
- `lib/services/`: Dio HTTP service, pagination, UTF-8/JSON decoding, friendly error mapping and page cache.
- `lib/providers/`: Riverpod service, catalogue, all-country and stamp providers; local session and theme state.
- `lib/navigation/`: GoRouter routes, path parameters, object passing and redirect guard.
- `lib/screens/`: application screens.
- `lib/widgets/`: reusable cards, map, flags, photo credits and loading/error UI.
- `lib/theme/`: shared colors and ThemeData.
- `lib/live_clock.dart` and `lib/country_timezones.dart`: capital-local clocks.

The main catalogue requests the first page, then additional pages as the user scrolls. Search, filter, passport, quiz and all-destinations map can request the full catalogue; they share successful pages through the service cache. Riverpod exposes asynchronous results and stamp state. Local login/theme preferences and quiz progress use SharedPreferences. Login is a demonstration, not a production authentication system.

## Packages
See `pubspec.yaml` for constraints and `pubspec.lock` for resolved versions:
- Flutter / Dart, Material UI and Cupertino Icons: UI.
- Dio: HTTP client.
- Flutter Riverpod: state management.
- GoRouter: routing and redirect.
- SharedPreferences: local persistence.
- Flutter Map, LatLong2: maps and coordinates.
- URL Launcher: external links.
- Timezone: local time.
- Flutter Test and Flutter Lints: development checks.

## API and assets
- Countries: https://countries.dev/countries
- Map tiles: OpenStreetMap; attribution is shown on the map.
- 250 bundled landmark photographs; see [photo credits](assets/countries/PHOTO_CREDITS.md) for sources, artists and licenses. Some image descriptions may require further visual review.
- Online country data, flag images and map tiles require internet access.

## Screenshots
| Login Screen | Home Screen |
| --- | --- |
| <img src="docs/screenshots/login.webp" alt="Login screen" width="270"> | <img src="docs/screenshots/home.webp" alt="Home screen with world map" width="270"> |

## Run and verify
Use the Flutter SDK compatible with the version constraints in pubspec.yaml.
```sh
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run -d chrome
flutter build apk --release
```

The APK will be at `build/app/outputs/flutter-apk/app-release.apk`. Download the published Android APK from [GitHub Releases](https://github.com/alzazyfars515-ui/World-Passport/releases).

## Submission
Use a public GitHub repository, meaningful commits, screenshots from the final build, and a verified release APK. Do not commit signing credentials, local properties, generated caches or build directories. Before making the repo public, review image attribution and applicable licenses.

University Flutter final project.
