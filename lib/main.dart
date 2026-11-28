import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/weather_cubit.dart';
import 'data/weather_storage.dart';
import 'requests/weather_api.dart';
import 'screens/weather_page.dart';

void main() => runApp(const WeatherApp());

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => WeatherCubit(WeatherApi(), WeatherStorage())..load(),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      home: const WeatherPage(),
    ),
  );
}
