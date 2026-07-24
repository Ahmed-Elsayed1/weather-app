String normalizeWeatherApiIconUrl(String value) {
  final trimmedValue = value.trim();
  if (trimmedValue.isEmpty) {
    return '';
  }

  // WeatherAPI returns protocol-relative icon URLs.
  if (trimmedValue.startsWith('//')) {
    return 'https:$trimmedValue';
  }

  final uri = Uri.tryParse(trimmedValue);
  if (uri == null || uri.host.isEmpty) {
    return '';
  }
  if (uri.scheme == 'http') {
    return uri.replace(scheme: 'https').toString();
  }
  if (uri.scheme != 'https') {
    return '';
  }
  return uri.toString();
}
