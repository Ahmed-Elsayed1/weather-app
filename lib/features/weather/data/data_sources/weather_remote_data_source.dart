import 'dart:convert';
import 'dart:developer' as developer;

import '../../../../core/network/network.dart';
import '../models/models.dart';

enum WeatherRemoteFailure { invalidCity, service }

final class WeatherRemoteException implements Exception {
  const WeatherRemoteException(this.failure);

  final WeatherRemoteFailure failure;
}

abstract interface class WeatherRemoteDataSource {
  Future<WeatherApiResponse> getCurrentWeather(String city);
}

final class WeatherApiRemoteDataSource implements WeatherRemoteDataSource {
  WeatherApiRemoteDataSource({
    required NetworkClient client,
    required String apiKey,
    required String baseUrl,
  })  : _client = client,
        _apiKey = apiKey,
        _baseUrl = baseUrl;

  final NetworkClient _client;
  final String _apiKey;
  final String _baseUrl;

  @override
  Future<WeatherApiResponse> getCurrentWeather(String city) async {
    final query = city.trim();
    // Uri.replace percent-encodes spaces and non-ASCII city names while
    // keeping query construction in the data layer.
    final uri = Uri.parse(
      '$_baseUrl/current.json',
    ).replace(queryParameters: {'key': _apiKey, 'q': query});
    final response = await _client.get(uri);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw WeatherRemoteException(_mapFailure(response.body));
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected a JSON object.');
      }
      return WeatherApiResponse.fromJson(decoded);
    } on FormatException catch (error, stackTrace) {
      developer.log(
        'WeatherAPI returned an invalid success payload.',
        name: 'weather.remote',
        error: error,
        stackTrace: stackTrace,
      );
      throw const WeatherRemoteException(WeatherRemoteFailure.service);
    } catch (error, stackTrace) {
      developer.log(
        'WeatherAPI response parsing failed unexpectedly.',
        name: 'weather.remote',
        error: error,
        stackTrace: stackTrace,
      );
      throw const WeatherRemoteException(WeatherRemoteFailure.service);
    }
  }

  WeatherRemoteFailure _mapFailure(String body) {
    final errorCode = _readErrorCode(body);
    // WeatherAPI code 1006 specifically means no matching location; all other
    // provider failures share the service-error experience in this app.
    return errorCode == 1006
        ? WeatherRemoteFailure.invalidCity
        : WeatherRemoteFailure.service;
  }

  int? _readErrorCode(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      final error = decoded['error'];
      if (error is! Map<String, dynamic>) {
        return null;
      }
      final code = error['code'];
      return code is num ? code.toInt() : null;
    } catch (_) {
      return null;
    }
  }
}
