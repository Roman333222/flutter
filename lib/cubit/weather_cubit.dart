import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/weather_storage.dart';
import '../models/weather_info.dart';
import '../requests/weather_api.dart';
import 'weather_state.dart';

class WeatherCubit extends Cubit<WeatherState> {
  WeatherCubit(this.api, this.storage) : super(const WeatherState());
  final WeatherApi api;
  final WeatherStorage storage;
  Future<void> load() async {
    emit(state.copyWith(status: WeatherStatus.loading));
    try {
      final weather = await api.fetchWeather();
      await storage.saveWeather(weather);
      final weatherHistory = await storage.loadWeatherHistory();
      final calculations = await storage.loadCalculations();
      if (!isClosed) {
        emit(
          state.copyWith(
            status: WeatherStatus.loaded,
            weather: weather,
            weatherHistory: weatherHistory,
            calculationHistory: calculations,
          ),
        );
      }
    } catch (e) {
      final history = await storage.loadWeatherHistory();
      if (!isClosed) {
        emit(
          state.copyWith(
            status: WeatherStatus.error,
            weatherHistory: history,
            error: e.toString().replaceFirst('Exception: ', ''),
          ),
        );
      }
    }
  }

  Future<void> saveHeatIndex(WeatherInfo weather) async {
    final entry = '${weather.city}: ${weather.heatIndex.toStringAsFixed(1)} °C';
    await storage.saveCalculation(entry);
    final history = await storage.loadCalculations();
    if (!isClosed) emit(state.copyWith(calculationHistory: history));
  }

  @override
  Future<void> close() {
    api.dispose();
    return super.close();
  }
}
