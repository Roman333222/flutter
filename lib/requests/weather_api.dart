import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_info.dart';

class WeatherApi {
  WeatherApi({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  Future<WeatherInfo> fetchWeather() async {
    final pointResponse = await _client.get(
      Uri.https('api.weather.gov', '/points/38.8894,-77.0352'),
      headers: {'User-Agent': 'FlutterWeatherStudentApp/1.0'},
    ).timeout(const Duration(seconds: 15));
    if (pointResponse.statusCode != 200) {
      throw Exception('Не удалось получить прогноз для Вашингтона');
    }
    final point = jsonDecode(pointResponse.body) as Map<String, dynamic>;
    final properties = point['properties'] as Map<String, dynamic>;
    final forecastResponse = await _client.get(
      Uri.parse(properties['forecastHourly'] as String),
      headers: {'User-Agent': 'FlutterWeatherStudentApp/1.0'},
    ).timeout(const Duration(seconds: 15));
    if (forecastResponse.statusCode != 200) {
      throw Exception('Сервис погоды временно недоступен');
    }
    final forecast = jsonDecode(forecastResponse.body) as Map<String, dynamic>;
    final periods = forecast['properties']['periods'] as List<dynamic>;
    if (periods.isEmpty) throw Exception('Прогноз не найден');
    final current = periods.first as Map<String, dynamic>;
    final value = (current['temperature'] as num).toDouble();
    final celsius = current['temperatureUnit'] == 'F'
        ? (value - 32) * 5 / 9
        : value;
    final humidity =
        (current['relativeHumidity']?['value'] as num?)?.round() ?? 50;
    final windMph =
        double.tryParse((current['windSpeed'] as String).split(' ').first) ?? 0;
    return WeatherInfo(
      city:
          properties['relativeLocation']['properties']['city'] as String? ??
          'Вашингтон',
      temperature: celsius,
      humidity: humidity,
      description: current['shortForecast'] as String,
      windSpeed: windMph * 1.60934,
      updatedAt: DateTime.now(),
    );
  }

  void dispose() => _client.close();
}
