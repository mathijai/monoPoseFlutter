import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/board.dart';
import '../models/pin.dart';
import 'auth_service.dart';

class ApiService {
  final AuthService _auth;

  ApiService(this._auth);

  Future<T> _request<T>(
    String path,
    T Function(Map<String, dynamic>) parse, {
    Map<String, String>? query,
  }) async {
    final accessToken = await _auth.validAccessToken();
    final uri = Uri.parse('${AppConstants.baseUrl}$path')
        .replace(queryParameters: query);

    final response = await http.get(uri, headers: {
      'Authorization': 'Bearer $accessToken',
      'Accept': 'application/json',
    });

    if (response.statusCode == 401) {
      final stored = await _auth.loadStoredToken();
      if (stored?.refreshToken == null) {
        throw Exception('401: ${response.body}');
      }
      await _auth.refreshToken();
      final newToken = await _auth.validAccessToken();
      final retryResponse = await http.get(uri, headers: {
        'Authorization': 'Bearer $newToken',
        'Accept': 'application/json',
      });
      return parse(jsonDecode(retryResponse.body) as Map<String, dynamic>);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('API error ${response.statusCode}: ${response.body}');
    }

    return parse(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<List<Board>> getAllBoards() async {
    final boards = <Board>[];
    String? bookmark;

    do {
      final query = <String, String>{'page_size': '100'};
      if (bookmark != null) query['bookmark'] = bookmark;

      final result = await _request<Map<String, dynamic>>(
        '/boards',
        (json) => json,
        query: query,
      );

      final items = (result['items'] as List? ?? [])
          .map((e) => Board.fromJson(e as Map<String, dynamic>))
          .toList();
      boards.addAll(items);
      bookmark = result['bookmark'] as String?;
    } while (bookmark != null);

    return boards;
  }

  Future<List<Pin>> getAllPins(String boardId) async {
    final pins = <Pin>[];
    String? bookmark;

    do {
      final query = <String, String>{'page_size': '100'};
      if (bookmark != null) query['bookmark'] = bookmark;

      final result = await _request<Map<String, dynamic>>(
        '/boards/$boardId/pins',
        (json) => json,
        query: query,
      );

      final items = (result['items'] as List? ?? [])
          .map((e) => Pin.fromJson(e as Map<String, dynamic>))
          .toList();
      pins.addAll(items);
      bookmark = result['bookmark'] as String?;
    } while (bookmark != null);

    return pins;
  }
}
