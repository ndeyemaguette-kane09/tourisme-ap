import 'package:flutter/material.dart';
import '../services/event_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/kit.dart';
import '../widgets/motion.dart';
import 'place_details_screen.dart';

class EventDate extends StatelessWidget {
  final Map<String, dynamic> event;
  final Color color;

  const EventDate({super.key, required this.event, this.color = AppColors.laterite});

  @override
  Widget build(BuildContext context) {
    final start = EventService.start(event);
    return SizedBox(
      width: 72,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("${start.day}", style: AppTheme.display(size: 52, color: color)),
          Text(EventService.month(start), style: AppTheme.display(size: 20, color: color)),
        ],
      ),
    );
  }
}

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  late Future<List<Map<String, dynamic>>> _future = EventService.getUpcoming();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Calendrier des fêtes")),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SkeletonList(count: 4, itemHeight: 110);
          }
          if (snapshot.hasError) {
            return EmptyState(
              title: "Calendrier indisponible",
              text: "Vérifie ta connexion puis réessaie.",
              action: "Réessayer",
              onAction: () => setState(() => _future = EventService.getUpcoming()),
            );
          }
          final events = snapshot.data!;
          if (events.isEmpty) {
            return const EmptyState(title: "Rien de prévu", text: "Les prochaines dates seront ajoutées ici.");
          }
          int? year;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
            children: [
              const Text(
                "Les fêtes musulmanes suivent la lune : la date exacte n'est fixée qu'à l'observation du croissant.",
                style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.45),
              ),
              for (final e in events) ...[
                if (EventService.start(e).year != year)
                  Padding(
                    padding: const EdgeInsets.only(top: 28, bottom: 10),
                    child: Text("${year = EventService.start(e).year}", style: AppTheme.display(size: 22)),
                  ),
                const Divider(),
                _row(e),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _row(Map<String, dynamic> e) {
    return InkWell(
      onTap: () => _showDetails(e),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EventDate(event: e),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e["name"] ?? "", style: AppTheme.display(size: 24)),
                  const SizedBox(height: 6),
                  Text(
                    "${e["city"] ?? ""}, ${EventService.countdown(e).toLowerCase()}",
                    style: const TextStyle(fontSize: 15),
                  ),
                  if (e["confirmed"] != true)
                    const Text("Date estimée", style: TextStyle(color: AppColors.muted, fontSize: 15)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetails(Map<String, dynamic> e) {
    final place = e["place"] as Map<String, dynamic>?;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.92,
        builder: (ctx, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
          children: [
            Text(e["name"] ?? "", style: AppTheme.display(size: 34)),
            const SizedBox(height: 8),
            Text(
              "${EventService.dateLabel(e)}${e["confirmed"] == true ? "" : " (date estimée)"}",
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
            const SizedBox(height: 18),
            Text(e["description"] ?? "", style: const TextStyle(height: 1.5, fontSize: 16)),
            if ((e["advice"] ?? "").toString().isNotEmpty) ...[
              const SizedBox(height: 26),
              Text("Bon à savoir", style: AppTheme.display(size: 24)),
              const SizedBox(height: 8),
              Text(e["advice"], style: const TextStyle(height: 1.5, fontSize: 16)),
            ],
            if (place != null) ...[
              const SizedBox(height: 26),
              OutlinedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PlaceDetailsScreen(place: place)),
                  );
                },
                child: Text("Voir ${place["name"]}"),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
