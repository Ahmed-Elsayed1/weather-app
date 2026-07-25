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
  String get cityNameLabel => 'City name';

  @override
  String get cityNameHint => 'Enter city name';

  @override
  String get searchButton => 'Search';

  @override
  String get emptyCityError => 'Please enter a city name.';

  @override
  String get emptyStateTitle => 'Search for a city';

  @override
  String get emptyInstruction =>
      'Enter a city name to see the current weather.';

  @override
  String get searchIllustrationLabel => 'Weather search illustration';

  @override
  String get loadingWeather => 'Fetching weather data...';

  @override
  String get loadingSubtitle => 'Please wait';

  @override
  String get tipTitle => 'Tip';

  @override
  String get loadingTipMessage =>
      'Make sure the city name is spelled correctly.';

  @override
  String get invalidCityTitle => 'City not found';

  @override
  String invalidCityError(String city) {
    return 'We couldn\'t find weather data for \"$city\".';
  }

  @override
  String get invalidCityGuidance => 'Please check the spelling and try again.';

  @override
  String get invalidCityTipMessage =>
      'Try a valid city name like Cairo, London, New York.';

  @override
  String get networkErrorTitle => 'Request failed';

  @override
  String get networkError =>
      'Unable to load weather. Check your internet connection and try again.';

  @override
  String get serviceErrorTitle => 'Weather unavailable';

  @override
  String get serviceError =>
      'The weather service is unavailable. Please try again.';

  @override
  String get retryButton => 'Retry';

  @override
  String get savedDataTitle => 'Saved Weather';

  @override
  String get offlineModeTitle => 'Offline Mode';

  @override
  String get offlineModeMessage => 'Showing last saved data';

  @override
  String get offlineDataTitle => 'Offline Data';

  @override
  String get offlineDataMessage => 'You\'re seeing last saved data';

  @override
  String get cachedStartupMessage => 'Showing last saved data';

  @override
  String get cachedOfflineMessage => 'Showing last saved data';

  @override
  String get cachedServiceMessage =>
      'Showing last saved data while the service is unavailable';

  @override
  String get dataUpdatedTitle => 'Data updated';

  @override
  String get dataUpdatedMessage => 'Latest weather information';

  @override
  String lastUpdated(String timestamp) {
    return 'Last updated: $timestamp';
  }

  @override
  String temperatureCelsius(String temperature) {
    return '$temperature°C';
  }

  @override
  String feelsLikeTemperature(String temperature) {
    return 'Feels like $temperature°C';
  }

  @override
  String get humidityLabel => 'Humidity';

  @override
  String humidityValue(String humidity) {
    return '$humidity%';
  }

  @override
  String get windLabel => 'Wind';

  @override
  String windValue(String wind) {
    return '$wind km/h';
  }

  @override
  String get pressureLabel => 'Pressure';

  @override
  String pressureValue(String pressure) {
    return '$pressure mb';
  }

  @override
  String get lastUpdatedMetricLabel => 'Last updated';

  @override
  String weatherIconLabel(String description) {
    return 'Weather condition: $description';
  }
}
