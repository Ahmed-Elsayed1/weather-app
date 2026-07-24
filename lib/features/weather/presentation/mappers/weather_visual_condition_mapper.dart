enum WeatherVisualCondition {
  clear,
  partlyCloudy,
  cloudy,
  overcast,
  mist,
  fog,
  drizzle,
  rain,
  heavyRain,
  sleet,
  snow,
  heavySnow,
  thunderstorm,
  unknown,
}

WeatherVisualCondition mapWeatherVisualCondition(int code) {
  // WeatherAPI codes are explicit identifiers, not numeric severity ranges.
  switch (code) {
    case 1000:
      return WeatherVisualCondition.clear;
    case 1003:
      return WeatherVisualCondition.partlyCloudy;
    case 1006:
      return WeatherVisualCondition.cloudy;
    case 1009:
      return WeatherVisualCondition.overcast;
    case 1012:
    case 1015:
    case 1030:
    case 1033:
    case 1036:
    case 1039:
    case 1042:
      return WeatherVisualCondition.mist;
    case 1018:
    case 1021:
    case 1024:
    case 1027:
    case 1045:
    case 1048:
    case 1135:
    case 1147:
      return WeatherVisualCondition.fog;
    case 1072:
    case 1150:
    case 1153:
    case 1168:
    case 1171:
      return WeatherVisualCondition.drizzle;
    case 1063:
    case 1180:
    case 1183:
    case 1186:
    case 1189:
    case 1198:
    case 1240:
      return WeatherVisualCondition.rain;
    case 1192:
    case 1195:
    case 1201:
    case 1243:
    case 1246:
      return WeatherVisualCondition.heavyRain;
    case 1069:
    case 1204:
    case 1207:
    case 1237:
    case 1249:
    case 1252:
    case 1261:
    case 1264:
      return WeatherVisualCondition.sleet;
    case 1066:
    case 1210:
    case 1213:
    case 1216:
    case 1219:
    case 1255:
      return WeatherVisualCondition.snow;
    case 1114:
    case 1117:
    case 1222:
    case 1225:
    case 1258:
      return WeatherVisualCondition.heavySnow;
    case 1087:
    case 1273:
    case 1276:
    case 1279:
    case 1282:
      return WeatherVisualCondition.thunderstorm;
    default:
      return WeatherVisualCondition.unknown;
  }
}
