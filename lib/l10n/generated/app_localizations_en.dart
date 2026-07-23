// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Weather App';

  @override
  String get appSubtitle => 'Check current weather for any city';

  @override
  String get cityNameLabel => 'Enter city name';

  @override
  String get cityNameHint => 'Cairo, London, New York';

  @override
  String get searchButton => 'Search';

  @override
  String get emptyCityError => 'Please enter a city name.';

  @override
  String get emptyStateTitle => 'Search for a city';

  @override
  String get emptyInstruction => 'Enter a city name above to see the current weather.';

  @override
  String get invalidCityTitle => 'City not found';

  @override
  String get invalidCityError => 'We couldn\'t find that city. Check the spelling and try again.';

  @override
  String get networkErrorTitle => 'Request failed';

  @override
  String get networkError => 'Unable to load weather. Check your internet connection and try again.';

  @override
  String get serviceErrorTitle => 'Weather unavailable';

  @override
  String get serviceError => 'The weather service is unavailable. Please try again.';

  @override
  String get retryButton => 'Retry';

  @override
  String get loadingWeather => 'Fetching weather data...';

  @override
  String get loadingSubtitle => 'Please wait';

  @override
  String get savedDataTitle => 'Saved Weather';

  @override
  String get offlineModeTitle => 'Offline Mode';

  @override
  String get cachedStartupMessage => 'Showing last saved data';

  @override
  String get cachedOfflineMessage => 'Showing last saved data';

  @override
  String get cachedServiceMessage => 'Showing last saved data while the service is unavailable';

  @override
  String lastUpdated(String timestamp) {
    return 'Last updated: $timestamp';
  }

  @override
  String temperatureCelsius(String temperature) {
    return '$temperature°C';
  }

  @override
  String weatherIconLabel(String description) {
    return 'Weather condition: $description';
  }
}
