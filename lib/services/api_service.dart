import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // iOS Simulator için
  static const String baseUrl = 'http://127.0.0.1:8000';

  // Backend bağlantısını kontrol et
  static Future<bool> checkHealth() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Antrenmanları getir
  static Future<List<dynamic>> getWorkouts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/workouts'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }

    throw Exception('Workouts could not be loaded');
  }

  // Yeni antrenman kaydet
  static Future<bool> createWorkout(
    Map<String, dynamic> workout,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/workouts'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(workout),
    );

    return response.statusCode == 201;
  }
}
