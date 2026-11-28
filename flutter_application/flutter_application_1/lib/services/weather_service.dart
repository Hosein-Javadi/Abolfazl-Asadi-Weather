import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/iran_cities.dart';

/// Uses Open-Meteo's keyless forecast endpoint for non-commercial projects.
class WeatherService {
  WeatherService({http.Client? client})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  final http.Client _client;
  final bool _ownsClient;

  static Uri forecastUrl(IranCity city) =>
      Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': city.latitude.toString(),
        'longitude': city.longitude.toString(),
        'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,is_day',
        'daily': 'weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max',
        'timezone': 'auto',
        'forecast_days': '3',
      });

  Future<WeatherForecast> getForecast(IranCity city) async {
    final response = await _client
        .get(forecastUrl(city))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw StateError('Open-Meteo returned ${response.statusCode}');
    }
    final data =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return WeatherForecast.fromJson(data);
  }

  void dispose() {
    if (_ownsClient) _client.close();
  }
}

class WeatherForecast {
  const WeatherForecast({required this.current, required this.days});

  final CurrentWeather current;
  final List<ForecastDay> days;

  factory WeatherForecast.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;
    final times = daily['time'] as List;
    final codes = daily['weather_code'] as List;
    final highs = daily['temperature_2m_max'] as List;
    final lows = daily['temperature_2m_min'] as List;
    final rain = daily['precipitation_probability_max'] as List;
    if (times.length != 3 ||
        [codes, highs, lows, rain].any((list) => list.length != times.length)) {
      throw const FormatException('Invalid three-day forecast');
    }

    return WeatherForecast(
      current: CurrentWeather(
        updated: DateTime.parse(current['time'] as String),
        temperature: (current['temperature_2m'] as num).toDouble(),
        feelsLike: (current['apparent_temperature'] as num).toDouble(),
        humidity: (current['relative_humidity_2m'] as num).round(),
        windKph: (current['wind_speed_10m'] as num).toDouble(),
        code: (current['weather_code'] as num).toInt(),
        isDay: current['is_day'] == 1,
      ),
      days: List.generate(
        times.length,
        (index) => ForecastDay(
          date: DateTime.parse(times[index] as String),
          code: (codes[index] as num).toInt(),
          high: (highs[index] as num).toDouble(),
          low: (lows[index] as num).toDouble(),
          rainChance: (rain[index] as num?)?.round(),
        ),
      ),
    );
  }
}

class CurrentWeather {
  const CurrentWeather({
    required this.updated,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windKph,
    required this.code,
    required this.isDay,
  });
  final DateTime updated;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windKph;
  final int code;
  final bool isDay;
}

class ForecastDay {
  const ForecastDay({
    required this.date,
    required this.code,
    required this.high,
    required this.low,
    required this.rainChance,
  });
  final DateTime date;
  final int code;
  final double high;
  final double low;
  final int? rainChance;
}

/// World Meteorological Organization (WMO) interpretation codes.
String weatherDescription(int code) {
  if (code == 0) return 'صاف';
  if (code == 1) return 'عمدتاً صاف';
  if (code == 2) return 'کمی ابری';
  if (code == 3) return 'ابری';
  if (code == 45 || code == 48) return 'مه‌آلود';
  if ([51, 53, 55, 56, 57].contains(code)) return 'نم‌نم باران';
  if ([61, 63, 65, 66, 67].contains(code)) return 'بارانی';
  if ([71, 73, 75, 77, 85, 86].contains(code)) return 'برفی';
  if ([80, 81, 82].contains(code)) return 'رگبار باران';
  if ([95, 96, 99].contains(code)) return 'رعدوبرق';
  return 'وضعیت نامشخص';
}
