import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../cubit/weather_cubit.dart';
import '../cubit/weather_state.dart';
import 'developer_page.dart';
import 'heat_index_page.dart';

class WeatherPage extends StatelessWidget {
  const WeatherPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Погода и индекс жары'),
      actions: [
        IconButton(
          tooltip: 'О разработчике',
          icon: const Icon(Icons.person),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DeveloperPage()),
          ),
        ),
        IconButton(
          tooltip: 'Обновить',
          icon: const Icon(Icons.refresh),
          onPressed: () => context.read<WeatherCubit>().load(),
        ),
      ],
    ),
    body: BlocBuilder<WeatherCubit, WeatherState>(
      builder: (context, state) {
        if (state.status == WeatherStatus.loading ||
            state.status == WeatherStatus.initial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == WeatherStatus.error) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.error ?? 'Ошибка загрузки'),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => context.read<WeatherCubit>().load(),
                  child: const Text('Повторить'),
                ),
              ],
            ),
          );
        }
        final weather = state.weather!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      weather.city,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Text(
                      '${weather.temperature.toStringAsFixed(1)} °C',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    Text(weather.description),
                    Text(
                      'Ощущается как: ${weather.feelsLike.toStringAsFixed(1)} °C',
                    ),
                    Text(
                      'Влажность: ${weather.humidity}% · Ветер: ${weather.windSpeed.toStringAsFixed(1)} км/ч',
                    ),
                    const Divider(height: 28),
                    FilledButton.icon(
                      onPressed: () =>
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => HeatIndexPage(
                                initialTemperature: weather.temperature,
                                initialHumidity: weather.humidity,
                              ),
                            ),
                          ),
                      icon: const Icon(Icons.calculate),
                      label: const Text('Рассчитать индекс жары'),
                    ),
                    TextButton.icon(
                      onPressed: () => launchUrl(
                        Uri.parse(
                          'https://44.rospotrebnadzor.ru/sanitarnyj_nadzor/7107/',
                        ),
                      ),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Как защититься от жары'),
                    ),
                  ],
                ),
              ),
            ),
            Text(
              'История запросов погоды',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            ...state.weatherHistory.map(
              (w) => ListTile(
                leading: const Icon(Icons.cloud),
                title: Text(
                  '${w.city}: ${w.temperature.toStringAsFixed(1)} °C',
                ),
                subtitle: Text('${w.description} · ${w.updatedAt.toLocal()}'),
              ),
            ),
            Text(
              'История расчётов',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            ...state.calculationHistory.map(
              (item) => ListTile(
                leading: const Icon(Icons.calculate),
                title: Text(item),
              ),
            ),
          ],
        );
      },
    ),
  );
}
