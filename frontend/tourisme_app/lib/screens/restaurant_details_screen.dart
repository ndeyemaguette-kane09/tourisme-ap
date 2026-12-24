import 'package:flutter/material.dart';
import '../models/restaurant.dart';
import '../widgets/detail_layout.dart';
import '../widgets/kit.dart';

class RestaurantDetailsScreen extends StatelessWidget {
  final Restaurant restaurant;

  const RestaurantDetailsScreen({
    super.key,
    required this.restaurant,
  });

  @override
  Widget build(BuildContext context) {
    return DetailLayout(
      type: "restaurant",
      id: restaurant.id,
      name: restaurant.name,
      imageUrl: restaurant.imageUrl,
      tags: const ["Restaurant"],
      location: placeLabel([restaurant.address, restaurant.city]),
      rating: restaurant.rating,
      description: restaurant.description,
      infos: [
        if (restaurant.city.isNotEmpty) DetailInfo("Ville", restaurant.city),
      ],
    );
  }
}
