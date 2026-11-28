import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_info.dart';

class WeatherApi {
  WeatherApi({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  Future<WeatherInfo> fetchWeather() async {
    final response = await _client
        .get(
          Uri.https('api.open-meteo.com', '/v1/forecast', {
            'latitude': '52.0336',
            'longitude': '113.5010',
            'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m',
            'timezone': 'Asia/Chita',
          }),
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Сервис погоды временно недоступен');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final current = data['current'] as Map<String, dynamic>;
    return WeatherInfo(
      city: 'Чита',
      temperature: (current['temperature_2m'] as num).toDouble(),
      feelsLike: (current['apparent_temperature'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).round(),
      description: _description((current['weather_code'] as num).toInt()),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      updatedAt: DateTime.parse(current['time'] as String),
    );
  }

  String _description(int code) => switch (code) {
    0 => 'Ясно',
    1 || 2 => 'Преимущественно ясно или переменная облачность',
    3 => 'Пасмурно',
    45 || 48 => 'Туман',
    51 || 53 || 55 || 56 || 57 => 'Морось',
    61 || 63 || 65 || 66 || 67 => 'Дождь',
    71 || 73 || 75 || 77 => 'Снег',
    80 || 81 || 82 => 'Ливень',
    85 || 86 => 'Снегопад',
    95 || 96 || 99 => 'Гроза',
    _ => 'Погодные данные получены',
  };

  void dispose() => _client.close();
}
