Here’s the updated README for the focused **weather_app** project:

# Weather App

A modular Flutter application for searching and displaying current weather information using WeatherAPI.

The project demonstrates Clean Architecture, Cubit state management, responsive Flutter UI, structured error handling, secure API configuration, and SQLite offline caching.

---

## Overview

Weather App allows users to:

* Search for current weather by city name
* View the current temperature in Celsius
* View the weather condition and description
* See an icon representing the current weather
* Handle invalid city names and network failures gracefully
* Retry failed weather requests
* Access the last successfully fetched weather data while offline
* Use the application across small and large screen sizes

The application is focused entirely on the weather-search experience and does not require registration or authentication.

---

## Architecture

The project uses a Flutter monorepo structure managed with Dart workspaces and Melos.

```text
weather_app/
├── pubspec.yaml
├── melos.yaml
│
├── weather_app/
│   ├── lib/
│   │   ├── main.dart
│   │   └── src/
│   │       ├── app/
│   │       └── core/
│   │           └── di/
│   └── pubspec.yaml
│
└── packages/
    ├── common/
    │   ├── lib/
    │   │   ├── theme/
    │   │   ├── tokens/
    │   │   └── widgets/
    │   └── pubspec.yaml
    │
    └── weather_module/
        ├── lib/
        │   └── src/
        │       ├── data/
        │       ├── domain/
        │       └── presentation/
        └── pubspec.yaml
```

The weather feature follows Clean Architecture principles:

```text
Presentation
    ↓
Cubit
    ↓
Use Case
    ↓
Repository Contract
    ↓
Repository Implementation
    ↓
Remote and Local Data Sources
```

### Layers

* `data/`

  * WeatherAPI remote data source
  * SQLite local data source
  * API response models
  * Cached weather models
  * Repository implementation

* `domain/`

  * Weather entities
  * Repository contracts
  * Typed failures
  * Weather use cases

* `presentation/`

  * Weather Cubit
  * Immutable weather states
  * Weather search page
  * Search form
  * Weather result card
  * Loading, empty, cached, and error views

---

## Features

### City Search

* Search for weather using a city name
* Visible city input field
* Dedicated Search button
* Keyboard Search action support
* Leading and trailing whitespace removal
* Empty input validation
* Duplicate request prevention while loading

### Current Weather

The result card displays:

* City name
* Current temperature in Celsius
* Weather condition description
* Weather condition icon
* Last-updated information where available

### State Management

The project uses `flutter_bloc` with Cubit.

The weather flow supports states for:

* Initial
* Loading
* Success
* Invalid input
* Invalid city
* Network failure
* API failure
* Cached offline success

Business logic is kept outside Flutter widgets.

### Error Handling

The app provides user-friendly messages for:

* Empty city input
* Invalid or unknown city names
* No internet connection
* Request timeout
* WeatherAPI authorization errors
* WeatherAPI rate limits
* Server errors
* Invalid or malformed API responses

Raw exceptions, HTTP status codes, and stack traces are not displayed to users.

A Retry action is provided for recoverable request failures.

### Offline Caching

* The last successful weather response is cached in SQLite
* Cached weather can be displayed when the network is unavailable
* Cached results are clearly identified as saved or offline data
* The cached result includes its last-updated timestamp
* The app does not present cached information as fresh data

### Responsive Design

The interface supports:

* Small Android devices
* Standard mobile devices
* Large phones
* Tablets
* Web and desktop windows
* Portrait orientation
* Landscape orientation
* Larger accessibility text sizes

The main content uses responsive constraints to avoid excessive stretching on wide screens.

### Design System

The shared `common` package provides:

* Color tokens
* Spacing tokens
* Typography
* Radius tokens
* Reusable buttons
* Reusable text components
* Light theme
* Dark theme

The application follows the system theme by default.

---

## Weather API

The app uses the WeatherAPI current-weather endpoint:

```text
https://api.weatherapi.com/v1/current.json
```

The entered city is sent using the `q` query parameter.

Example request:

```text
GET /v1/current.json?key=<API_KEY>&q=Cairo
```

WeatherAPI response data is mapped into an API-independent domain entity.

The app uses the following response fields:

* `location.name`
* `location.country`
* `location.localtime`
* `current.temp_c`
* `current.condition.text`
* `current.condition.icon`
* `current.last_updated`

WeatherAPI may return protocol-relative weather icon URLs beginning with `//`. The application normalizes those values into valid HTTPS URLs before displaying them.

---

## Getting Started

### Prerequisites

Install:

* Flutter SDK `>=3.24.0`
* Dart SDK `>=3.5.0 <4.0.0`
* Melos
* A WeatherAPI key

Create a WeatherAPI account and generate an API key from the WeatherAPI website.

---

## Installation

### 1. Clone the repository

```bash
git clone https://github.com/yourusername/weather_app.git
cd weather_app
```

### 2. Install Melos

```bash
dart pub global activate melos
```

### 3. Bootstrap the workspace

```bash
melos bootstrap
```

If the repository defines a custom dependency-installation script, you can use:

```bash
melos get
```

### 4. Generate code

The project uses generated code for Freezed and JSON serialization.

```bash
melos run generate
```

---

## API Key Configuration

The WeatherAPI key is not hardcoded in the source code.

Provide it at runtime using `--dart-define`:

```bash
cd weather_app

flutter run \
  --dart-define=WEATHER_API_KEY=your_weatherapi_key_here
```

On Windows PowerShell, the command can be written on one line:

```powershell
flutter run --dart-define=WEATHER_API_KEY=your_weatherapi_key_here
```

Do not commit real API keys to the repository.

The app reports a clear configuration error during development when `WEATHER_API_KEY` is missing.

---

## Running the App

From the main Flutter application directory:

```bash
cd weather_app
flutter run --dart-define=WEATHER_API_KEY=your_weatherapi_key_here
```

To choose a specific device:

```bash
flutter devices
```

Then run:

```bash
flutter run \
  -d <device-id> \
  --dart-define=WEATHER_API_KEY=your_weatherapi_key_here
```

---

## Code Generation

Run code generation after changing:

* Freezed models
* Freezed states
* JSON-serializable models

From the workspace root:

```bash
melos run generate
```

Alternatively, run Build Runner from the relevant package:

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Testing

The weather feature includes tests for its main data, business-logic, and UI flows.

### Test coverage

#### Remote data source

* Successful WeatherAPI response
* Invalid-city response
* Invalid API key
* Server failure
* Malformed response

#### Repository

* Online weather success
* Successful response caching
* Offline cache fallback
* Network failure without cached data
* Invalid-city failure mapping
* API failure mapping

#### Cubit

* Initial state
* Empty input validation
* Loading followed by success
* Loading followed by invalid city
* Loading followed by network failure
* Cached offline success
* Retry behavior

#### Widget tests

* City input is visible
* Search button is visible
* Empty input displays validation
* Loading indicator appears
* Successful result displays the city
* Successful result displays the temperature
* Successful result displays the condition
* Weather icon is rendered
* Invalid city displays an error
* Retry action is available after failure

Run all tests from the main application package:

```bash
flutter test
```

To test all workspace packages:

```bash
melos exec -- flutter test
```

Tests use mocked responses and do not depend on the live WeatherAPI service.

---

## Quality Checks

Before submitting changes, run:

```bash
dart format .
flutter analyze
flutter test
```

From the workspace root, equivalent Melos commands may also be used:

```bash
melos exec -- dart format .
melos exec -- flutter analyze
melos exec -- flutter test
```

---

## Key Dependencies

Exact dependency versions are available in each package's `pubspec.yaml`.

### State Management

```yaml
flutter_bloc
bloc
freezed
freezed_annotation
```

### Networking

```yaml
http
connectivity_plus
```

### Local Storage

```yaml
sqflite
path
path_provider
```

### Serialization and Code Generation

```yaml
json_annotation
json_serializable
build_runner
```

### Utilities

```yaml
intl
```

### Workspace Management

```yaml
melos
```

---

## Architectural Decisions

### Cubit

Cubit was selected for predictable state transitions and a clear separation between presentation and business logic.

### Repository Pattern

The domain layer depends on repository contracts rather than concrete API or database implementations.

This makes it possible to:

* Replace the weather provider
* Test business logic without live network calls
* Use cached data when remote requests fail
* Keep data-source details outside the presentation layer

### Typed Failures

Network, invalid-city, configuration, API, and cache failures are represented through typed failures.

Widgets do not inspect exception text or HTTP response strings.

### Domain Mapping

WeatherAPI responses are converted into domain entities before being exposed to Cubits or widgets.

This prevents the presentation layer from depending directly on WeatherAPI response structures.

### Offline Fallback

The repository first attempts to retrieve fresh weather data.

When the request fails because of a network issue, it attempts to retrieve the last successfully cached result.

Cached data is returned only when available and is clearly marked in the UI.

---

## Project Behavior

### Fresh installation

When no cached weather exists:

1. The app opens directly on the weather-search screen
2. No automatic weather request is sent
3. The user sees an instructional empty state
4. The user enters a city and starts the search

### Successful search

1. The Cubit emits a loading state
2. Weather data is requested from WeatherAPI
3. The response is mapped into a domain entity
4. The result is cached locally
5. The weather card is displayed

### Invalid city

1. WeatherAPI returns a location-related error
2. The error is mapped into an invalid-city failure
3. The UI displays a user-friendly message
4. The entered city remains available for correction

### Offline with cache

1. The remote request fails
2. The repository reads the last cached weather result
3. The cached result is displayed
4. The UI indicates that saved data is being shown
5. The cached timestamp is displayed

### Offline without cache

1. The remote request fails
2. No cached result is available
3. A network error message is shown
4. The user can retry the latest city search

---

## Troubleshooting

### Missing WeatherAPI key

Run the application with:

```bash
flutter run --dart-define=WEATHER_API_KEY=your_weatherapi_key_here
```

Make sure the define name is exactly:

```text
WEATHER_API_KEY
```

### Code generation issues

```bash
melos clean
melos bootstrap
melos run generate
```

Alternatively:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### Build errors

```bash
cd weather_app
flutter clean
flutter pub get
flutter run --dart-define=WEATHER_API_KEY=your_weatherapi_key_here
```

### Melos command not found

```bash
dart pub global activate melos
```

Ensure the Dart global executable directory is available in your system PATH.

### Cached schema issues during development

The application includes versioned SQLite schema handling.

After changing the database schema, ensure that:

* The database version is incremented
* A migration is added
* Existing installations are tested
* The app does not depend on manually deleting the database

---

## Documentation

Relevant project locations:

* Shared design system: `packages/common/lib/`
* Weather module: `packages/weather_module/lib/`
* Weather data layer: `packages/weather_module/lib/src/data/`
* Weather domain layer: `packages/weather_module/lib/src/domain/`
* Weather presentation layer: `packages/weather_module/lib/src/presentation/`
* Application dependency composition: `weather_app/lib/src/core/di/`

---

## Contributing

Contributions are welcome.

When contributing:

* Follow Dart and Flutter conventions
* Preserve the existing architecture
* Keep business logic outside widgets
* Use meaningful names
* Keep functions focused
* Add tests for new behavior
* Document non-obvious decisions
* Run formatting, analysis, and tests before opening a pull request

### Commit Message Examples

```text
feat: add cached weather timestamp
fix: handle invalid city response
test: add weather repository offline tests
refactor: simplify weather result mapping
docs: update API key setup instructions
```

---

## License

This project is provided for educational, assessment, and demonstration purposes.

Add an appropriate open-source license before distributing or using the project commercially.

---

## Acknowledgments

* Flutter and Dart teams
* WeatherAPI
* Flutter Bloc
* Freezed
* SQLite and community package maintainers

---

## Status

The project is a focused Flutter weather application demonstrating:

* Clean Architecture
* Cubit state management
* WeatherAPI integration
* Responsive design
* Typed error handling
* SQLite offline caching
* Secure runtime API configuration
* Automated testing

It is intended as a technical assessment and portfolio demonstration rather than a claim of complete production readiness.

**Last updated:** July 2026

Replace `yourusername` in the clone URL with your actual GitHub username, and remove any test claims that are not yet implemented in the repository.
