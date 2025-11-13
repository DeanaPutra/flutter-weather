class ForecastItem {
  final DateTime dateTime;
  final double temperature;
  final String mainCondition;
  final String description;
  final int humidity;
  final double windSpeed;

  ForecastItem({
    required this.dateTime,
    required this.temperature,
    required this.mainCondition,
    required this.description,
    required this.humidity,
    required this.windSpeed,
  });

  factory ForecastItem.fromJson(Map<String, dynamic> json) {
    return ForecastItem(
      dateTime: DateTime.fromMillisecondsSinceEpoch(
        json['dt'] * 1000,
        isUtc: true,
      ).toLocal(),
      temperature: json['main']['temp'].toDouble(),
      mainCondition: json['weather'][0]['main'],
      description: json['weather'][0]['description'],
      humidity: json['main']['humidity'],
      windSpeed: json['wind']['speed'].toDouble(),
    );
  }
}

class DailyForecast {
  final DateTime date;
  final List<ForecastItem> hourlyForecasts;

  DailyForecast({required this.date, required this.hourlyForecasts});

  ForecastItem? getForecastForPart(String partOfDay) {
    int startHour;
    int endHour;

    switch (partOfDay.toLowerCase()) {
      case 'pagi':
        startHour = 6;
        endHour = 9;
        break;
      case 'siang':
        startHour = 12;
        endHour = 15;
        break;
      case 'malam':
        startHour = 18;
        endHour = 21;
        break;
      case 'dini hari':
        startHour = 0;
        endHour = 3;
        break;
      default:
        return null;
    }

    for (var item in hourlyForecasts) {
      if (item.dateTime.hour >= startHour && item.dateTime.hour <= endHour) {
        return item;
      }
    }

    return hourlyForecasts.isNotEmpty ? hourlyForecasts.first : null;
  }
}
