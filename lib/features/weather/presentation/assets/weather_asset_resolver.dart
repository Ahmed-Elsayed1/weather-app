import '../mappers/mappers.dart';

abstract final class WeatherAssetResolver {
  static const String unknownAsset = 'assets/weather/meteocons/unknown.svg';

  static String? resolve({
    required WeatherVisualCondition condition,
    required bool isDay,
  }) {
    switch (condition) {
      case WeatherVisualCondition.clear:
        return isDay
            ? 'assets/weather/meteocons/clear_day.svg'
            : 'assets/weather/meteocons/clear_night.svg';
      case WeatherVisualCondition.partlyCloudy:
        return isDay
            ? 'assets/weather/meteocons/partly_cloudy_day.svg'
            : 'assets/weather/meteocons/partly_cloudy_night.svg';
      case WeatherVisualCondition.cloudy:
        return 'assets/weather/meteocons/cloudy.svg';
      case WeatherVisualCondition.overcast:
        return 'assets/weather/meteocons/overcast.svg';
      case WeatherVisualCondition.mist:
        return 'assets/weather/meteocons/mist.svg';
      case WeatherVisualCondition.fog:
        return 'assets/weather/meteocons/fog.svg';
      case WeatherVisualCondition.drizzle:
        return 'assets/weather/meteocons/drizzle.svg';
      case WeatherVisualCondition.rain:
        return 'assets/weather/meteocons/rain.svg';
      case WeatherVisualCondition.heavyRain:
        return 'assets/weather/meteocons/heavy_rain.svg';
      case WeatherVisualCondition.sleet:
        return 'assets/weather/meteocons/sleet.svg';
      case WeatherVisualCondition.snow:
        return 'assets/weather/meteocons/snow.svg';
      case WeatherVisualCondition.heavySnow:
        return 'assets/weather/meteocons/heavy_snow.svg';
      case WeatherVisualCondition.thunderstorm:
        return 'assets/weather/meteocons/thunderstorm.svg';
      case WeatherVisualCondition.unknown:
        return null;
    }
  }
}
