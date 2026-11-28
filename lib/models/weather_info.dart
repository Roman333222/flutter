class WeatherInfo {
  const WeatherInfo({
    required this.city,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.description,
    required this.windSpeed,
    required this.updatedAt,
  });
  final String city;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final String description;
  final double windSpeed;
  final DateTime updatedAt;

  double get heatIndex {
    if (temperature < 26.7) return temperature;
    final t = temperature * 9 / 5 + 32;
    final r = humidity.toDouble();
    final hi =
        -42.379 +
        2.04901523 * t +
        10.14333127 * r -
        0.22475541 * t * r -
        0.00683783 * t * t -
        0.05481717 * r * r +
        0.00122874 * t * t * r +
        0.00085282 * t * r * r -
        0.00000199 * t * t * r * r;
    return (hi - 32) * 5 / 9;
  }

  Map<String, dynamic> toJson() => {
    'city': city,
    'temperature': temperature,
    'feelsLike': feelsLike,
    'humidity': humidity,
    'description': description,
    'windSpeed': windSpeed,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory WeatherInfo.fromJson(Map<String, dynamic> json) => WeatherInfo(
    city: json['city'] as String,
    temperature: (json['temperature'] as num).toDouble(),
    feelsLike: ((json['feelsLike'] ?? json['temperature']) as num).toDouble(),
    humidity: json['humidity'] as int,
    description: json['description'] as String,
    windSpeed: (json['windSpeed'] as num).toDouble(),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );
}
