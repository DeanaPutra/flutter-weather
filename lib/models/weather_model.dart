class WeatherModel {
  final String cityName;
  final double temperature;
  final double tempMin;
  final double tempMax;
  final String mainCondition;
  final String description;
  final int humidity;
  final double windSpeed;

  WeatherModel({
    required this.cityName,
    required this.temperature,
    required this.tempMin,
    required this.tempMax,
    required this.mainCondition,
    required this.description,
    required this.humidity,
    required this.windSpeed,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final mainData = json['main'];
    final weatherData = json['weather'][0];

    return WeatherModel(
      cityName: json['name'] ?? '',
      temperature: (mainData['temp'] ?? 0).toDouble(),
      tempMin: (mainData['temp_min'] ?? 0).toDouble(),
      tempMax: (mainData['temp_max'] ?? 0).toDouble(),
      mainCondition: weatherData['main'] ?? '',
      description: weatherData['description'] ?? '',
      humidity: mainData['humidity'] ?? 0,
      windSpeed: (json['wind']['speed'] ?? 0).toDouble(),
    );
  }
}
