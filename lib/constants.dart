import 'secrets.dart';

class AppConstants {
  static const String pinterestClientId = '1563719';
  static String get pinterestClientSecret => AppSecrets.pinterestClientSecret;
  static String get devAccessToken => AppSecrets.devAccessToken;
  static const String redirectUri = 'monopose://oauth-callback';
  static const String callbackScheme = 'monopose';
  static const String authorizeUrl = 'https://www.pinterest.com/oauth/';
  static const String tokenUrl = 'https://api.pinterest.com/v5/oauth/token';
  static const String baseUrl = 'https://api.pinterest.com/v5';
  static const String scopes = 'boards:read,pins:read,user_accounts:read';

  static const String tokenStorageKey = 'pinterest_token_data';

  // Colors
  static const int chromeBlack = 0xFF0A0A0A;
  static const int chromeDark = 0xFF1C1C1C;
  static const int filmWhite = 0xFFF2EFE9;
  static const int rangefinderGray = 0xFF8A8A8A;
  static const int leicaRed = 0xFFE8002D;
}
