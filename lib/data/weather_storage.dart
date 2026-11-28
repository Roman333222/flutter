import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/weather_info.dart';

class WeatherStorage {
  static const _weatherKey = 'weather_history_lab7';
  static const _calcKey = 'heat_index_history_lab7';
  Future<List<WeatherInfo>> loadWeatherHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_weatherKey) ?? [])
        .map((s) => WeatherInfo.fromJson(jsonDecode(s) as Map<String, dynamic>))
        // Ignore the old Washington test entry from the previous version.
        .where((weather) => weather.city == 'Чита')
        .toList();
  }

  Future<void> saveWeather(WeatherInfo weather) async {
    final prefs = await SharedPreferences.getInstance();
    final items = prefs.getStringList(_weatherKey) ?? [];
    items.insert(0, jsonEncode(weather.toJson()));
    await prefs.setStringList(_weatherKey, items.take(20).toList());
  }

  Future<List<String>> loadCalculations() async =>
      (await SharedPreferences.getInstance()).getStringList(_calcKey) ?? [];
  Future<void> saveCalculation(String entry) async {
    final prefs = await SharedPreferences.getInstance();
    final items = prefs.getStringList(_calcKey) ?? [];
    items.insert(0, entry);
    await prefs.setStringList(_calcKey, items.take(20).toList());
  }
}
