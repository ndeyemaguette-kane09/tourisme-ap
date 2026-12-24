import 'package:flutter/material.dart';
import '../services/discover_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/item_navigation.dart';
import '../widgets/kit.dart';
import '../widgets/motion.dart';
import '../widgets/net_image.dart';

class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key});

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  int days = 3;
  String start = "Dakar";
  final Set<String> selected = {"HISTORIQUE", "NATURE"};

  final _scroll = ScrollController();
  final _planKey = GlobalKey();
  bool isLoading = false;
  int askedDays = 0;
  Map<String, dynamic>? result;

  static const interests = {
    "HISTORIQUE": "Histoire",
    "CULTUREL": "Culture",
    "RELIGIEUX": "Religion",
    "NATURE": "Nature",
    "BALNEAIRE": "Plage",
    "AVENTURE": "Aventure",
    "MODERNE": "Ville",
  };

  static const starts = ["Dakar", "Saint-Louis", "Mbour", "Ziguinchor", "Touba"];

  Future<void> generate() async {
    setState(() => isLoading = true);
    try {
      final data = await DiscoverService.itinerary(
        days: days,
        categories: selected.toList(),
        start: start,
      );
      if (!mounted) return;
      setState(() {
        result = data;
        askedDays = days;
        isLoading = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = _planKey.currentContext;
        if (target != null) {
          Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic);
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Impossible de tracer le circuit, vérifie ta connexion")),
      );
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 128),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Ton circuit", style: AppTheme.display(size: 42)),
              const SizedBox(height: 26),
              _label("Combien de jours ?"),
              _daysPicker(),
              const SizedBox(height: 26),
              _label("Qu'est-ce qui t'attire ?"),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in interests.entries)
                    FilterChip(
                      label: Text(e.value),
                      selected: selected.contains(e.key),
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: selected.contains(e.key) ? Colors.white : AppColors.ink,
                      ),
                      onSelected: (on) => setState(() => on ? selected.add(e.key) : selected.remove(e.key)),
                    ),
                ],
              ),
              const SizedBox(height: 26),
              _label("Tu pars d'où ?"),
              DropdownButtonFormField<String>(
                value: start,
                items: starts.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => start = v ?? "Dakar"),
              ),
              const SizedBox(height: 26),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : generate,
                  child: Text(isLoading ? "On trace la route…" : result == null ? "Tracer le circuit" : "Refaire le circuit"),
                ),
              ),
              if (result != null) ...[
                SizedBox(key: _planKey, height: 36),
                ..._plan(result!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 17)),
    );
  }

  Widget _daysPicker() {
    return Container(
      height: 58,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.field,
        borderRadius: AppTheme.corners,
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          for (var d = 1; d <= 7; d++)
            Expanded(
              child: Semantics(
                button: true,
                selected: d == days,
                label: plural(d, "jour"),
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => days = d),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    alignment: Alignment.center,
                    color: d == days ? AppColors.ocean : AppColors.field,
                    child: Text("$d", style: AppTheme.display(size: 26, color: d == days ? Colors.white : AppColors.ink)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _plan(Map<String, dynamic> data) {
    final List planDays = data["days"] ?? [];
    if (planDays.isEmpty) {
      return const [
        EmptyState(
          side: 0,
          title: "Pas de circuit possible",
          text: "Aucun lieu ne colle à ces envies depuis cette ville. Ajoute un jour ou un centre d'intérêt.",
        ),
      ];
    }

    return [
      Text((data["cities"] as List).join(", puis "), style: AppTheme.display(size: 32)),
      const SizedBox(height: 8),
      Text(
        "${plural(planDays.length, "jour")}, ${data["totalKm"]} km de route",
        style: const TextStyle(color: AppColors.muted, fontSize: 16),
      ),
      if (planDays.length < askedDays) ...[
        const SizedBox(height: 10),
        Text(
          "Avec ces envies, ${plural(planDays.length, "jour")} ${planDays.length > 1 ? "suffisent" : "suffit"}. Ajoute un centre d'intérêt pour remplir les autres.",
          style: const TextStyle(fontSize: 16, height: 1.4),
        ),
      ],
      const SizedBox(height: 24),
      for (var i = 0; i < planDays.length; i++)
        FadeSlideIn(index: i, child: _day(Map<String, dynamic>.from(planDays[i]), i == planDays.length - 1)),
    ];
  }

  Widget _day(Map<String, dynamic> day, bool last) {
    final List places = day["places"] ?? [];
    final num drive = day["driveHours"] ?? 0;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 44,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("${day["day"]}", style: AppTheme.display(size: 48, color: AppColors.laterite)),
                const SizedBox(height: 6),
                if (!last) const Expanded(child: CustomPaint(size: Size(24, double.infinity), painter: _RoadPainter())),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 6, bottom: last ? 0 : 34),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text((day["cities"] as List? ?? []).join(" et "), style: AppTheme.display(size: 28)),
                  if (drive >= 1)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        "${_hours(drive)} de route, ${day["travelKm"]} km",
                        style: const TextStyle(color: AppColors.muted, fontSize: 15),
                      ),
                    ),
                  const SizedBox(height: 14),
                  for (final p in places) _stop(Map<String, dynamic>.from(p)),
                  if (day["restaurant"] != null) _line("Manger", Map<String, dynamic>.from(day["restaurant"])),
                  if (day["hotel"] != null) _line("Dormir", Map<String, dynamic>.from(day["hotel"])),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stop(Map<String, dynamic> place) {
    final duration = place["visitDuration"];
    return InkWell(
      onTap: () => openItem(context, place),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          children: [
            NetImage(url: place["imageUrl"], seed: place["name"], width: 72, height: 72, radius: AppTheme.corners),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place["name"] ?? "", style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  if (duration is num)
                    Text("${_hours(duration)} sur place", style: const TextStyle(color: AppColors.muted, fontSize: 15)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(String label, Map<String, dynamic> item) {
    return InkWell(
      onTap: () => openItem(context, item),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(width: 72, child: Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 15))),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                item["name"] ?? "",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _hours(num value) {
    final minutes = ((value % 1) * 60).round();
    final hours = value.floor();
    if (hours == 0) return "$minutes min";
    return minutes == 0 ? "$hours h" : "$hours h ${minutes.toString().padLeft(2, "0")}";
  }
}

class _RoadPainter extends CustomPainter {
  const _RoadPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.laterite
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var y = 4.0; y < size.height - 8; y += 14) {
      canvas.drawLine(Offset(11, y), Offset(11, y + 6), paint);
    }
  }

  @override
  bool shouldRepaint(_RoadPainter old) => false;
}
