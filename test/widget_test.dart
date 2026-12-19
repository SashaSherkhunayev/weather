import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weather/features/weather/data/weather_service.dart';
import 'package:weather/features/weather/presentation/weather_page.dart';

void main() {
  testWidgets('shows city suggestions and loads the selected city', (
    tester,
  ) async {
    final client = MockClient((request) async {
      if (request.url.path == '/v1/search') {
        final query = request.url.queryParameters['name'];
        final cityResults = query == 'Paris'
            ? [
                _city('Paris', 'Île-de-France', 'France', 48.85, 2.35),
                _city('Paris', 'Texas', 'United States', 33.66, -95.55),
              ]
            : [_city('Москва', 'Москва', 'Россия', 55.75, 37.62)];
        return http.Response(jsonEncode({'results': cityResults}), 200);
      }

      if (request.url.path == '/v1/forecast') {
        return http.Response(jsonEncode(_forecastResponse), 200);
      }

      return http.Response('', 404);
    });

    await tester.pumpWidget(
      MaterialApp(
        home: WeatherPage(service: WeatherService(client: client)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Paris');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Texas, United States'), findsOneWidget);
    expect(find.text('Île-de-France, France'), findsOneWidget);

    await tester.tap(find.text('Île-de-France, France'));
    await tester.pumpAndSettle();

    expect(find.text('Paris, Île-de-France, France'), findsOneWidget);
    expect(find.text('12°'), findsWidgets);
  });
}

Map<String, Object> _city(
  String name,
  String region,
  String country,
  double latitude,
  double longitude,
) {
  return {
    'name': name,
    'admin1': region,
    'country': country,
    'latitude': latitude,
    'longitude': longitude,
  };
}

const _forecastResponse = {
  'current': {
    'time': '2026-11-26T12:00',
    'temperature_2m': 12,
    'apparent_temperature': 10,
    'relative_humidity_2m': 65,
    'wind_speed_10m': 8,
    'weather_code': 1,
  },
  'daily': {
    'time': [
      '2026-11-26',
      '2026-11-27',
      '2026-11-28',
      '2026-11-29',
      '2026-11-30',
    ],
    'weather_code': [1, 2, 3, 0, 61],
    'temperature_2m_max': [14, 13, 12, 15, 11],
    'temperature_2m_min': [7, 6, 5, 8, 4],
  },
};
