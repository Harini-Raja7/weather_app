import 'package:flutter/material.dart';
import 'screens/intermediate_weather_screen.dart'; // Updated to intermediate screen

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Intermediate Weather App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: false,
      ),
      home: const IntermediateWeatherScreen(), // Show intermediate weather screen
      debugShowCheckedModeBanner: false,
    );
  }
}
