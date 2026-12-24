import 'dart:convert';
import 'package:flutter/material.dart';
import '../../config/api_config.dart';
import '../../services/api_client.dart';
import '../../services/beach_service.dart';
import '../../services/event_service.dart';
import '../../services/hotel_service.dart';
import '../../services/place_service.dart';
import '../../services/restaurant_service.dart';
import '../../services/session.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/kit.dart';
import '../login_screen.dart';
import 'manage_beaches_screen.dart';
import 'manage_events_screen.dart';
import 'manage_hotels_screen.dart';
import 'manage_places_screen.dart';
import 'manage_reservations_screen.dart';
import 'manage_restaurants_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final String token;
  const AdminDashboardScreen({super.key, required this.token});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final Map<String, int?> counts = {};
  int? pending;

  @override
  void initState() {
    super.initState();
    loadCounts();
  }

  Future<int?> _count(Future<List> Function() load) async {
    try {
      return (await load()).length;
    } catch (_) {
      return null;
    }
  }

  Future<void> loadCounts() async {
    final token = widget.token;
    final results = await Future.wait([
      _count(() => PlaceService().getPlaces(token)),
      _count(() => HotelService().getHotels(token)),
      _count(() => RestaurantService().getRestaurants(token)),
      _count(() => BeachService().getBeaches(token)),
      _count(() => EventService.getUpcoming()),
    ]);

    int? waiting;
    try {
      final response = await api.get(
        Uri.parse("${ApiConfig.baseUrl}/reservations"),
        headers: {"Authorization": "Bearer $token"},
      );
      if (response.statusCode == 200) {
        final List all = jsonDecode(utf8.decode(response.bodyBytes));
        waiting = all.where((r) => r["status"] == "EN_ATTENTE").length;
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      counts["places"] = results[0];
      counts["hotels"] = results[1];
      counts["restaurants"] = results[2];
      counts["beaches"] = results[3];
      counts["events"] = results[4];
      pending = waiting;
    });
  }

  Future<void> open(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    loadCounts();
  }

  Future<void> logout() async {
    await Session.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final token = widget.token;
    final n = pending ?? 0;
    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.laterite,
        onRefresh: loadCounts,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              color: AppColors.ocean,
              padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 12, 8, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text("Cap Teranga, administration", style: TextStyle(color: Colors.white, fontSize: 16)),
                      ),
                      IconButton(
                        tooltip: "Déconnexion",
                        onPressed: logout,
                        icon: const Icon(Icons.logout_rounded, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    pending == null
                        ? "Réservations"
                        : n == 0
                            ? "Aucune demande en attente"
                            : "${plural(n, "demande")} en attente",
                    style: AppTheme.display(size: 38, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.ochre,
                      foregroundColor: AppColors.ink,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    onPressed: () => open(ManageReservationsScreen(token: token)),
                    child: const Text("Voir les réservations"),
                  ),
                ],
              ),
            ),
            const Frieze(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Catalogue", style: AppTheme.display(size: 28)),
                  const SizedBox(height: 12),
                  _row("Sites", counts["places"], ManagePlacesScreen(token: token)),
                  _row("Hôtels", counts["hotels"], ManageHotelsScreen(token: token)),
                  _row("Restaurants", counts["restaurants"], ManageRestaurantsScreen(token: token)),
                  _row("Plages", counts["beaches"], ManageBeachesScreen(token: token)),
                  _row("Fêtes à venir", counts["events"], ManageEventsScreen(token: token)),
                  const Divider(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, int? count, Widget screen) {
    return InkWell(
      onTap: () => open(screen),
      child: Column(
        children: [
          const Divider(),
          SizedBox(
            height: 64,
            child: Row(
              children: [
                Expanded(child: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500))),
                Text(count?.toString() ?? "", style: AppTheme.display(size: 26)),
                const SizedBox(width: 6),
                const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
