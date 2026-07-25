import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/network/network.dart';

void main() {
  group('normalizeWeatherApiIconUrl', () {
    test('adds HTTPS to a protocol-relative URL', () {
      expect(
        normalizeWeatherApiIconUrl('//cdn.weatherapi.com/icon.png'),
        'https://cdn.weatherapi.com/icon.png',
      );
    });

    test('keeps an HTTPS URL unchanged', () {
      expect(
        normalizeWeatherApiIconUrl('https://cdn.weatherapi.com/icon.png'),
        'https://cdn.weatherapi.com/icon.png',
      );
    });

    test('returns an empty string for empty or whitespace input', () {
      expect(normalizeWeatherApiIconUrl(''), isEmpty);
      expect(normalizeWeatherApiIconUrl('   '), isEmpty);
    });

    test('trims input and does not prepend HTTPS twice', () {
      expect(
        normalizeWeatherApiIconUrl(
          '  https://cdn.weatherapi.com/icon.png  ',
        ),
        'https://cdn.weatherapi.com/icon.png',
      );
    });
  });
}
