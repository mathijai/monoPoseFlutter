import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/auth_token.dart';
import 'storage_service.dart';

class AuthService {
  final StorageService _storage;

  AuthService(this._storage);

  // PKCE helpers
  String _generateCodeVerifier() {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
    final rng = Random.secure();
    return List.generate(64, (_) => chars[rng.nextInt(chars.length)]).join();
  }

  String _generateCodeChallenge(String verifier) {
    final bytes = utf8.encode(verifier);
    final digest = sha256.convert(bytes);
    return base64Url
        .encode(digest.bytes)
        .replaceAll('=', '')
        .replaceAll('+', '-')
        .replaceAll('/', '_');
  }

  Future<AuthToken> authenticate() async {
    final codeVerifier = _generateCodeVerifier();
    final codeChallenge = _generateCodeChallenge(codeVerifier);
    final state = _generateState();

    final uri = Uri.parse(AppConstants.authorizeUrl).replace(
      queryParameters: {
        'client_id': AppConstants.pinterestClientId,
        'redirect_uri': AppConstants.redirectUri,
        'response_type': 'code',
        'scope': AppConstants.scopes,
        'state': state,
        'code_challenge': codeChallenge,
        'code_challenge_method': 'S256',
      },
    );

    final result = await FlutterWebAuth2.authenticate(
      url: uri.toString(),
      callbackUrlScheme: AppConstants.callbackScheme,
    );

    final callbackUri = Uri.parse(result);
    final returnedState = callbackUri.queryParameters['state'];
    if (returnedState != state) throw Exception('OAuth state mismatch');

    final code = callbackUri.queryParameters['code'];
    if (code == null) throw Exception('No authorization code received');

    final token = await _exchangeCodeForToken(code, codeVerifier);
    await _storage.saveToken(token);
    return token;
  }

  Future<AuthToken> refreshToken() async {
    final stored = await _storage.loadToken();
    if (stored?.refreshToken == null) throw Exception('No refresh token');

    final response = await http.post(
      Uri.parse(AppConstants.tokenUrl),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Authorization': _basicAuthHeader(),
      },
      body: {
        'grant_type': 'refresh_token',
        'refresh_token': stored!.refreshToken!,
        'scope': AppConstants.scopes,
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Token refresh failed: ${response.body}');
    }

    final token = AuthToken.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>);
    await _storage.saveToken(token);
    return token;
  }

  Future<String> validAccessToken() async {
    var token = await _storage.loadToken();
    if (token == null) throw Exception('Not authenticated');
    if (token.isExpired && token.refreshToken != null) {
      token = await refreshToken();
    }
    return token.accessToken;
  }

  Future<AuthToken?> loadStoredToken() => _storage.loadToken();

  Future<void> clearTokens() => _storage.clearToken();

  Future<void> seedDevToken() async {
    if (AppConstants.devAccessToken.isEmpty) return;
    await _storage.saveToken(AuthToken(
      accessToken: AppConstants.devAccessToken,
      tokenType: 'bearer',
      expiresIn: 31536000,
      scope: AppConstants.scopes,
      refreshTokenExpiresIn: 31536000,
    ));
  }

  Future<AuthToken> _exchangeCodeForToken(
      String code, String codeVerifier) async {
    final response = await http.post(
      Uri.parse(AppConstants.tokenUrl),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Authorization': _basicAuthHeader(),
      },
      body: {
        'grant_type': 'authorization_code',
        'code': code,
        'redirect_uri': AppConstants.redirectUri,
        'code_verifier': codeVerifier,
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Token exchange failed: ${response.body}');
    }

    return AuthToken.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>);
  }

  String _basicAuthHeader() {
    final credentials =
        '${AppConstants.pinterestClientId}:${AppConstants.pinterestClientSecret}';
    return 'Basic ${base64.encode(utf8.encode(credentials))}';
  }

  String _generateState() {
    final rng = Random.secure();
    return List.generate(16, (_) => rng.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
  }
}
