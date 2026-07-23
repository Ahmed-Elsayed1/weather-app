import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/config/app_config.dart';

void main() {
  test('rejects an empty WeatherAPI key with a clear run instruction', () {
    expect(
      () => AppConfig(weatherApiKey: '   '),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('--dart-define=WEATHER_API_KEY=<your_key>'),
        ),
      ),
    );
  });

  test('trims a configured WeatherAPI key', () {
    final config = AppConfig(weatherApiKey: '  test-key  ');

    expect(config.weatherApiKey, 'test-key');
  });
}
