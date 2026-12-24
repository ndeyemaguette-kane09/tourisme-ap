import 'dart:convert';
import 'package:flutter/material.dart';
import '../../config/api_config.dart';
import '../../services/api_client.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/kit.dart';
import '../../widgets/motion.dart';
import '../reservation_screen.dart';

class ManageReservationsScreen extends StatefulWidget {
  final String token;
  const ManageReservationsScreen({super.key, required this.token});

  @override
  State<ManageReservationsScreen> createState() => _ManageReservationsScreenState();
}

class _ManageReservationsScreenState extends State<ManageReservationsScreen> {
  List reservations = [];
  bool isLoading = true;
  bool failed = false;
  String filter = "EN_ATTENTE";

  static const labels = {
    "EN_ATTENTE": "En attente",
    "CONFIRMEE": "Confirmées",
    "ANNULEE": "Annulées",
  };

  Map<String, String> get headers => {
        "Content-Type": "application/json",
        "Authorization": "Bearer ${widget.token}",
      };

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => isLoading = true);
    try {
      final response = await api.get(
        Uri.parse("${ApiConfig.baseUrl}/reservations"),
        headers: headers,
      );
      if (response.statusCode != 200) throw Exception();
      if (!mounted) return;
      setState(() {
        failed = false;
        reservations = jsonDecode(utf8.decode(response.bodyBytes));
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        failed = true;
        isLoading = false;
      });
    }
  }

  Future<void> updateStatus(int id, String action) async {
    final response = await api.put(
      Uri.parse("${ApiConfig.baseUrl}/reservations/$id/$action"),
      headers: headers,
    );
    if (!mounted) return;
    if (response.statusCode == 200) {
      load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Action impossible sur cette réservation")),
      );
    }
  }

  String _date(String? value) => (value ?? "").split("-").reversed.join("/");

  @override
  Widget build(BuildContext context) {
    final shown = reservations.where((r) => r["status"] == filter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Réservations")),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextTabs<String>(
            items: [
              for (final e in labels.entries)
                (e.key, "${e.value} (${reservations.where((r) => r["status"] == e.key).length})"),
            ],
            selected: filter,
            onSelect: (v) => setState(() => filter = v),
          ),
          const Divider(),
          Expanded(
            child: isLoading
                ? const SkeletonList(itemHeight: 120)
                : RefreshIndicator(
                    color: AppColors.laterite,
                    onRefresh: load,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                      children: [
                        if (failed)
                          EmptyState(
                            side: 0,
                            title: "Chargement impossible",
                            text: "Vérifie la connexion au serveur.",
                            action: "Réessayer",
                            onAction: load,
                          )
                        else if (shown.isEmpty)
                          const EmptyState(side: 0, title: "Rien ici", text: "Aucune réservation dans cette liste."),
                        for (final r in shown) ...[_tile(r), const Divider()],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _tile(dynamic r) {
    final payment = paymentLabels[r["paymentMethod"]];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(r["hotelName"] ?? "Hôtel #${r["hotelId"]}", style: AppTheme.display(size: 24)),
          const SizedBox(height: 6),
          Text(
            "Du ${_date(r["checkInDate"])} au ${_date(r["checkOutDate"])}, ${plural(r["guests"] ?? 1, "voyageur")}",
            style: const TextStyle(fontSize: 16),
          ),
          Text(
            [
              "Client n° ${r["userId"]}",
              money(r["totalPrice"]),
              if (payment != null) payment,
            ].join(", "),
            style: const TextStyle(fontSize: 15, color: AppColors.muted),
          ),
          if (filter == "EN_ATTENTE") ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(onPressed: () => updateStatus(r["id"], "cancel"), child: const Text("Refuser")),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(minimumSize: const Size(0, 50)),
                    onPressed: () => updateStatus(r["id"], "confirm"),
                    child: const Text("Confirmer"),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
