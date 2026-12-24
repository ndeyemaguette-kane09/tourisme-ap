import 'package:flutter/material.dart';
import '../services/reservation_service.dart';
import '../widgets/motion.dart';
import '../widgets/kit.dart';
import 'reservation_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class MyReservationsScreen extends StatefulWidget {
  final int userId;
  final String token;

  const MyReservationsScreen({
    super.key,
    required this.userId,
    required this.token,
  });

  @override
  State<MyReservationsScreen> createState() => _MyReservationsScreenState();
}

class _MyReservationsScreenState extends State<MyReservationsScreen> {
  List reservations = [];
  bool isLoading = true;
  bool failed = false;

  final ReservationService reservationService = ReservationService();

  static const _statusLabels = {
    "EN_ATTENTE": "En attente",
    "CONFIRMEE": "Confirmée",
    "ANNULEE": "Annulée",
    "TERMINEE": "Terminée",
  };

  static const _statusColors = {
    "EN_ATTENTE": AppColors.laterite,
    "CONFIRMEE": AppColors.sage,
    "ANNULEE": AppColors.muted,
    "TERMINEE": AppColors.ink,
  };

  @override
  void initState() {
    super.initState();
    loadReservations();
  }

  Future<void> loadReservations() async {
    try {
      final data = await reservationService.getUserReservations(
        widget.userId,
        widget.token,
      );

      if (!mounted) return;
      setState(() {
        reservations = data;
        failed = false;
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

  Future<void> cancel(Map reservation) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Annuler la réservation ?"),
        content: Text("Séjour à ${reservation['hotelName'] ?? 'cet hôtel'}"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Non"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Oui, annuler"),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await reservationService.cancelReservation(reservation['id'], widget.token);
      await loadReservations();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst("Exception: ", ""))),
      );
    }
  }

  String formatDate(String? date) {
    if (date == null) return "-";
    final parts = date.split("-");
    if (parts.length != 3) return date;
    return "${parts[2]}/${parts[1]}/${parts[0]}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mes réservations")),
      body: isLoading
          ? const SkeletonList(itemHeight: 150)
          : RefreshIndicator(
              color: AppColors.laterite,
              onRefresh: loadReservations,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  if (failed)
                    EmptyState(
                      side: 0,
                      title: "Chargement impossible",
                      text: "Vérifie ta connexion puis réessaie.",
                      action: "Réessayer",
                      onAction: loadReservations,
                    )
                  else if (reservations.isEmpty)
                    const EmptyState(
                      side: 0,
                      title: "Aucun séjour prévu",
                      text: "Choisis un hôtel et tes dates, ta demande apparaîtra ici.",
                    ),
                  for (final r in reservations) _ticket(r),
                ],
              ),
            ),
    );
  }

  Widget _ticket(Map r) {
    final status = r['status'] ?? "EN_ATTENTE";
    final color = _statusColors[status] ?? AppColors.ink;
    final canCancel = status == "EN_ATTENTE" || status == "CONFIRMEE";
    final payment = paymentLabels[r['paymentMethod']];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: AppColors.field, borderRadius: AppTheme.corners),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _statusLabels[status] ?? status,
                      style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    const SizedBox(height: 6),
                    Text(r['hotelName'] ?? "Hôtel #${r['hotelId']}", style: AppTheme.display(size: 26)),
                    const SizedBox(height: 10),
                    Text(
                      "Du ${formatDate(r['checkInDate'])} au ${formatDate(r['checkOutDate'])}",
                      style: const TextStyle(fontSize: 16),
                    ),
                    Text(
                      [plural(r['guests'] ?? 1, "voyageur"), if (payment != null) payment].join(", "),
                      style: const TextStyle(fontSize: 15, color: AppColors.muted),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: Text(money(r['totalPrice']), style: AppTheme.display(size: 22))),
                        if (canCancel)
                          TextButton(
                            style: TextButton.styleFrom(foregroundColor: AppColors.laterite),
                            onPressed: () => cancel(r),
                            child: const Text("Annuler"),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Container(width: 8, color: color),
          ],
        ),
      ),
    );
  }
}
