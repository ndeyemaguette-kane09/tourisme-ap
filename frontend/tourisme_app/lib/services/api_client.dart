import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'session.dart';

final api = ApiClient();

class ApiClient extends http.BaseClient {
  ApiClient([http.Client? inner]) : _inner = inner ?? http.Client();

  static const _timeout = Duration(seconds: 15);

  final http.Client _inner;
  Future<bool>? _refreshing;
  void Function()? onSessionExpired;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final secured = request.headers.containsKey("Authorization") && Session.token != null;
    if (!secured || request is! http.Request) return _inner.send(request).timeout(_timeout);

    final sent = Session.token;
    request.headers["Authorization"] = "Bearer $sent";
    final response = await _inner.send(request).timeout(_timeout);
    if (response.statusCode != 401) return response;

    if (Session.token == sent && !await _refresh()) return response;
    await response.stream.drain<void>();
    return _inner.send(_copy(request)).timeout(_timeout);
  }

  Future<bool> _refresh() => _refreshing ??= _askNewToken().whenComplete(() => _refreshing = null);

  Future<bool> _askNewToken() async {
    final response = await _inner
        .post(
          Uri.parse("${ApiConfig.baseUrl}/auth/refresh"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({"refreshToken": Session.refreshToken ?? ""}),
        )
        .timeout(_timeout);
    if (response.statusCode == 200) {
      await Session.open(jsonDecode(utf8.decode(response.bodyBytes)));
      return true;
    }
    if (response.statusCode == 401) {
      await Session.clear();
      onSessionExpired?.call();
    }
    return false;
  }

  http.Request _copy(http.Request old) {
    return http.Request(old.method, old.url)
      ..headers.addAll(old.headers)
      ..headers["Authorization"] = "Bearer ${Session.token}"
      ..bodyBytes = old.bodyBytes;
  }
}

String errorMessage(http.Response response, String fallback) {
  try {
    final message = jsonDecode(utf8.decode(response.bodyBytes))["message"];
    return message is String && message.isNotEmpty ? message : fallback;
  } catch (_) {
    return fallback;
  }
}
