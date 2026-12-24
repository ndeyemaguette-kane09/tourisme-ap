import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class Session {
  static const _storage = FlutterSecureStorage();
  static const _key = "session";

  static int? userId;
  static String? token;
  static String? refreshToken;
  static String? userName;
  static String? role;

  static bool get isLoggedIn => userId != null && token != null;
  static bool get isAdmin => role == "ADMIN";

  static Map<String, String> get headers => {
        "Content-Type": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      };

  static Future<void> open(Map<String, dynamic> data) async {
    _read(data);
    await _save();
  }

  static Future<bool> restore() async {
    try {
      final saved = await _storage.read(key: _key);
      if (saved == null) return false;
      _read(jsonDecode(saved));
      return isLoggedIn;
    } catch (_) {
      return false;
    }
  }

  static Future<void> rename(String name) async {
    userName = name;
    await _save();
  }

  static Future<void> clear() async {
    userId = null;
    token = null;
    refreshToken = null;
    userName = null;
    role = null;
    try {
      await _storage.delete(key: _key);
    } catch (_) {}
  }

  static void _read(Map<String, dynamic> data) {
    userId = data["userId"];
    token = data["token"];
    refreshToken = data["refreshToken"];
    userName = data["name"];
    role = data["role"];
  }

  static Future<void> _save() async {
    try {
      await _storage.write(
        key: _key,
        value: jsonEncode({
          "userId": userId,
          "token": token,
          "refreshToken": refreshToken,
          "name": userName,
          "role": role,
        }),
      );
    } catch (_) {}
  }
}
