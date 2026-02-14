import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String _baseUrl = 'https://api.souverainsuite.local/api/v1';
  
  late Dio _dio;
  
  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('access_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          // Token expired - in production, refresh token here
          return handler.next(error);
        }
        return handler.next(error);
      },
    ));
  }

  // Health check
  Future<Map<String, dynamic>> getHealth() async {
    try {
      final response = await _dio.get('/health');
      return response.data;
    } catch (e) {
      return {'status': 'error', 'message': e.toString()};
    }
  }

  // Auth
  Future<Map<String, dynamic>> getAuthConfig() async {
    final response = await _dio.get('/auth/config');
    return response.data;
  }

  // Applications
  Future<Map<String, dynamic>> getApps() async {
    final response = await _dio.get('/apps');
    return response.data;
  }

  Future<Map<String, dynamic>> getAppById(String id) async {
    final response = await _dio.get('/apps/$id');
    return response.data;
  }

  // Search
  Future<Map<String, dynamic>> search(String query) async {
    final response = await _dio.get('/search', queryParameters: {'q': query});
    return response.data;
  }

  Future<Map<String, dynamic>> searchInService(String service, String query) async {
    final response = await _dio.get('/search/$service', queryParameters: {'q': query});
    return response.data;
  }

  // Notifications
  Future<Map<String, dynamic>> getNotifications() async {
    final response = await _dio.get('/notifications');
    return response.data;
  }

  Future<void> markNotificationRead(String id) async {
    await _dio.patch('/notifications/$id');
  }

  Future<void> markAllNotificationsRead() async {
    await _dio.post('/notifications/read-all');
  }

  Future<void> deleteNotification(String id) async {
    await _dio.delete('/notifications/$id');
  }

  // User
  Future<Map<String, dynamic>?> getCurrentUser() async {
    try {
      final response = await _dio.get('/user');
      return response.data;
    } catch (e) {
      return null;
    }
  }
}
