import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/data/iran_cities.dart';
import 'package:flutter_application_1/services/weather_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final sample = {
    'current': {
      'time': '2026-11-28T10:45',
      'temperature_2m': 14.9,
      'relative_humidity_2m': 30,
      'apparent_temperature': 12.1,
      'weather_code': 1,
      'wind_speed_10m': 2.7,
      'is_day': 1,
    },
    'daily': {
      'time': ['2026-11-28', '2026-11-29', '2026-11-30'],
      'weather_code': [3, 3, 61],
      'temperature_2m_max': [17.6, 17.4, 14.4],
      'temperature_2m_min': [5.5, 4.5, 6.6],
      'precipitation_probability_max': [0, 0, 41],
    },
  };

  test(
    'requests three forecast days for the selected coordinates without a key',
    () async {
      final city = iranCities.first;
      final client = MockClient((request) async {
        expect(request.url.host, 'api.open-meteo.com');
        expect(request.url.queryParameters['latitude'], '${city.latitude}');
        expect(request.url.queryParameters['longitude'], '${city.longitude}');
        expect(request.url.queryParameters['forecast_days'], '3');
        expect(request.url.queryParameters.containsKey('key'), isFalse);
        return http.Response(jsonEncode(sample), 200);
      });
      final service = WeatherService(client: client);
      final forecast = await service.getForecast(city);
      expect(forecast.current.temperature, 14.9);
      expect(forecast.current.humidity, 30);
      expect(forecast.days.length, 3);
      expect(forecast.days.last.rainChance, 41);
      expect(weatherDescription(forecast.days.last.code), 'بارانی');
      client.close();
    },
  );

  test('reports HTTP failures', () async {
    final client = MockClient((_) async => http.Response('unavailable', 503));
    final service = WeatherService(client: client);
    await expectLater(service.getForecast(iranCities.first), throwsStateError);
    client.close();
  });

  test('rejects incomplete daily forecasts', () {
    final invalid = Map<String, dynamic>.from(sample);
    invalid['daily'] = {
      ...sample['daily']! as Map<String, dynamic>,
      'time': ['2026-11-28'],
    };
    expect(() => WeatherForecast.fromJson(invalid), throwsFormatException);
  });
}
