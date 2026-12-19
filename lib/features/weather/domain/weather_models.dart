import 'package:flutter/material.dart';

class City {
  const City({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.region,
    this.country,
  });

  final String name;
  final double latitude;
  final double longitude;
  final String? region;
  final String? country;

  String get displayName => [
        name,
        if (region != null && region != name) region,
        country,
      ].where((part) => part != null && part.isNotEmpty).join(', ');

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      name: json['name'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      region: json['admin1'] as String?,
      country: json['country'] as String?,
    );
  }
}

class WeatherData {
  const WeatherData({
    required this.location,
    required this.currentTime,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.condition,
    required this.forecast,
  });

  final String location;
  final DateTime currentTime;
  final double temperature;
  final double feelsLike;
  final double humidity;
  final double windSpeed;
  final WeatherCondition condition;
  final List<ForecastDay> forecast;

  factory WeatherData.fromJson(Map<String, dynamic> json, String location) {
    final current = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;
    final dates = daily['time'] as List<dynamic>;
    final codes = daily['weather_code'] as List<dynamic>;
    final maximums = daily['temperature_2m_max'] as List<dynamic>;
    final minimums = daily['temperature_2m_min'] as List<dynamic>;

    return WeatherData(
      location: location,
      currentTime: DateTime.parse(current['time'] as String),
      temperature: (current['temperature_2m'] as num).toDouble(),
      feelsLike: (current['apparent_temperature'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).toDouble(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      condition: WeatherCondition.fromCode(current['weather_code'] as int),
      forecast: [
        for (var index = 0; index < dates.length; index++)
          ForecastDay(
            date: DateTime.parse(dates[index] as String),
            condition: WeatherCondition.fromCode(codes[index] as int),
            maxTemperature: (maximums[index] as num).toDouble(),
            minTemperature: (minimums[index] as num).toDouble(),
          ),
      ],
    );
  }
}

class ForecastDay {
  const ForecastDay({
    required this.date,
    required this.condition,
    required this.maxTemperature,
    required this.minTemperature,
  });

  final DateTime date;
  final WeatherCondition condition;
  final double maxTemperature;
  final double minTemperature;
}

class WeatherCondition {
  const WeatherCondition(this.description, this.icon);

  final String description;
  final IconData icon;

  factory WeatherCondition.fromCode(int code) {
    if (code == 0) return const WeatherCondition('Ясно', Icons.wb_sunny_rounded);
    if (code == 1 || code == 2) {
      return const WeatherCondition(
        'Переменная облачность',
        Icons.wb_cloudy_rounded,
      );
    }
    if (code == 3) return const WeatherCondition('Облачно', Icons.cloud_rounded);
    if (code == 45 || code == 48) {
      return const WeatherCondition('Туман', Icons.foggy);
    }
    if (code >= 51 && code <= 57) {
      return const WeatherCondition('Морось', Icons.grain_rounded);
    }
    if ((code >= 61 && code <= 67) || (code >= 80 && code <= 82)) {
      return const WeatherCondition('Дождь', Icons.umbrella_rounded);
    }
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return const WeatherCondition('Снег', Icons.ac_unit_rounded);
    }
    if (code >= 95) {
      return const WeatherCondition('Гроза', Icons.thunderstorm_rounded);
    }
    return const WeatherCondition('Облачно', Icons.cloud_rounded);
  }
}
