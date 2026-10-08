import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  ApiService({
    this.baseUrl = 'http://127.0.0.1:8000',
  });

  final String baseUrl;

  String? _accessToken;

  String? get accessToken => _accessToken;

  // ================================
  // LOGIN
  // ================================

  Future<bool> login({
    required String phoneNumber,
    required String password,
  }) async => (await loginWithRole(phoneNumber: phoneNumber, password: password)) != null;

  Future<String?> loginWithRole({
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone_number': phoneNumber, 'password': password}),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        _accessToken = data['access_token'] as String?;
        ApiTokenBridge.setToken(_accessToken);
        return data['role']?.toString();
      }
      print('LOGIN STATUS: ${response.statusCode} ${response.body}');
      return null;
    } catch (e) {
      print('LOGIN ERROR: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> register({
    required String name,
    required String phoneNumber,
    required String password,
    required String role,
    String preferredLanguage = 'en',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'phone_number': phoneNumber,
          'password': password,
          'role': role,
          'preferred_language': preferredLanguage,
        }),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      print('REGISTER STATUS: ${response.statusCode} ${response.body}');
      return null;
    } catch (e) {
      print('REGISTER ERROR: $e');
      return null;
    }
  }

  void clearToken() { _accessToken = null; ApiTokenBridge.setToken(null); }

  // ================================
  // TEST BACKEND CONNECTION
  // ================================

  Future<bool> testConnection() async {
    try {
      final uri = Uri.parse('$baseUrl/');

      print('================================');
      print('CONNECTING TO BACKEND');
      print('URL: $uri');
      print('================================');

      final response = await http
          .get(
            uri,
            headers: {
              'Connection': 'close',
            },
          )
          .timeout(const Duration(seconds: 10));

      print('================================');
      print('BACKEND RESPONSE RECEIVED');
      print('STATUS CODE: ${response.statusCode}');
      print('BODY: ${response.body}');
      print('================================');

      return response.statusCode == 200;
    } catch (e, stackTrace) {
      print('================================');
      print('BACKEND CONNECTION ERROR');
      print('ERROR: $e');
      print('STACK TRACE: $stackTrace');
      print('================================');

      return false;
    }
  }

  // ================================
  // CREATE RELIEF REQUEST
  // ================================

  Future<bool> createReliefRequest(
    Map<String, dynamic> payload,
  ) async {
    try {
      if (_accessToken == null) {
        print('CREATE REQUEST ERROR: User is not logged in');
        return false;
      }

      final response = await http
          .post(
            Uri.parse('$baseUrl/api/requests'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_accessToken',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 10));

      print('================================');
      print('CREATE REQUEST STATUS: ${response.statusCode}');
      print('CREATE REQUEST RESPONSE: ${response.body}');
      print('================================');

      return response.statusCode >= 200 &&
          response.statusCode < 300;
    } catch (e) {
      print('CREATE REQUEST ERROR: $e');
      return false;
    }
  }

  // ================================
  // GET RELIEF REQUESTS
  // ================================

  Future<List<dynamic>?> getReliefRequests() async {
    try {
      if (_accessToken == null) {
        print('GET REQUESTS ERROR: User is not logged in');
        return null;
      }

      final response = await http
          .get(
            Uri.parse('$baseUrl/api/requests'),
            headers: {
              'Authorization': 'Bearer $_accessToken',
            },
          )
          .timeout(const Duration(seconds: 10));

      print('================================');
      print('GET REQUESTS STATUS: ${response.statusCode}');
      print('GET REQUESTS RESPONSE: ${response.body}');
      print('================================');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is List) {
          return data;
        }

        print('GET REQUESTS ERROR: Response is not a list');
        return null;
      }

      return null;
    } catch (e) {
      print('GET REQUESTS ERROR: $e');
      return null;
    }
  }

  // ================================
  // UPDATE RELIEF REQUEST STATUS
  // ================================

  Future<bool> updateRequestStatus({
    required String requestId,
    required String status,
  }) async {
    try {
      if (_accessToken == null) {
        print('UPDATE STATUS ERROR: User is not logged in');
        return false;
      }

      final response = await http
          .patch(
            Uri.parse('$baseUrl/api/requests/$requestId/status'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_accessToken',
            },
            body: jsonEncode({
              'status': status,
            }),
          )
          .timeout(const Duration(seconds: 10));

      print('================================');
      print('UPDATE STATUS CODE: ${response.statusCode}');
      print('UPDATE STATUS RESPONSE: ${response.body}');
      print('================================');

      return response.statusCode >= 200 &&
          response.statusCode < 300;
    } catch (e) {
      print('UPDATE STATUS ERROR: $e');
      return false;
    }
  }

  // ================================
  // SYNC OFFLINE REQUESTS
  // ================================
  //
  // Sends locally stored offline requests
  // to the backend using:
  //
  // POST /api/sync/batch?device_id=...
  //
  // Backend expects:
  //
  // [
  //   {
  //     "category": "...",
  //     "description": "...",
  //     "latitude": ...,
  //     "longitude": ...,
  //     "pincode": "...",
  //     "photo_url": null,
  //     "source": "app"
  //   }
  // ]

  Future<bool> syncRequests({
    required String deviceId,
    required List<Map<String, dynamic>> requests,
  }) async {
    try {
      if (_accessToken == null) {
        print('SYNC ERROR: User is not logged in');
        return false;
      }

      if (requests.isEmpty) {
        print('SYNC: No requests to sync');
        return true;
      }

      final uri = Uri.parse(
        '$baseUrl/api/sync/batch?device_id=$deviceId',
      );

      print('================================');
      print('SYNCING OFFLINE REQUESTS');
      print('URL: $uri');
      print('DEVICE ID: $deviceId');
      print('REQUEST COUNT: ${requests.length}');
      print('================================');

      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_accessToken',
            },
            body: jsonEncode(requests),
          )
          .timeout(const Duration(seconds: 15));

      print('================================');
      print('SYNC STATUS: ${response.statusCode}');
      print('SYNC RESPONSE: ${response.body}');
      print('================================');

      return response.statusCode >= 200 &&
          response.statusCode < 300;
    } catch (e, stackTrace) {
      print('================================');
      print('SYNC ERROR');
      print('ERROR: $e');
      print('STACK TRACE: $stackTrace');
      print('================================');

      return false;
    }
  }
}

class ApiTokenBridge {
  static void setToken(String? token) {
    // Implemented by the shared ApiClient without creating a hard dependency
    // from the core service at construction time.
    SharedApiToken.value = token;
  }
}

class SharedApiToken {
  static String? value;
}
