import 'package:flutter/material.dart';

import '../../domain/weather_models.dart';

class ForecastList extends StatelessWidget {
  const ForecastList({required this.forecast, super.key});

  final List<ForecastDay> forecast;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Прогноз на 5 дней',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A2131),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF29334A)),
          ),
          child: Column(
            children: [
              for (var index = 0; index < forecast.length; index++) ...[
                _ForecastRow(day: forecast[index]),
                if (index != forecast.length - 1)
                  const Divider(height: 1, color: Color(0xFF2A3347)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'Данные: Open-Meteo',
            style: TextStyle(fontSize: 11, color: Color(0xFF707C94)),
          ),
        ),
      ],
    );
  }
}

class _ForecastRow extends StatelessWidget {
  const _ForecastRow({required this.day});

  final ForecastDay day;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 62,
      child: Row(
        children: [
          SizedBox(
            width: 78,
            child: Text(
              _weekday(day.date),
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFFD9DFED),
              ),
            ),
          ),
          Icon(day.condition.icon, size: 21, color: const Color(0xFFFFD98A)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              day.condition.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF9BA5BB),
              ),
            ),
          ),
          Text(
            '${day.maxTemperature.round()}°',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 30,
            child: Text(
              '${day.minTemperature.round()}°',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF929DB3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _weekday(DateTime date) {
  const names = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
  return names[date.weekday - 1];
}
