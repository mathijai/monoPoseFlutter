import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_token.dart';
import '../constants.dart';

class StorageService {
  Future<void> saveToken(AuthToken token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenStorageKey, token.toJsonString());
  }

  Future<AuthToken?> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(AppConstants.tokenStorageKey);
    if (s == null) return null;
    try {
      return AuthToken.fromJsonString(s);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenStorageKey);
  }
}
