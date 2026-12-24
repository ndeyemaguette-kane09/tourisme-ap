import 'dart:convert';
import '../config/api_config.dart';
import 'api_client.dart';
import 'session.dart';

class NotificationService {
  static Uri _uri([String suffix = ""]) =>
      Uri.parse("${ApiConfig.baseUrl}/notifications/user/${Session.userId}$suffix");

  static Future<List<Map<String, dynamic>>> getAll() async {
    final response = await api.get(_uri(), headers: Session.headers);
    if (response.statusCode != 200) throw Exception("Erreur chargement notifications");
    return (jsonDecode(utf8.decode(response.bodyBytes)) as List).cast<Map<String, dynamic>>();
  }

  static Future<int> unreadCount() async {
    try {
      return (await getAll()).where((n) => n["read"] != true).length;
    } catch (_) {
      return 0;
    }
  }

  static Future<void> markAllRead() async {
    try {
      await api.put(_uri("/read"), headers: Session.headers);
    } catch (_) {}
  }
}
