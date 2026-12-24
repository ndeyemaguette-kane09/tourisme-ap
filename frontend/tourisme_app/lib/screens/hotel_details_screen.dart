import 'package:flutter/material.dart';
import '../models/hotel.dart';
import '../widgets/detail_layout.dart';
import '../widgets/kit.dart';
import 'reservation_screen.dart';

class HotelDetailsScreen extends StatelessWidget {
  final Hotel hotel;
  final int userId;
  final String token;
  final String userName;

  const HotelDetailsScreen({
    super.key,
    required this.hotel,
    required this.userId,
    required this.token,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    return DetailLayout(
      type: "hotel",
      id: hotel.id,
      name: hotel.name,
      imageUrl: hotel.imageUrl,
      tags: const ["Hôtel"],
      location: placeLabel([hotel.address, hotel.city]),
      rating: hotel.rating,
      description: hotel.description,
      infos: [
        if (hotel.city.isNotEmpty) DetailInfo("Ville", hotel.city),
      ],
      actionLabel: "Réserver",
      actionNote: "${money(hotel.price)}\nla nuit",
      onAction: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReservationScreen(hotel: hotel, token: token),
        ),
      ),
    );
  }
}
