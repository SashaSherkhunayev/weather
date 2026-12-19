import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/weather_models.dart';

class WeatherException implements Exception {
  const WeatherException(this.message);

  final String message;
}

class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<City>> searchCities(String query) async {
    final response = await _client
        .get(
          Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
            'name': query,
            'count': '7',
            'language': 'ru',
            'format': 'json',
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw const WeatherException('Сервис поиска города временно недоступен.');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final results = json['results'] as List<dynamic>? ?? const [];
    return results
        .map((result) => City.fromJson(result as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<WeatherData> getWeather(City city) async {
    final response = await _client
        .get(
          Uri.https('api.open-meteo.com', '/v1/forecast', {
            'latitude': '${city.latitude}',
            'longitude': '${city.longitude}',
            'current':
                'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m',
            'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
            'forecast_days': '5',
            'timezone': 'auto',
            'wind_speed_unit': 'kmh',
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw const WeatherException('Не удалось получить прогноз погоды.');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return WeatherData.fromJson(json, city.displayName);
  }
}
