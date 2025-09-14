import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Use 10.0.2.2 for Android emulator to connect to localhost on the host machine.
  // For web and other platforms, 127.0.0.1 is fine.
  static final String _baseUrl = kIsWeb ? 'http://127.0.0.1:8000' : (Platform.isAndroid ? 'http://10.0.2.2:8000' : 'http://127.0.0.1:8000');

  Future<Map<String, dynamic>> signUp(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/signup'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );
      return _handleAuthResponse(response, isLogin: false);
    } catch (e) {
      return {'success': false, 'message': 'Could not connect to the server. Please try again later.'};
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/token'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'username': email, 'password': password},
      );
      return _handleAuthResponse(response, isLogin: true);
    } catch (e) {
      return {'success': false, 'message': 'Could not connect to the server. Please try again later.'};
    }
  }

  Future<void> storeToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    // For production, flutter_secure_storage is recommended for storing tokens.
    await prefs.setString('auth_token', token);
  }

  Map<String, dynamic> _handleAuthResponse(http.Response response, {required bool isLogin}) {
    final body = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return {'success': true, 'data': body};
    } else {
      String errorMessage = 'An unknown error occurred';
      if (body['detail'] is String) {
        errorMessage = body['detail'];
      } else if (body['detail'] is List && body['detail'].isNotEmpty) {
        errorMessage = body['detail'][0]['msg'];
      }
      return {'success': false, 'message': errorMessage};
    }
  }
}