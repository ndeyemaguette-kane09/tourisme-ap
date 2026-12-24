import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'api_client.dart';
import 'session.dart';

class AccountService {
  static String get _base => ApiConfig.baseUrl;

  static Future<Map<String, dynamic>?> profile(int id) async {
    try {
      final res = await api.get(Uri.parse("$_base/auth/profile/$id"), headers: Session.headers);
      if (res.statusCode != 200) return null;
      return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> update(int id, {required String name, required String email, required String phone}) {
    return _run(
      () => api.put(
        Uri.parse("$_base/auth/profile/$id"),
        headers: Session.headers,
        body: jsonEncode({"name": name, "email": email, "phone": phone}),
      ),
      (_) => Session.rename(name),
    );
  }

  static Future<String?> changePassword(int id, String oldPassword, String newPassword) {
    return _run(
      () => api.put(
        Uri.parse("$_base/auth/change-password/$id"),
        headers: Session.headers,
        body: jsonEncode({"oldPassword": oldPassword, "newPassword": newPassword}),
      ),
      (res) => Session.open(jsonDecode(utf8.decode(res.bodyBytes))),
    );
  }

  static Future<String?> delete(int id) {
    return _run(
      () => api.delete(Uri.parse("$_base/auth/profile/$id"), headers: Session.headers),
      (_) async {},
    );
  }

  static Future<String?> _run(
    Future<http.Response> Function() call,
    Future<void> Function(http.Response res) onSuccess,
  ) async {
    try {
      final res = await call();
      if (res.statusCode != 200) return errorMessage(res, "Action impossible pour le moment");
      await onSuccess(res);
      return null;
    } catch (_) {
      return "Serveur injoignable, vérifie ta connexion";
    }
  }
}
