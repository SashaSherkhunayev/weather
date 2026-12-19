import 'package:flutter/material.dart';

import '../../domain/weather_models.dart';

class CitySuggestions extends StatelessWidget {
  const CitySuggestions({
    required this.cities,
    required this.isLoading,
    required this.error,
    required this.onSelected,
    super.key,
  });

  final List<City> cities;
  final bool isLoading;
  final String? error;
  final ValueChanged<City> onSelected;

  @override
  Widget build(BuildContext context) {
    if (cities.isEmpty && !isLoading && error == null) {
      return const SizedBox.shrink();
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A2131),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF29334A)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading && cities.isEmpty)
            const Padding(
              padding: EdgeInsets.all(18),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else if (error != null && cities.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  error!,
                  style: const TextStyle(color: Color(0xFF9BA5BB)),
                ),
              ),
            )
          else
            for (var index = 0; index < cities.length; index++) ...[
              Material(
                color: Colors.transparent,
                child: ListTile(
                  leading: const Icon(
                    Icons.location_on_outlined,
                    color: Color(0xFFA8BDFF),
                  ),
                  title: Text(cities[index].name),
                  subtitle: Text(
                    [
                      cities[index].region,
                      cities[index].country,
                    ].where((part) => part != null && part.isNotEmpty).join(', '),
                  ),
                  trailing: const Icon(Icons.north_west_rounded, size: 18),
                  dense: true,
                  onTap: () => onSelected(cities[index]),
                ),
              ),
              if (index < cities.length - 1)
                const Divider(height: 1, color: Color(0xFF2A3347)),
            ],
        ],
      ),
    );
  }
}
