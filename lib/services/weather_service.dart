import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:weather/models/weather_model.dart';
import 'package:weather/models/forecast_model.dart'; // Import model baru untuk prakiraan

class WeatherService {
  final String apiKey = '2fc95c75bc63b711f6f585b15031039e';

  static const String currentWeatherBaseUrl =
      'https://api.openweathermap.org/data/2.5/weather';
  static const String forecastBaseUrl =
      'https://api.openweathermap.org/data/2.5/forecast';

  /// Mengambil data cuaca saat ini berdasarkan nama kota
  Future<WeatherModel> fetchCurrentWeather(String cityName) async {
    final url = Uri.parse(
      '$currentWeatherBaseUrl?q=$cityName&appid=$apiKey&units=metric',
    );

    print('🔍 Requesting current weather: $url'); // Debugging

    final response = await http.get(url);

    if (response.statusCode == 200) {
      print('✅ Cuaca berhasil diambil!');
      return WeatherModel.fromJson(json.decode(response.body));
    } else {
      print('❌ Gagal memuat cuaca: ${response.statusCode} - ${response.body}');
      throw Exception(
        'Gagal memuat data cuaca saat ini. Status: ${response.statusCode}',
      );
    }
  }

  /// Mengambil data prakiraan 5 hari / 3 jam
  Future<List<DailyForecast>> fetchFiveDayForecast(String cityName) async {
    final url = Uri.parse(
      '$forecastBaseUrl?q=$cityName&appid=$apiKey&units=metric',
    );

    print('🔍 Requesting forecast: $url'); // Debugging

    final response = await http.get(url);

    if (response.statusCode == 200) {
      print('✅ Prakiraan berhasil diambil!');
      final Map<String, dynamic> jsonBody = json.decode(response.body);
      final List<dynamic> forecastList = jsonBody['list'];

      // Map untuk mengelompokkan prakiraan per hari (hanya tanggal)
      Map<DateTime, List<ForecastItem>> dailyForecastMap = {};

      for (var itemJson in forecastList) {
        final forecastItem = ForecastItem.fromJson(itemJson);
        final date = DateTime(
          forecastItem.dateTime.year,
          forecastItem.dateTime.month,
          forecastItem.dateTime.day,
        );

        if (!dailyForecastMap.containsKey(date)) {
          dailyForecastMap[date] = [];
        }
        dailyForecastMap[date]!.add(forecastItem);
      }

      // Konversi map menjadi list DailyForecast
      List<DailyForecast> dailyForecasts = [];
      dailyForecastMap.forEach((date, items) {
        dailyForecasts.add(DailyForecast(date: date, hourlyForecasts: items));
      });

      // Urutkan berdasarkan tanggal
      dailyForecasts.sort((a, b) => a.date.compareTo(b.date));

      return dailyForecasts;
    } else {
      print(
        '❌ Gagal memuat prakiraan: ${response.statusCode} - ${response.body}',
      );
      throw Exception(
        'Gagal memuat data prakiraan cuaca. Status: ${response.statusCode}',
      );
    }
  }
}
