import 'package:flutter/foundation.dart';
import '../../repositories/auth_repository.dart';
import '../../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;
  AuthProvider({ApiService? apiService}) : _authRepository = AuthRepository(apiService: apiService);

  AuthUser? _currentUser;
  String? _errorMessage;
  AuthUser? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;
  ApiService get apiService => _authRepository.apiService;

  Future<bool> register({required String name, required String email, String? phoneNumber, required String password, required String role, required String location}) async {
    _errorMessage = null;
    final phone = phoneNumber ?? email;
    final backendRole = role.toLowerCase().replaceAll(' ', '_') == 'affected_person' ? 'affected' : role.toLowerCase();
    final ok = await _authRepository.register(name: name, phoneNumber: phone, password: password, role: backendRole, location: location);
    if (!ok) _errorMessage = 'Unable to create account. Phone number may already exist.';
    notifyListeners();
    return ok;
  }

  Future<AuthUser?> login({required String email, required String password}) async {
    _errorMessage = null;
    final user = await _authRepository.login(phoneNumber: email, password: password);
    if (user == null) {
      _currentUser = null;
      _errorMessage = 'Invalid phone number or password.';
    } else {
      _currentUser = user;
    }
    notifyListeners();
    return user;
  }

  Future<bool> checkLogin() async => false;
  Future<bool> emailExists(String email) async => false;
  Future<bool> resetPassword({required String email, required String newPassword}) async {
    _errorMessage = 'Password reset is not available on the current backend.';
    notifyListeners();
    return false;
  }
  void logout() { _authRepository.logout(); _currentUser = null; _errorMessage = null; notifyListeners(); }
  void clearError() { _errorMessage = null; notifyListeners(); }
}
