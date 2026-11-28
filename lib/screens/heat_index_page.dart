import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/weather_cubit.dart';
import '../models/weather_info.dart';

class HeatIndexPage extends StatefulWidget {
  const HeatIndexPage({
    required this.initialTemperature,
    required this.initialHumidity,
    super.key,
  });

  final double initialTemperature;
  final int initialHumidity;

  @override
  State<HeatIndexPage> createState() => _HeatIndexPageState();
}

class _HeatIndexPageState extends State<HeatIndexPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _temperatureController;
  late final TextEditingController _humidityController;
  double? _result;
  bool _tooCold = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _temperatureController = TextEditingController(
      text: widget.initialTemperature.toStringAsFixed(1),
    );
    _humidityController = TextEditingController(
      text: widget.initialHumidity.toString(),
    );
  }

  @override
  void dispose() {
    _temperatureController.dispose();
    _humidityController.dispose();
    super.dispose();
  }

  String? _validateTemperature(String? value) {
    final temperature = double.tryParse((value ?? '').replaceAll(',', '.'));
    if (temperature == null || !temperature.isFinite) {
      return 'Введите температуру числом';
    }
    if (temperature < -90 || temperature > 60) {
      return 'Введите температуру от −90 до 60 °C';
    }
    return null;
  }

  String? _validateHumidity(String? value) {
    final humidity = int.tryParse(value ?? '');
    if (humidity == null || humidity < 0 || humidity > 100) {
      return 'Введите влажность от 0 до 100%';
    }
    return null;
  }

  Future<void> _calculate() async {
    if (!_formKey.currentState!.validate()) return;
    final temperature = double.parse(
      _temperatureController.text.replaceAll(',', '.'),
    );
    final humidity = int.parse(_humidityController.text);
    if (temperature < 26.7) {
      setState(() {
        _result = null;
        _tooCold = true;
      });
      return;
    }

    final weather = WeatherInfo(
      city: 'Чита',
      temperature: temperature,
      feelsLike: temperature,
      humidity: humidity,
      description: 'Расчёт индекса жары',
      windSpeed: 0,
      updatedAt: DateTime.now(),
    );
    setState(() {
      _saving = true;
      _tooCold = false;
    });
    try {
      await context.read<WeatherCubit>().saveHeatIndex(weather);
      if (mounted) setState(() => _result = weather.heatIndex);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Расчёт индекса жары')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Индекс жары оценивает, как температура ощущается при заданной влажности.',
        ),
        const SizedBox(height: 16),
        Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _temperatureController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Температура, °C',
                  border: OutlineInputBorder(),
                ),
                validator: _validateTemperature,
                onChanged: (_) => setState(() => _result = null),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _humidityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Влажность, %',
                  border: OutlineInputBorder(),
                ),
                validator: _validateHumidity,
                onChanged: (_) => setState(() => _result = null),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _saving ? null : _calculate,
                icon: const Icon(Icons.calculate),
                label: Text(_saving ? 'Сохраняю…' : 'Рассчитать и сохранить'),
              ),
            ],
          ),
        ),
        if (_tooCold)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Text(
              'При температуре ниже 26,7 °C индекс жары не рассчитывается. Введите более высокую температуру для примера.',
            ),
          ),
        if (_result != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              'Индекс жары: ${_result!.toStringAsFixed(1)} °C. Расчёт сохранён в истории на главном экране.',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
      ],
    ),
  );
}
