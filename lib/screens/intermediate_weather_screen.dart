import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

class IntermediateWeatherScreen extends StatefulWidget {
  const IntermediateWeatherScreen({super.key});

  @override
  _IntermediateWeatherScreenState createState() =>
      _IntermediateWeatherScreenState();
}

class _IntermediateWeatherScreenState
    extends State<IntermediateWeatherScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  Future<Weather>? _futureWeather;

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _search() {
    final city = _controller.text.trim();
    if (city.isNotEmpty) {
      setState(() {
        _futureWeather = WeatherService.fetchWeather(city);
      });
    }
  }

  // Gradient based on weather or first launch
  List<Color> _getBackgroundColors(String description) {
    description = description.toLowerCase();
    if (description.contains("cloud")) {
      return [Colors.blueGrey.shade700, Colors.grey.shade900];
    } else if (description.contains("rain")) {
      return [Colors.indigo.shade700, Colors.blueGrey.shade900];
    } else if (description.contains("clear")) {
      return [Colors.orange.shade700, Colors.deepOrange.shade400];
    } else if (description.contains("snow")) {
      return [Colors.lightBlue.shade400, Colors.blue.shade700];
    } else {
      // Dark professional gradient for first launch
      return [
        const Color(0xFF1E3C72), // deep blue top
        const Color(0xFF2A5298), // medium blue middle
        const Color(0xFF1E3C72), // deep blue bottom
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Weather>(
        future: _futureWeather,
        builder: (context, snapshot) {
          final bool hasWeather = snapshot.hasData;
          final description =
              hasWeather ? snapshot.data!.description : 'default';
          final bgColors = _getBackgroundColors(description);

          return RefreshIndicator(
            onRefresh: () async {
              if (_controller.text.isNotEmpty) _search();
            },
            child: Stack(
              children: [
                // Background gradient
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

                // Subtle cloud overlay
                Positioned(
                  top: 50,
                  left: -50,
                  child: FadeTransition(
                    opacity: Tween(begin: 0.3, end: 0.6)
                        .animate(_animationController),
                    child: Icon(Icons.cloud, size: 120, color: Colors.white24),
                  ),
                ),
                Positioned(
                  top: 150,
                  right: -70,
                  child: FadeTransition(
                    opacity: Tween(begin: 0.3, end: 0.5)
                        .animate(_animationController),
                    child: Icon(Icons.cloud_queue, size: 100, color: Colors.white30),
                  ),
                ),

                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Search bar
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(50),
                            border: Border.all(color: Colors.white.withOpacity(0.3)),
                          ),
                          child: TextField(
                            controller: _controller,
                            decoration: InputDecoration(
                              hintText: "Search city...",
                              border: InputBorder.none,
                              hintStyle: const TextStyle(color: Colors.white70),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.search, color: Colors.white),
                                onPressed: _search,
                              ),
                            ),
                            style: const TextStyle(color: Colors.white, fontSize: 18),
                          ),
                        ),
                        const SizedBox(height: 40),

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
                                      ? ListView(
                                          physics: const BouncingScrollPhysics(),
                                          children: [
                                            // Current Weather Glass Card
                                            _glassCard(
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Text(snapshot.data!.cityName,
                                                      style: const TextStyle(
                                                          fontSize: 40,
                                                          fontWeight: FontWeight.bold,
                                                          color: Colors.white)),
                                                  const SizedBox(height: 10),
                                                  Image.network(
                                                    "https://openweathermap.org/img/wn/${snapshot.data!.icon}@4x.png",
                                                    width: 120,
                                                    height: 120,
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Text("${snapshot.data!.temperature.toStringAsFixed(1)}°C",
                                                      style: const TextStyle(
                                                          fontSize: 60,
                                                          fontWeight: FontWeight.bold,
                                                          color: Colors.white)),
                                                  const SizedBox(height: 5),
                                                  Text(snapshot.data!.description,
                                                      style: const TextStyle(
                                                          fontSize: 22,
                                                          fontStyle: FontStyle.italic,
                                                          color: Colors.white70)),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 30),

                                            // Hourly Forecast horizontal cards
                                            _forecastSection("Hourly Forecast", 12, true),

                                            const SizedBox(height: 30),

                                            // 7-Day Forecast horizontal cards
                                            _forecastSection("7-Day Forecast", 7, false),
                                          ],
                                        )
                                      : _firstLaunchCard(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Glassmorphic Card
  Widget _glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(25),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Colors.white.withOpacity(0.3)),
          ),
          child: child,
        ),
      ),
    );
  }

  // First Launch Screen
  Widget _firstLaunchCard() {
    return Center(
      child: _glassCard(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wb_sunny, size: 100, color: Colors.white),
            const SizedBox(height: 20),
            const Text("Welcome to WeatherApp",
                style: TextStyle(
                    fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text(
              "Search any city to view live weather updates.",
              style: TextStyle(color: Colors.white70, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Forecast Section with Horizontal Cards
  Widget _forecastSection(String title, int itemCount, bool isHourly) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        SizedBox(
          height: isHourly ? 120 : 150,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: itemCount,
            itemBuilder: (context, index) {
              return Container(
                width: isHourly ? 80 : 100,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(isHourly ? Icons.wb_sunny : Icons.wb_cloudy,
                        color: Colors.white),
                    const SizedBox(height: 8),
                    Text(
                      isHourly ? "${20 + index}°C" : "22°C",
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      isHourly ? "${index + 1}h" : "Mon",
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
