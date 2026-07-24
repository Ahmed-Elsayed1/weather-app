class AppConfig {
  AppConfig({
    required String weatherApiKey,
    this.weatherApiBaseUrl = 'https://api.weatherapi.com/v1',
    this.requestTimeout = const Duration(seconds: 10),
  }) : weatherApiKey = _requireApiKey(weatherApiKey);

  factory AppConfig.fromEnvironment() {
    // String.fromEnvironment is populated by --dart-define, keeping real
    // credentials out of source code and committed configuration files.
    const weatherApiKey = String.fromEnvironment('WEATHER_API_KEY');
    return AppConfig(weatherApiKey: weatherApiKey);
  }

  final String weatherApiKey;
  final String weatherApiBaseUrl;
  final Duration requestTimeout;

  static String _requireApiKey(String value) {
    if (value.trim().isEmpty) {
      throw StateError(
        'WEATHER_API_KEY is missing. Run the app with '
        '--dart-define=WEATHER_API_KEY=<your_key>.',
      );
    }
    return value.trim();
  }
}
