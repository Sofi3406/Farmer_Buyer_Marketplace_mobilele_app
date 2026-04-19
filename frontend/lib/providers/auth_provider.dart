import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/user.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool get isAuthenticated => _user != null;
  String? get userRole => _user?.role;

  String _extractMessage(dynamic data, String fallback) {
    if (data is Map<String, dynamic> && data['message'] != null) {
      return data['message'].toString();
    }
    if (data is String && data.trim().isNotEmpty) {
      return data;
    }
    return fallback;
  }

  Future<void> login(String email, String password) async {
    final data = await ApiService.post('/auth/login', {'email': email, 'password': password});
    _user = User.fromJson(data);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', _user!.token);
    notifyListeners();
  }

  Future<void> register(String name, String email, String password, String role, Map location, {Map? farmDetails}) async {
    final data = await ApiService.post('/auth/register', {
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      'location': location,
      'farmDetails': farmDetails,
    });
    _user = User.fromJson(data);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', _user!.token);
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    _user = null;
    notifyListeners();
  }

  Future<String> forgotPassword(String email) async {
    final data = await ApiService.post('/auth/forgot-password', {'email': email});
    return _extractMessage(data, 'Password reset instructions sent.');
  }

  Future<String> resetPassword(String token, String newPassword) async {
    final data = await ApiService.post('/auth/reset-password', {
      'token': token,
      'password': newPassword,
    });
    return _extractMessage(data, 'Password has been reset successfully.');
  }
}