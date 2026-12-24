import 'dart:convert';
import '../config/api_config.dart';
import 'api_client.dart';

class ReservationService {
  final String baseUrl = ApiConfig.baseUrl;

  Map<String, String> _headers(String token) => {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      };

  Future<List<dynamic>> getUserReservations(int userId, String token) async {
    final response = await api.get(
      Uri.parse("$baseUrl/reservations/user/$userId"),
      headers: _headers(token),
    );

    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception("Erreur chargement réservations");
    }
  }

  Future<void> createReservation(
    int hotelId,
    DateTime checkInDate,
    DateTime checkOutDate,
    int guests,
    String paymentMethod,
    String token,
  ) async {
    final response = await api.post(
      Uri.parse("$baseUrl/reservations"),
      headers: _headers(token),
      body: jsonEncode({
        "hotelId": hotelId,
        "checkInDate": checkInDate.toIso8601String().split('T')[0],  // "2026-04-10"
        "checkOutDate": checkOutDate.toIso8601String().split('T')[0],
        "guests": guests,
        "paymentMethod": paymentMethod,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(errorMessage(response, "Erreur lors de la réservation"));
    }
  }

  Future<void> cancelReservation(int id, String token) async {
    final response = await api.put(
      Uri.parse("$baseUrl/reservations/$id/cancel"),
      headers: _headers(token),
    );

    if (response.statusCode != 200) {
      throw Exception(errorMessage(response, "Annulation impossible"));
    }
  }
}
