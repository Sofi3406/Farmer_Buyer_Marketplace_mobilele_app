import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:5000/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000/api';
    }
    return 'http://localhost:5000/api';
  }

  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<dynamic> post(String endpoint, Map<String, dynamic> data) async {
    final res = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    return _handleResponse(res);
  }

  static Future<dynamic> get(String endpoint) async {
    final res = await http.get(Uri.parse('$baseUrl$endpoint'), headers: await _headers());
    return _handleResponse(res);
  }

  static Future<dynamic> put(String endpoint, Map<String, dynamic> data) async {
    final res = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    return _handleResponse(res);
  }

  static Future<dynamic> delete(String endpoint) async {
    final res = await http.delete(Uri.parse('$baseUrl$endpoint'), headers: await _headers());
    return _handleResponse(res);
  }

  static dynamic _handleResponse(http.Response res) {
    final body = res.body;

    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (body.isEmpty) return null;
      return jsonDecode(body);
    } else {
      String message = 'Request failed (${res.statusCode})';
      try {
        final decoded = jsonDecode(body);
        if (decoded is Map<String, dynamic> && decoded['message'] != null) {
          message = decoded['message'].toString();
        } else if (body.isNotEmpty) {
          message = body;
        }
      } catch (_) {
        if (body.isNotEmpty) message = body;
      }
      throw Exception(message);
    }
  }
}