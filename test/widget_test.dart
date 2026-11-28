import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:my_app/models/weather_info.dart';
import 'package:my_app/requests/weather_api.dart';

void main() {
  test(
    'API запрашивает координаты Читы и преобразует текущую погоду',
    () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'api.open-meteo.com');
        expect(request.url.queryParameters['latitude'], '52.0336');
        expect(request.url.queryParameters['longitude'], '113.5010');
        return http.Response('''
        {"current":{"time":"2026-11-28T13:45","temperature_2m":-8.4,
        "relative_humidity_2m":78,"apparent_temperature":-12.3,
        "weather_code":3,"wind_speed_10m":3.9}}
      ''', 200);
      });
      final api = WeatherApi(client: client);
      final weather = await api.fetchWeather();
      expect(weather.city, 'Чита');
      expect(weather.temperature, -8.4);
      expect(weather.description, 'Пасмурно');
      api.dispose();
    },
  );

  test('В холодную погоду индекс жары равен температуре воздуха', () {
    final weather = WeatherInfo(
      city: 'Чита',
      temperature: -8,
      feelsLike: -12,
      humidity: 78,
      description: 'Снег',
      windSpeed: 3,
      updatedAt: DateTime(2026),
    );
    expect(weather.heatIndex, -8);
  });

  test('Индекс жары для 32 °C и влажности 78% равен примерно 43,5 °C', () {
    final weather = WeatherInfo(
      city: 'Чита',
      temperature: 32,
      feelsLike: 32,
      humidity: 78,
      description: 'Ясно',
      windSpeed: 0,
      updatedAt: DateTime(2026),
    );
    expect(weather.heatIndex, closeTo(43.5, 0.1));
  });
}
