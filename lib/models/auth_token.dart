import 'dart:convert';

class AuthToken {
  final String accessToken;
  final String tokenType;
  final int expiresIn;
  final String scope;
  final String? refreshToken;
  final int? refreshTokenExpiresIn;
  final DateTime receivedAt;

  AuthToken({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    required this.scope,
    this.refreshToken,
    this.refreshTokenExpiresIn,
    DateTime? receivedAt,
  }) : receivedAt = receivedAt ?? DateTime.now();

  bool get isExpired =>
      DateTime.now().difference(receivedAt).inSeconds >= (expiresIn - 300);

  bool get isRefreshTokenExpired {
    if (refreshTokenExpiresIn == null) return true;
    return DateTime.now().difference(receivedAt).inSeconds >=
        (refreshTokenExpiresIn! - 300);
  }

  factory AuthToken.fromJson(Map<String, dynamic> json) {
    return AuthToken(
      accessToken: json['access_token'] as String,
      tokenType: json['token_type'] as String,
      expiresIn: json['expires_in'] as int,
      scope: json['scope'] as String,
      refreshToken: json['refresh_token'] as String?,
      refreshTokenExpiresIn: json['refresh_token_expires_in'] as int?,
      receivedAt: json['received_at'] != null
          ? DateTime.parse(json['received_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'access_token': accessToken,
        'token_type': tokenType,
        'expires_in': expiresIn,
        'scope': scope,
        if (refreshToken != null) 'refresh_token': refreshToken,
        if (refreshTokenExpiresIn != null)
          'refresh_token_expires_in': refreshTokenExpiresIn,
        'received_at': receivedAt.toIso8601String(),
      };

  String toJsonString() => jsonEncode(toJson());

  factory AuthToken.fromJsonString(String s) =>
      AuthToken.fromJson(jsonDecode(s) as Map<String, dynamic>);
}
