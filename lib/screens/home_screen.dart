import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  Future<Weather>? _futureWeather;

  void _search() {
    final city = _controller.text.trim();
    if (city.isNotEmpty) {
      setState(() {
        _futureWeather = WeatherService.fetchWeather(city);
      });
    }
  }

  // Gradient colors based on weather description
  List<Color> _getBackgroundColors(String description) {
    description = description.toLowerCase();
    if (description.contains("cloud")) {
      return [Colors.blueGrey.shade700, Colors.grey.shade900];
    } else if (description.contains("rain")) {
      return [Colors.indigo.shade700, Colors.blueGrey.shade900];
    } else if (description.contains("clear")) {
      return [Colors.orange.shade300, Colors.pinkAccent.shade200]; // warm professional look
    } else if (description.contains("snow")) {
      return [Colors.lightBlue.shade200, Colors.blue.shade400];
    } else {
      // Default gradient for first launch
      return [Colors.purple.shade400, Colors.blue.shade300];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Weather>(
        future: _futureWeather,
        builder: (context, snapshot) {
          final bool hasWeather = snapshot.hasData;
          final description = hasWeather ? snapshot.data!.description : 'default';
          final bgColors = _getBackgroundColors(description);

          return Stack(
            children: [
              // Animated gradient background
              AnimatedContainer(
                duration: const Duration(seconds: 1),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: bgColors,
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                width: double.infinity,
                height: double.infinity,
              ),

              // Main content
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Search bar (neumorphic style)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(50),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                              offset: const Offset(2, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _controller,
                          decoration: InputDecoration(
                            hintText: "Enter city",
                            border: InputBorder.none,
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.search, color: Colors.white),
                              onPressed: _search,
                            ),
                            hintStyle: const TextStyle(color: Colors.white70),
                          ),
                          style: const TextStyle(color: Colors.white, fontSize: 18),
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Weather info area
                      Expanded(
                        child: snapshot.connectionState == ConnectionState.waiting
                            ? const Center(child: CircularProgressIndicator(color: Colors.white))
                            : snapshot.hasError
                                ? Center(
                                    child: Text(
                                      "Error: ${snapshot.error}",
                                      style: const TextStyle(color: Colors.red, fontSize: 16),
                                    ),
                                  )
                                : snapshot.hasData
                                    ? Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          // City Name
                                          Text(
                                            snapshot.data!.cityName,
                                            style: const TextStyle(
                                              fontSize: 42,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                              letterSpacing: 1.2,
                                            ),
                                          ),
                                          const SizedBox(height: 10),

                                          // Weather Icon
                                          Image.network(
                                            "https://openweathermap.org/img/wn/${snapshot.data!.icon}@4x.png",
                                            width: 130,
                                            height: 130,
                                          ),
                                          const SizedBox(height: 10),

                                          // Temperature with animation
                                          AnimatedDefaultTextStyle(
                                            duration: const Duration(milliseconds: 500),
                                            style: const TextStyle(
                                              fontSize: 68,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                            child: Text("${snapshot.data!.temperature.toStringAsFixed(1)}°C"),
                                          ),

                                          const SizedBox(height: 5),

                                          // Weather Description
                                          Text(
                                            snapshot.data!.description,
                                            style: const TextStyle(
                                              fontSize: 24,
                                              fontStyle: FontStyle.italic,
                                              color: Colors.white70,
                                            ),
                                          ),

                                          const SizedBox(height: 30),

                                          // Glassmorphic card for extra info
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(25),
                                            child: BackdropFilter(
                                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 20),
                                                decoration: BoxDecoration(
                                                  color: Colors.white.withOpacity(0.2),
                                                  borderRadius: BorderRadius.circular(25),
                                                  border: Border.all(
                                                    color: Colors.white.withOpacity(0.3),
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                  children: [
                                                    _infoColumn(Icons.water_drop, "Humidity", "${snapshot.data!.humidity}%"),
                                                    _infoColumn(Icons.air, "Wind", "${snapshot.data!.windSpeed} m/s"),
                                                    _infoColumn(Icons.thermostat, "Feels like",
                                                        "${snapshot.data!.temperature.toStringAsFixed(1)}°C"),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    : Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          // Placeholder content for first launch
                                          Text(
                                            "🌤 Welcome to Weather App",
                                            style: TextStyle(
                                              fontSize: 26,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white.withOpacity(0.9),
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          const SizedBox(height: 20),
                                          Icon(Icons.cloud, size: 120, color: Colors.white.withOpacity(0.8)),
                                          const SizedBox(height: 20),
                                          Text(
                                            "Search for a city to get the latest weather",
                                            style: TextStyle(
                                              fontSize: 18,
                                              color: Colors.white.withOpacity(0.8),
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Info columns for humidity, wind, etc.
  Widget _infoColumn(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
      ],
    );
  }
}



