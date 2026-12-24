import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'api_client.dart';
import 'session.dart';

class AuthService {
  static const _offline = "Serveur injoignable, vérifie ta connexion";

  Future<String?> login(String email, String password) {
    return _post("login", {"email": email.trim(), "password": password}, (response) async {
      await Session.open(jsonDecode(utf8.decode(response.bodyBytes)));
    });
  }

  Future<String?> register(String name, String email, String password) {
    return _post("register", {"name": name.trim(), "email": email.trim(), "password": password}, (_) async {});
  }

  Future<String?> _post(
    String path,
    Map<String, String> body,
    Future<void> Function(http.Response response) onSuccess,
  ) async {
    try {
      final response = await api.post(
        Uri.parse("${ApiConfig.baseUrl}/auth/$path"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        await onSuccess(response);
        return null;
      }
      return errorMessage(response, "Une erreur est survenue, réessaie");
    } catch (_) {
      return _offline;
    }
  }
}
