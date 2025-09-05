import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  // 🔑 Your API key
  static const String _apiKey = '386bc94a54acb943c897dddec60e754a';

  // 🌍 Base URL for OpenWeatherMap
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  // 📡 Fetch weather data
  static Future<Weather> fetchWeather(String city) async {
    // 👇 added ",in" to make sure it searches in India
    final url = Uri.parse('$_baseUrl?q=$city,in&appid=$_apiKey&units=metric');
    final response = await http.get(url);

    // Debug prints
    print('API URL: $url');
    print('Response: ${response.body}');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Weather.fromJson(data);
    } else {
      throw Exception('Failed to load weather: ${response.body}');
    }
  }
}
