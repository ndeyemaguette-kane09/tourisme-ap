import 'dart:convert';
import '../models/hotel.dart';
import '../config/api_config.dart';
import 'api_client.dart';

class HotelService {
  final String baseUrl = ApiConfig.baseUrl;

  Future<List<Hotel>> getHotels(String token) async {
    
    final response = await api.get(
      Uri.parse("$baseUrl/hotels"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      
    );

    if (response.statusCode == 200) {
      List data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((e) => Hotel.fromJson(e)).toList();
    } else {
      throw Exception("Erreur chargement hôtels");
    }
  }

  Future<void> deleteHotel(int id, String token) async {
  await api.delete(
    Uri.parse("$baseUrl/hotels/$id"),
    headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    },
  );
}

  Future<void> addHotel(Map<String, dynamic> hotel, String token) async {
    final response = await api.post(
      Uri.parse("$baseUrl/hotels"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode(hotel),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("Erreur ajout hôtel");
    }
  }

  Future<void> updateHotel(int id, Map<String, dynamic> hotel, String token) async {
  final response = await api.put(
    Uri.parse("$baseUrl/hotels/$id"),
    headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    },
    body: jsonEncode(hotel),
  );

  if (response.statusCode != 200 && response.statusCode != 204) {
    throw Exception("Erreur mise à jour hôtel");
  }
}

  

  
}