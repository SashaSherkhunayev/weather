import 'package:flutter/material.dart';

import '../../domain/weather_models.dart';

class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({required this.weather, super.key});

  final WeatherData weather;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF344A78), Color(0xFF202A45), Color(0xFF1B2336)],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFF53658B).withValues(alpha: .4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 18,
                color: Color(0xFFB9C9F5),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  weather.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFF0F3FF),
                  ),
                ),
              ),
              Text(
                _formatDate(weather.currentTime),
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFFB5C0D9),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${weather.temperature.round()}°',
                      style: const TextStyle(
                        fontSize: 76,
                        height: 1,
                        letterSpacing: -4,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      weather.condition.description,
                      style: const TextStyle(
                        fontSize: 17,
                        color: Color(0xFFD6DDF0),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'Ощущается как ${weather.feelsLike.round()}°',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFFAEBAD4),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                weather.condition.icon,
                size: 92,
                color: const Color(0xFFFFD98A),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime date) {
  const months = [
    'янв',
    'фев',
    'мар',
    'апр',
    'мая',
    'июн',
    'июл',
    'авг',
    'сен',
    'окт',
    'ноя',
    'дек',
  ];
  return '${date.day} ${months[date.month - 1]}';
}
