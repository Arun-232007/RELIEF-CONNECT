import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../services/api_service.dart';

/// Shared HTTP client for Member 5 repositories. It uses the same backend
/// and bearer token as Member 3's ApiService.
class ApiClient {
  ApiClient({String? baseUrl}) : baseUrl = baseUrl ?? 'http://10.193.88.65:8000';

  final String baseUrl;
  static String? accessToken;

  Map<String, String> _headers() => {
    'Content-Type': 'application/json',
    if ((accessToken ?? SharedApiToken.value) != null) 'Authorization': 'Bearer ${accessToken ?? SharedApiToken.value}',
  };

  Future<http.Response> get(String path, {Map<String, String>? queryParams}) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: queryParams);
    return http.get(uri, headers: _headers()).timeout(const Duration(seconds: 12));
  }

  Future<http.Response> post(String path, {Map<String, dynamic>? body, Map<String, String>? queryParams}) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: queryParams);
    return http.post(uri, headers: _headers(), body: body == null ? null : jsonEncode(body)).timeout(const Duration(seconds: 12));
  }

  Future<http.Response> patch(String path, {Map<String, dynamic>? body, Map<String, String>? queryParams}) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: queryParams);
    return http.patch(uri, headers: _headers(), body: body == null ? null : jsonEncode(body)).timeout(const Duration(seconds: 12));
  }
}
