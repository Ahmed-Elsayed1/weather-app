# Weather App

A focused Flutter weather application demonstrating WeatherAPI integration,
Cubit state management, clean architecture, offline caching, responsive UI,
localization, and deterministic tests.

The application implements the supplied assessment workflow: enter a city,
search for its current weather, and display the city, Celsius temperature,
condition description, and condition icon.

## Requirements

- Flutter 3.29.3, configured through FVM
- Dart 3.5 or newer
- A WeatherAPI key from [weatherapi.com](https://www.weatherapi.com/)

## Setup

```bash
fvm flutter pub get
fvm flutter gen-l10n
```

Run the application:

```bash
fvm flutter run --dart-define=WEATHER_API_KEY=<your_key>
```

With the required Flutter SDK already on `PATH`, the equivalent command is:

```bash
flutter run --dart-define=WEATHER_API_KEY=<your_key>
```

`WEATHER_API_KEY` is required and has no source-code default. The application
throws a clear startup configuration error when it is missing.

## Architecture

The repository is a single Flutter package with app composition and shared
infrastructure under `lib/app` and `lib/core`. Weather follows:

```text
UI -> WeatherCubit -> Use case -> WeatherRepository
   -> Remote or local data source
```

WeatherAPI-specific JSON and HTTP errors remain in the data layer. The domain
contains API-independent weather values and three public failures: invalid
city, network, and service.

## WeatherAPI

```text
GET https://api.weatherapi.com/v1/current.json?key=<key>&q=<city>
```

Only fields required by the assessment are parsed. Protocol-relative weather
icons are converted to HTTPS before presentation.

## Offline Cache

The last successful response is stored in one SQLite row with its fetch time.
When a network or service request fails, saved weather is displayed with a
clear cached-data message and timestamp. Invalid-city responses never return
unrelated cached data.

## Responsive UI

The search form stays visible during loading and errors. Content is scrollable
and constrained to a 600-pixel maximum width, supporting compact phones,
landscape, tablets, wide windows, and increased text scale.

## Quality Checks

```bash
fvm dart format . --set-exit-if-changed
fvm flutter analyze
fvm flutter test
fvm flutter build apk --debug --dart-define=WEATHER_API_KEY=review-test-key
```

Tests use mocked HTTP responses and deterministic timestamps. They do not call
the live WeatherAPI service.
