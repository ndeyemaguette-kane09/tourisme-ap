import 'package:flutter/material.dart';
import '../widgets/detail_layout.dart';
import '../widgets/kit.dart';

class PlaceDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> place;

  const PlaceDetailsScreen({super.key, required this.place});

  String _label(dynamic category) {
    if (category == null) return "";
    final c = category is Map ? category["name"].toString() : category.toString();
    return c.isEmpty ? "" : c[0] + c.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final duration = place["visitDuration"];
    final price = place["entryPrice"];
    final location = placeLabel([place["address"], place["city"], place["region"]]);

    return DetailLayout(
      type: "place",
      id: place["id"],
      name: place["name"] ?? "",
      imageUrl: place["imageUrl"],
      tags: [
        _label(place["category"]),
        if (place["subType"] != null) place["subType"].toString(),
      ].where((t) => t.isNotEmpty).toList(),
      location: location,
      rating: ((place["rating"] ?? 0) as num).toDouble(),
      description: place["description"],
      sections: [
        DetailSection("Histoire", place["history"] ?? ""),
        DetailSection("Bon à savoir", place["tips"] ?? ""),
      ],
      infos: [
        if (duration is num)
          DetailInfo("Visite", "${duration % 1 == 0 ? duration.toInt() : decimal(duration)} h environ"),
        if (price is num) DetailInfo("Entrée", price == 0 ? "Libre" : money(price)),
      ],
    );
  }
}
