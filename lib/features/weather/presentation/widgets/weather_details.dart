import 'package:flutter/material.dart';

import '../../domain/weather_models.dart';

class WeatherDetails extends StatelessWidget {
  const WeatherDetails({required this.weather, super.key});

  final WeatherData weather;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _DetailCard(
            icon: Icons.water_drop_outlined,
            title: 'Влажность',
            value: '${weather.humidity.round()}%',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _DetailCard(
            icon: Icons.air_rounded,
            title: 'Ветер',
            value: '${weather.windSpeed.round()} км/ч',
          ),
        ),
      ],
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2131),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF29334A)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 21, color: const Color(0xFFA8BDFF)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF9BA5BB),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
