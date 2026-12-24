import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';
import '../widgets/kit.dart';
import '../widgets/motion.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<Map<String, dynamic>>> _future = _load();

  Future<List<Map<String, dynamic>>> _load() async {
    final items = await NotificationService.getAll();
    if (items.any((n) => n["read"] != true)) NotificationService.markAllRead();
    return items;
  }

  String _when(String? value) {
    final date = DateTime.tryParse(value ?? "");
    if (date == null) return "";
    final now = DateTime.now();
    final days = DateTime(now.year, now.month, now.day).difference(DateTime(date.year, date.month, date.day)).inDays;
    String two(int n) => n.toString().padLeft(2, "0");
    final hour = "${two(date.hour)} h ${two(date.minute)}";
    if (days <= 0) return "Aujourd'hui, $hour";
    if (days == 1) return "Hier, $hour";
    return "${two(date.day)}/${two(date.month)}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notifications")),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) return const SkeletonList(itemHeight: 72);
          if (snapshot.hasError) {
            return EmptyState(
              title: "Chargement impossible",
              text: "Vérifie ta connexion puis réessaie.",
              action: "Réessayer",
              onAction: () => setState(() => _future = _load()),
            );
          }
          final items = snapshot.data!;
          if (items.isEmpty) {
            return const EmptyState(
              title: "Rien de neuf",
              text: "Les réponses à tes demandes de réservation arriveront ici.",
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, i) {
              final n = items[i];
              final unread = n["read"] != true;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n["message"] ?? "",
                      style: TextStyle(fontSize: 16, height: 1.4, fontWeight: unread ? FontWeight.w700 : FontWeight.w400),
                    ),
                    const SizedBox(height: 4),
                    Text(_when(n["createdAt"]), style: const TextStyle(color: AppColors.muted, fontSize: 14)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
