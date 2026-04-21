import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this._authService);

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> checkExistingAuth() async {
    await _authService.seedDevToken();
    final token = await _authService.loadStoredToken();
    _isAuthenticated = token != null && !token.isRefreshTokenExpired;
    notifyListeners();
  }

  Future<void> login() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.authenticate();
      _isAuthenticated = true;
    } catch (e) {
      if (e.toString().contains('cancel') || e.toString().contains('Cancel')) {
        _error = null;
      } else {
        _error = e.toString().replaceFirst('Exception: ', '');
      }
      _isAuthenticated = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authService.clearTokens();
    _isAuthenticated = false;
    _error = null;
    notifyListeners();
  }
}
