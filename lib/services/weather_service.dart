import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {

  static Future<Map<String, dynamic>> getTokyoWeather() async {
    try {

      const url =
          "https://api.open-meteo.com/v1/forecast?latitude=35.6762&longitude=139.6503&current=temperature_2m,wind_speed_10m";

      final res = await http.get(Uri.parse(url));

      print("STATUS: ${res.statusCode}");
      print("BODY: ${res.body}");

      final data = jsonDecode(res.body);

      // ✅ IMPORTANT SAFE CHECK
      if (data['current'] == null) {
        return {
          "error": "No current weather data",
        };
      }

      return data;

    } catch (e) {
      return {
        "error": e.toString(),
      };
    }
  }
}