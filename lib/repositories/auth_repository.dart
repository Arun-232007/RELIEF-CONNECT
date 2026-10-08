import '../services/api_service.dart';

class AuthUser {
  final String id;
  final String name;
  final String phoneNumber;
  final String role;
  final String preferredLanguage;
  final String? email;
  final String? location;

  const AuthUser({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.role,
    required this.preferredLanguage,
    this.email,
    this.location,
  });
}

class AuthRepository {
  final ApiService apiService;
  AuthUser? _currentUser;

  AuthRepository({ApiService? apiService}) : apiService = apiService ?? ApiService();

  AuthUser? get currentUser => _currentUser;

  Future<AuthUser?> login({required String phoneNumber, required String password}) async {
    final result = await apiService.loginWithRole(phoneNumber: phoneNumber, password: password);
    if (result == null) return null;
    _currentUser = AuthUser(
      id: '',
      name: '',
      phoneNumber: phoneNumber,
      role: result,
      preferredLanguage: 'en',
    );
    return _currentUser;
  }

  Future<bool> register({
    required String name,
    required String phoneNumber,
    required String password,
    String? email,
    String role = 'affected',
    String preferredLanguage = 'en',
    String? location,
  }) async {
    final user = await apiService.register(
      name: name,
      phoneNumber: phoneNumber,
      password: password,
      role: role,
      preferredLanguage: preferredLanguage,
    );
    return user != null;
  }

  Future<AuthUser?> getCurrentUser() async => _currentUser;
  Future<void> logout() async { _currentUser = null; apiService.clearToken(); }
}
