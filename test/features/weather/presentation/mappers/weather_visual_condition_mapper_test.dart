import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/presentation/mappers/mappers.dart';

void main() {
  group('mapWeatherVisualCondition', () {
    final representativeCodes = <int, WeatherVisualCondition>{
      1000: WeatherVisualCondition.clear,
      1003: WeatherVisualCondition.partlyCloudy,
      1006: WeatherVisualCondition.cloudy,
      1009: WeatherVisualCondition.overcast,
      1030: WeatherVisualCondition.mist,
      1135: WeatherVisualCondition.fog,
      1153: WeatherVisualCondition.drizzle,
      1183: WeatherVisualCondition.rain,
      1195: WeatherVisualCondition.heavyRain,
      1204: WeatherVisualCondition.sleet,
      1213: WeatherVisualCondition.snow,
      1225: WeatherVisualCondition.heavySnow,
      1276: WeatherVisualCondition.thunderstorm,
    };

    for (final entry in representativeCodes.entries) {
      test('${entry.key} maps to ${entry.value.name}', () {
        expect(mapWeatherVisualCondition(entry.key), entry.value);
      });
    }

    test('recognizes every currently published WeatherAPI condition code', () {
      // Offline snapshot of the official WeatherAPI condition list, verified
      // on 25 July 2026. Tests must never fetch this list at runtime.
      // Source: https://www.weatherapi.com/docs/weather_conditions.json
      const publishedCodes = <int>[
        1000,
        1003,
        1006,
        1009,
        1012,
        1015,
        1018,
        1021,
        1024,
        1027,
        1030,
        1033,
        1036,
        1039,
        1042,
        1045,
        1048,
        1063,
        1066,
        1069,
        1072,
        1087,
        1114,
        1117,
        1135,
        1147,
        1150,
        1153,
        1168,
        1171,
        1180,
        1183,
        1186,
        1189,
        1192,
        1195,
        1198,
        1201,
        1204,
        1207,
        1210,
        1213,
        1216,
        1219,
        1222,
        1225,
        1237,
        1240,
        1243,
        1246,
        1249,
        1252,
        1255,
        1258,
        1261,
        1264,
        1273,
        1276,
        1279,
        1282,
      ];

      for (final code in publishedCodes) {
        expect(
          mapWeatherVisualCondition(code),
          isNot(WeatherVisualCondition.unknown),
          reason: 'WeatherAPI condition code $code must be mapped.',
        );
      }
    });

    test('returns unknown for an unrecognized code', () {
      expect(
        mapWeatherVisualCondition(-1),
        WeatherVisualCondition.unknown,
      );
    });
  });
}
