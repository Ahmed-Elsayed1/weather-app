# Weather App

A focused Flutter weather assessment application demonstrating WeatherAPI
integration, Cubit state management, clean architecture, localized UI,
responsive layout, and SQLite last-result caching.

The application follows the supplied assessment and reference screen states:
the user enters a city, presses Search, sees a loading state, and receives the
current weather or a friendly error. When a previous successful result exists,
the app can show clearly labelled cached weather while offline or when the
weather service is unavailable.

This repository is a single Flutter application.

## Screenshot

![Weather App initial search screen](docs/screenshots/weather-app.png)

## Requirements

- Flutter 3.29.3 through FVM, or a compatible Flutter SDK on `PATH`
- Dart 3.5 or newer
- A WeatherAPI key from [weatherapi.com](https://www.weatherapi.com/)

## Setup

Install dependencies and generate localization files:

```bash
fvm flutter pub get
fvm flutter gen-l10n
```

Run the application:

```bash
fvm flutter run --dart-define=WEATHER_API_KEY=<your_key>
```

Without FVM, use the equivalent Flutter command:

```bash
flutter run --dart-define=WEATHER_API_KEY=<your_key>
```

`WEATHER_API_KEY` is required and has no source-code default. The key shown in
the assessment PDF must not be copied into source code; provide a valid key at
build or run time with `--dart-define`.

## App Flow

1. Enter a city name in the visible search field.
2. Press the visible Search button, or submit from the keyboard search action.
3. See a loading state while the request is in progress.
4. See current weather for the requested city.
5. See a friendly invalid-city, network, or service error when the request
   cannot produce fresh weather.
6. See the last saved weather result when cached data is available after a
   network or service failure.

Empty input is validated before any API call is attempted.

## Screen States

- Initial search: blue header, city search field, Search button, and an
  instructional empty state.
- Loading: persistent search controls, loading indicator, and waiting message.
- Success: city, country when available, Celsius temperature, feels-like
  temperature, weather description, condition icon, humidity, wind speed,
  pressure, and last-updated time.
- Invalid city: user-friendly city-not-found message that keeps the attempted
  city available for correction.
- Offline cached data: cached weather display with a clear offline/saved-data
  notice and cache timestamp.

The UI is aligned with the supplied reference image for loading, success,
invalid-city, and offline cached-data states.

Recognized weather conditions use bundled Meteocons static SVG illustrations.
Unknown WeatherAPI condition codes fall back to the icon URL provided by
WeatherAPI, then to a bundled generic icon if the remote image cannot load.

## Architecture

The project is flattened into one Flutter app:

```text
lib/app
lib/core
lib/features/weather
test/features/weather
```

Weather keeps a clean dependency flow:

```text
UI -> WeatherCubit -> Use case -> WeatherRepository
   -> Remote or local data source
```

WeatherAPI-specific JSON, HTTP handling, and cache mapping stay in the data
layer. The domain layer exposes API-independent weather values and typed
failures for invalid city, network failure, and service failure.

This project uses a single Flutter package with feature-first Clean
Architecture. Separate packages and monorepo tooling were intentionally
avoided because the assessment contains one bounded feature. The structure
preserves separation of concerns, testability, and maintainability without
introducing unnecessary complexity.

## WeatherAPI

The app uses the WeatherAPI current weather endpoint only:

```text
GET https://api.weatherapi.com/v1/current.json?key=<key>&q=<city>
```

The `q` parameter receives the trimmed city entered by the user. The submitted
runtime is limited to the weather-search flow.

The weather model reads only the fields needed by the assessment and reference
UI:

- City name
- Country when available
- Temperature in Celsius
- Feels-like temperature in Celsius
- Condition description
- Numeric condition code and day/night flag
- WeatherAPI condition icon fallback URL
- Humidity
- Wind speed
- Pressure
- Last-updated timestamp

WeatherAPI may return protocol-relative icon URLs. The data layer normalizes
those URLs before presentation. The presentation layer maps numeric condition
codes to local artwork without matching localized condition text or storing
asset paths in the domain model.

## Offline Cache

The app stores the last successful current-weather result in SQLite. The target
cache table is `cached_current_weather` at database version 4, with one saved
row containing:

- City name
- Country
- Temperature
- Feels-like temperature
- Description
- Numeric condition code
- Day/night flag
- WeatherAPI fallback icon URL
- Humidity
- Wind speed
- Pressure
- Last-updated timestamp
- Fetch timestamp

Expanded weather metric columns are nullable so older cache rows can still be
read after migration. Invalid-city responses do not use unrelated cached data.
Network or service failures may display the saved result, but the UI labels it
as offline or cached and shows when it was last updated.

Recognized cached conditions render from bundled artwork without network
access. Legacy version-3 cache rows remain readable and use their saved
WeatherAPI icon because they do not contain a condition code or day/night flag.

## Artwork Attribution

The app bundles a selected Flat-style subset of
[Meteocons](https://github.com/basmilius/meteocons), licensed under the MIT
License by Bas Milius. Release, integrity, source, and license details are
recorded in [`ATTRIBUTIONS.md`](ATTRIBUTIONS.md).

## Responsive UI

The search field remains visible during loading, success, and error states.
Content is scrollable, keyboard-safe, and constrained to a maximum app surface
width of 600 pixels. The layout is intended to work on compact phones,
landscape orientation, tablets, wide windows, and increased text scale.

## Deliberate Tradeoffs

- Cubit, constructor injection, and two focused use cases preserve clear
  boundaries without a service locator, routing package, or generic base
  classes.
- SQLite is retained because the project already has a small, tested one-row
  cache and deterministic migrations. No unrelated tables or database
  abstractions are introduced.
- Invalid-city, network, and service failures are the only public failure
  categories because they are the distinctions that change user feedback.
- The submitted runtime is mobile-first. Desktop and web dimensions are
  verified as responsive widget viewports; the existing SQLite runtime remains
  the persistence target on supported mobile platforms.

## Quality Checks

```bash
fvm dart format --output=none --set-exit-if-changed .
fvm flutter analyze
fvm flutter test
fvm flutter test --coverage
fvm dart run tool/verify_coverage.dart coverage/lcov.info
fvm flutter build apk --debug --dart-define=WEATHER_API_KEY=review-test-key
```

Tests use mocked HTTP responses and deterministic timestamps. They do not call
the live WeatherAPI service. The coverage gate requires at least 90% aggregate
coverage for non-generated testable code and at least 80% for each critical
weather path.

Regenerate the responsive weather-state golden files only after an intentional UI
change:

```bash
fvm flutter test --update-goldens test/features/weather/presentation/weather_state_golden_test.dart
```
