import '../models/weather_info.dart';

enum WeatherStatus { initial, loading, loaded, error }

class WeatherState {
  const WeatherState({
    this.status = WeatherStatus.initial,
    this.weather,
    this.weatherHistory = const [],
    this.calculationHistory = const [],
    this.error,
  });
  final WeatherStatus status;
  final WeatherInfo? weather;
  final List<WeatherInfo> weatherHistory;
  final List<String> calculationHistory;
  final String? error;
  WeatherState copyWith({
    WeatherStatus? status,
    WeatherInfo? weather,
    List<WeatherInfo>? weatherHistory,
    List<String>? calculationHistory,
    String? error,
  }) => WeatherState(
    status: status ?? this.status,
    weather: weather ?? this.weather,
    weatherHistory: weatherHistory ?? this.weatherHistory,
    calculationHistory: calculationHistory ?? this.calculationHistory,
    error: error,
  );
}
