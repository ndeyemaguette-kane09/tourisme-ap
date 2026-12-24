import 'package:flutter/material.dart';
import '../models/beach.dart';
import '../widgets/detail_layout.dart';
import '../widgets/kit.dart';

class BeachDetailsScreen extends StatelessWidget {
  final Beach beach;

  const BeachDetailsScreen({
    super.key,
    required this.beach,
  });

  @override
  Widget build(BuildContext context) {
    return DetailLayout(
      type: "beach",
      id: beach.id,
      name: beach.name,
      imageUrl: beach.imageUrl,
      tags: const ["Plage"],
      location: placeLabel([beach.address, beach.city]),
      rating: beach.rating,
      description: beach.description,
      infos: [
        if (beach.city.isNotEmpty) DetailInfo("Ville", beach.city),
      ],
    );
  }
}
