// lib/services/auth_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants.dart';

class AuthService {
  // create a single secure storage instance
  static const _storage = FlutterSecureStorage();

  /// Register a new user
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );

    final data = jsonDecode(response.body);
    return {'statusCode': response.statusCode, 'data': data};
  }

  /// Login user
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'email': email, 'password': password}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['data']?['token'] != null) {
      // Save token locally
      // ✅ Save token securely
      await _storage.write(key: 'auth_token', value: data['data']['token']);
    }

    return {'statusCode': response.statusCode, 'data': data};
  }

  /// Logout user
  static Future<void> logout() async {
    await _storage.delete(key: 'auth_token');
  }

  /// Get stored token
  static Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }
}
