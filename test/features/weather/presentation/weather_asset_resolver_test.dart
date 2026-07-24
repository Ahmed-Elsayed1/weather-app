import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/presentation/assets/assets.dart';
import 'package:weather_app/features/weather/presentation/mappers/mappers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WeatherAssetResolver', () {
    test('selects clear and partly-cloudy day/night variants', () {
      expect(
        _resolve(WeatherVisualCondition.clear, true),
        'assets/weather/meteocons/clear_day.svg',
      );
      expect(
        _resolve(WeatherVisualCondition.clear, false),
        'assets/weather/meteocons/clear_night.svg',
      );
      expect(
        _resolve(WeatherVisualCondition.partlyCloudy, true),
        'assets/weather/meteocons/partly_cloudy_day.svg',
      );
      expect(
        _resolve(WeatherVisualCondition.partlyCloudy, false),
        'assets/weather/meteocons/partly_cloudy_night.svg',
      );
    });

    test('selects shared assets independent of day or night', () {
      for (final condition in <WeatherVisualCondition>[
        WeatherVisualCondition.cloudy,
        WeatherVisualCondition.overcast,
        WeatherVisualCondition.mist,
        WeatherVisualCondition.fog,
        WeatherVisualCondition.drizzle,
        WeatherVisualCondition.rain,
        WeatherVisualCondition.heavyRain,
        WeatherVisualCondition.sleet,
        WeatherVisualCondition.snow,
        WeatherVisualCondition.heavySnow,
        WeatherVisualCondition.thunderstorm,
      ]) {
        expect(_resolve(condition, true), _resolve(condition, false));
      }
    });

    test('returns null for an unknown condition', () {
      expect(_resolve(WeatherVisualCondition.unknown, true), isNull);
    });

    test('every resolved asset and the generic fallback are bundled', () async {
      final paths = <String>{WeatherAssetResolver.unknownAsset};
      for (final condition in WeatherVisualCondition.values) {
        final dayAsset = _resolve(condition, true);
        final nightAsset = _resolve(condition, false);
        if (dayAsset != null) {
          paths.add(dayAsset);
        }
        if (nightAsset != null) {
          paths.add(nightAsset);
        }
      }

      for (final path in paths) {
        final data = await rootBundle.load(path);
        expect(data.lengthInBytes, greaterThan(0), reason: path);
      }
    });
  });
}

String? _resolve(WeatherVisualCondition condition, bool isDay) {
  return WeatherAssetResolver.resolve(condition: condition, isDay: isDay);
}
