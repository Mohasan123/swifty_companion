import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  static const String _baseUrl = 'https://api.intra.42.fr';
  static const String _tokenKey = 'access_token';
  static const String _tokenExpiryKey = 'token_expiry';

  final _storage = const FlutterSecureStorage();

  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Get access token (with auto-refresh)
  Future<String> _getAccessToken() async {
    // Check if token exists and is still valid
    final token = await _storage.read(key: _tokenKey);
    final expiryStr = await _storage.read(key: _tokenExpiryKey);

    if (token != null && expiryStr != null) {
      final expiry = DateTime.parse(expiryStr);
      if (DateTime.now().isBefore(expiry)) {
        return token;
      }
    }

    // Token doesn't exist or expired, get new one
    return await _refreshToken();
  }

  // Request new access token from 42 API
  Future<String> _refreshToken() async {
    final clientId = dotenv.env['CLIENT_ID'];
    final clientSecret = dotenv.env['CLIENT_SECRET'];

    if (clientId == null || clientSecret == null) {
      throw Exception('CLIENT_ID or CLIENT_SECRET not found in .env file');
    }

    final response = await http.post(
      Uri.parse('$_baseUrl/oauth/token'),
      body: {
        'grant_type': 'client_credentials',
        'client_id': clientId,
        'client_secret': clientSecret,
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final token = data['access_token'];
      final expiresIn = data['expires_in'] as int;

      // Store token and expiry time
      await _storage.write(key: _tokenKey, value: token);
      final expiry = DateTime.now().add(Duration(seconds: expiresIn - 60)); // Subtract 60s buffer
      await _storage.write(key: _tokenExpiryKey, value: expiry.toIso8601String());

      return token;
    } else {
      throw Exception('Failed to get access token: ${response.statusCode}');
    }
  }

  // Fetch user data by login
  Future<Map<String, dynamic>> getUserByLogin(String login) async {
    final token = await _getAccessToken();

    final response = await http.get(
      Uri.parse('$_baseUrl/v2/users/$login'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else if (response.statusCode == 404) {
      throw Exception('User not found');
    } else {
      throw Exception('Failed to load user data: ${response.statusCode}');
    }
  }

  // Clear stored token (useful for logout or testing)
  Future<void> clearToken() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _tokenExpiryKey);
  }
}