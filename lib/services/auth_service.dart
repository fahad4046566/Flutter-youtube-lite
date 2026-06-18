import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static String get _baseUrl => dotenv.env['BASE_URL'] ?? '';

  Future<Map<String, dynamic>> login(String identifier, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/users/login'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({
        if (identifier.contains('@'))
          'email': identifier
        else
          'username': identifier,
        'password': password,
      }),
    );
    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Login failed');
    }
  }

  Future<Map<String, dynamic>> getCurrentUser(String accessToken) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/users/current-user'),
      headers: {'Authorization': 'Bearer $accessToken'},
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 200) return data['data'];
    throw Exception(data['message'] ?? 'Failed to fetch user');
  }
}
