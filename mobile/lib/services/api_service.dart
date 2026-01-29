import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/prediction.dart';

class ApiService {
  // Cambiar según tu IP si usas dispositivo físico
  static const String baseUrl = 'http://192.168.0.141:5000';


  // Para emulador Android: 'http://10.0.2.2:5000'
  // Para dispositivo físico: 'http://TU_IP_LOCAL:5000'

  Future<Map<String, dynamic>> predict(Prediction data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/predict'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data.toJson()),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<List<Prediction>> getHistory({int limit = 10}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/history?limit=$limit'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List predictions = data['predictions'] ?? [];
        return predictions.map((p) => Prediction.fromJson(p)).toList();
      } else {
        throw Exception('Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<bool> checkConnection() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}