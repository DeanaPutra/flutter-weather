import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:weather/models/weather_model.dart';
import 'package:weather/services/weather_service.dart';
import 'package:weather/models/forecast_model.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final _weatherService = WeatherService();
  final TextEditingController _cityController = TextEditingController();
  String _currentCity = "Denpasar"; // Kota default

  // Future untuk data cuaca saat ini
  Future<WeatherModel>? _currentWeatherFuture;
  // Future untuk data prakiraan 5 hari
  Future<List<DailyForecast>>? _fiveDayForecastFuture;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    // Inisialisasi TabController untuk 3 tab (Hari Ini, Besok, Lusa)
    _tabController = TabController(length: 3, vsync: this);
    _fetchWeather(_currentCity);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  // Fungsi untuk mengambil cuaca saat ini dan prakiraan 5 hari
  _fetchWeather(String cityName) {
    setState(() {
      _currentWeatherFuture = _weatherService.fetchCurrentWeather(cityName);
      _fiveDayForecastFuture = _weatherService.fetchFiveDayForecast(cityName);
    });
  }

  // --- Fungsi Pembantu ---

  // Menentukan animasi Lottie berdasarkan kondisi cuaca
  String getWeatherAnimation(String? mainCondition) {
    if (mainCondition == null) return 'assets/sunny.json';
    switch (mainCondition.toLowerCase()) {
      case 'clouds':
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'dust':
      case 'fog':
        return 'assets/cloud.json'; // Jalur Aset untuk Awan
      case 'rain':
      case 'drizzle':
      case 'shower rain':
        return 'assets/rainy.json'; // Jalur Aset untuk Hujan
      case 'thunderstorm':
      case 'thunder':
        return 'assets/thunder.json'; // Jalur Aset untuk Badai
      case 'clear':
        return 'assets/sunny.json'; // Jalur Aset untuk Cerah
      default:
        return 'assets/sunny.json';
    }
  }
  // --- Widget Builders for UI Components ---

  // Widget utama untuk menampilkan cuaca dan prakiraan harian
  Widget _buildWeatherDisplay(
    WeatherModel? currentWeather,
    DailyForecast? dailyForecast,
    String dayLabel,
  ) {
    ForecastItem? displayForecast =
        dayLabel == "Hari Ini" && currentWeather != null
        ? ForecastItem(
            dateTime: DateTime.now().toLocal(),
            temperature: currentWeather.temperature,
            mainCondition: currentWeather.mainCondition,
            description: currentWeather.description,
            humidity: currentWeather.humidity,
            windSpeed: currentWeather.windSpeed,
          )
        : (dailyForecast?.hourlyForecasts.isNotEmpty == true
              ? dailyForecast!.hourlyForecasts.first
              : null);

    if (displayForecast == null) {
      return const Center(
        child: Text(
          "Data tidak tersedia",
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                // Animasi Lottie di tengah
                Lottie.asset(
                  getWeatherAnimation(displayForecast.mainCondition),
                  height: 150,
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Kondisi utama
            Text(
              displayForecast.mainCondition,
              style: const TextStyle(
                fontSize: 28,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),

            // Suhu
            Text(
              '${displayForecast.temperature.round()}°C',
              style: const TextStyle(
                fontSize: 72,
                color: Colors.white,
                fontWeight: FontWeight.w300,
              ),
            ),

            // Suhu min/max
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.arrow_downward,
                  color: Colors.white70,
                  size: 18,
                ),
                Text(
                  '${(currentWeather?.tempMin ?? displayForecast.temperature).round()}°C',
                  style: const TextStyle(fontSize: 18, color: Colors.white70),
                ),
                const SizedBox(width: 10),
                const Icon(Icons.arrow_upward, color: Colors.white70, size: 18),
                Text(
                  '${(currentWeather?.tempMax ?? displayForecast.temperature).round()}°C',
                  style: const TextStyle(fontSize: 18, color: Colors.white70),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Detail cuaca
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildDetailItem(
                    icon: Icons.water_drop,
                    label: "Kelembaban",
                    value: '${displayForecast.humidity}%',
                    iconColor: Colors.lightBlueAccent,
                  ),
                  _buildDetailItem(
                    icon: Icons.air,
                    label: "Kecepatan Angin",
                    value:
                        '${(displayForecast.windSpeed * 3.6).toStringAsFixed(1)} km/jam',
                    iconColor: Colors.lightBlueAccent,
                  ),
                  _buildDetailItem(
                    icon: Icons.near_me,
                    label: "Arah Angin",
                    value: 'Tenggara',
                    iconColor: Colors.lightBlueAccent,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Prakiraan cuaca per bagian hari
            if (dailyForecast != null) _buildHourlyForecastGrid(dailyForecast),
          ],
        ),
      ),
    );
  }

  // Widget untuk Prakiraan Pagi, Siang, Malam, Dini Hari
  Widget _buildHourlyForecastGrid(DailyForecast dailyForecast) {
    // Menggunakan helper di ForecastModel untuk mendapatkan data per bagian hari
    final partOfDayForecasts = {
      'Pagi': dailyForecast.getForecastForPart('pagi'),
      'Siang': dailyForecast.getForecastForPart('siang'),
      'Malam': dailyForecast.getForecastForPart('malam'),
      'Dini Hari': dailyForecast.getForecastForPart('dini hari'),
    };

    return Container(
      padding: const EdgeInsets.all(15.0),
      margin: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Prakiraan Cuaca",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: partOfDayForecasts.entries.map((entry) {
              final String label = entry.key;
              final ForecastItem? forecast = entry.value;
              return Column(
                children: [
                  Text(label, style: const TextStyle(color: Colors.white70)),
                  Lottie.asset(
                    getWeatherAnimation(forecast?.mainCondition),
                    height: 50,
                    width: 50,
                  ),
                  Text(
                    '${forecast?.temperature.round() ?? '-'}°C',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // Widget pembantu untuk Detail Item Cuaca
  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
    Color iconColor = Colors.white,
    Color labelColor = Colors.white70,
    Color valueColor = Colors.white,
  }) {
    return Column(
      children: [
        Icon(icon, size: 30, color: iconColor),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: labelColor)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Bagian kiri: ikon + tanggal + nama kota
              Row(
                children: [
                  const Icon(Icons.search, color: Colors.white),
                  const SizedBox(width: 6),
                  Text(
                    DateFormat('dd MMM').format(DateTime.now().toLocal()),
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(width: 10),
                  const Icon(Icons.cloud_queue, color: Colors.white, size: 26),
                  const SizedBox(width: 6),
                  Text(
                    _currentCity,
                    style: const TextStyle(color: Colors.white, fontSize: 20),
                  ),
                ],
              ),

              // Bagian kanan: tanggal dan tombol refresh
              Row(
                children: [
                  Text(
                    DateFormat(
                      'dd/MM/yy HH:mm',
                    ).format(DateTime.now().toLocal()),
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.white),
                    onPressed: () => _fetchWeather(_currentCity),
                  ),
                ],
              ),
            ],
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          indicatorSize: TabBarIndicatorSize.tab,
          tabs: const [
            Tab(text: "Hari Ini"),
            Tab(text: "Besok"),
            Tab(text: "Lusa"),
          ],
        ),
      ),

      extendBodyBehindAppBar: true,
      body: Container(
        // Latar belakang gradien
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade800, Colors.blue.shade400],
          ),
        ),
        child: SafeArea(
          child: TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Hari Ini
              FutureBuilder<List<dynamic>>(
                future: Future.wait([
                  _currentWeatherFuture!,
                  _fiveDayForecastFuture!,
                ]),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error: ${snapshot.error}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    );
                  } else if (snapshot.hasData) {
                    final currentWeather = snapshot.data![0] as WeatherModel;
                    final List<DailyForecast> forecasts =
                        snapshot.data![1] as List<DailyForecast>;

                    // Mendapatkan prakiraan hari ini dari daftar 5-hari
                    DailyForecast? todayForecast =
                        forecasts.isNotEmpty &&
                            forecasts.first.date.day == DateTime.now().day &&
                            forecasts.first.date.month == DateTime.now().month
                        ? forecasts.first
                        : null;

                    return _buildWeatherDisplay(
                      currentWeather,
                      todayForecast,
                      "Hari Ini",
                    );
                  }
                  return const Center(
                    child: Text(
                      "Tidak ada data cuaca.",
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                },
              ),

              // Tab 2: Besok
              FutureBuilder<List<DailyForecast>>(
                future: _fiveDayForecastFuture,
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data!.length < 2) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }
                  final forecasts = snapshot.data!;
                  // Ambil data hari ke-2 (index 1, karena index 0 adalah Hari Ini)
                  DailyForecast? tomorrowForecast = forecasts.length > 1
                      ? forecasts[1]
                      : null;
                  return _buildWeatherDisplay(null, tomorrowForecast, "Besok");
                },
              ),

              // Tab 3: Lusa
              FutureBuilder<List<DailyForecast>>(
                future: _fiveDayForecastFuture,
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data!.length < 3) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }
                  final forecasts = snapshot.data!;
                  // Ambil data hari ke-3 (index 2)
                  DailyForecast? dayAfterTomorrowForecast = forecasts.length > 2
                      ? forecasts[2]
                      : null;
                  return _buildWeatherDisplay(
                    null,
                    dayAfterTomorrowForecast,
                    "Lusa",
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
