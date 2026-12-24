import 'dart:convert';
import '../models/beach.dart';

import '../config/api_config.dart';
import 'api_client.dart';


class BeachService {
  final String baseUrl = ApiConfig.baseUrl;

  Future<List<Beach>> getBeaches(String token) async {
  final response = await api.get(
    Uri.parse("$baseUrl/beaches"),
    headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    },
  );

  List data = jsonDecode(response.body);
  return data.map((e) => Beach.fromJson(e)).toList();
}

Future<void> deleteBeach(int id, String token) async {
  final response = await api.delete(
    Uri.parse("$baseUrl/beaches/$id"),
    headers: {
      "Authorization": "Bearer $token",
    },
  );

  if (response.statusCode != 200 && response.statusCode != 204) {
    throw Exception("Erreur suppression plage");
  }
}

Future<void> updateBeach(int id, Map<String, dynamic> beach, String token) async {
  final response = await api.put(
    Uri.parse("$baseUrl/beaches/$id"),
    headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    },
    body: jsonEncode(beach),
  );

  if (response.statusCode != 200 && response.statusCode != 204) {
    throw Exception("Erreur mise à jour plage");
  }
}
}