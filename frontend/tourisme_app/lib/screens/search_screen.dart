import 'dart:async';
import 'package:flutter/material.dart';
import '../services/discover_service.dart';
import '../widgets/motion.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/kit.dart';
import '../widgets/net_image.dart';
import '../widgets/item_navigation.dart';

class SearchScreen extends StatefulWidget {
  final bool browse;

  const SearchScreen({super.key, this.browse = false});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final queryController = TextEditingController();
  Timer? _debounce;

  List<Map<String, dynamic>> results = [];
  bool isLoading = true;

  String? type;
  String? category;
  String? city;
  double minRating = 0;

  bool failed = false;

  static const cities = ["Dakar", "Saint-Louis", "Mbour", "Touba", "Ziguinchor", "Kaolack", "Thiès", "Fatick"];
  static const types = <(String?, String)>[
    (null, "Tout"),
    ("place", "Sites"),
    ("beach", "Plages"),
    ("hotel", "Hôtels"),
    ("restaurant", "Restaurants"),
  ];
  static const categories = {
    "HISTORIQUE": "Histoire",
    "CULTUREL": "Culture",
    "RELIGIEUX": "Spiritualité",
    "NATURE": "Nature",
    "BALNEAIRE": "Bord de mer",
    "AVENTURE": "Aventure",
    "GASTRONOMIQUE": "Bonne table",
    "MODERNE": "Moderne",
  };

  @override
  void initState() {
    super.initState();
    _search();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    queryController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    setState(() => isLoading = true);
    try {
      final data = await DiscoverService.search(
        query: queryController.text,
        type: type,
        city: city,
        category: category,
        minRating: minRating > 0 ? minRating : null,
      );
      if (!mounted) return;
      setState(() {
        results = data;
        failed = false;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        results = [];
        failed = true;
        isLoading = false;
      });
    }
  }

  void _onQueryChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _search);
  }

  Widget _options(Map<String, String> values, String? current, ValueChanged<String?> onChanged) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final e in values.entries)
          ChoiceChip(
            label: Text(e.value),
            selected: current == e.key,
            labelStyle: TextStyle(fontWeight: FontWeight.w600, color: current == e.key ? Colors.white : AppColors.ink),
            onSelected: (on) => onChanged(on ? e.key : null),
          ),
      ],
    );
  }

  Future<void> _openFilters() async {
    const label = TextStyle(fontWeight: FontWeight.w600, fontSize: 17);
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text("Filtrer", style: AppTheme.display(size: 32))),
                    TextButton(
                      onPressed: () => setSheetState(() {
                        city = null;
                        category = null;
                        minRating = 0;
                      }),
                      child: const Text("Tout effacer"),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Text("Envie de", style: label),
                const SizedBox(height: 10),
                _options(categories, category, (v) => setSheetState(() => category = v)),
                const SizedBox(height: 22),
                const Text("Ville", style: label),
                const SizedBox(height: 10),
                _options({for (final c in cities) c: c}, city, (v) => setSheetState(() => city = v)),
                const SizedBox(height: 22),
                Text(minRating == 0 ? "Toutes les notes" : "Note d'au moins ${decimal(minRating)}", style: label),
                Slider(
                  value: minRating,
                  max: 5,
                  divisions: 10,
                  onChanged: (v) => setSheetState(() => minRating = v),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text("Voir les lieux")),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (mounted) _search();
  }

  @override
  Widget build(BuildContext context) {
    final activeFilters = (city != null ? 1 : 0) + (category != null ? 1 : 0) + (minRating > 0 ? 1 : 0);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        toolbarHeight: 68,
        title: TextField(
          controller: queryController,
          autofocus: !widget.browse,
          onChanged: _onQueryChanged,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: "Gorée, une mosquée, une plage…",
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
        actions: [
          IconButton(
            tooltip: "Filtrer",
            onPressed: _openFilters,
            icon: Badge(
              isLabelVisible: activeFilters > 0,
              backgroundColor: AppColors.laterite,
              label: Text("$activeFilters"),
              child: const Icon(Icons.tune_rounded),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextTabs<String?>(
            items: types,
            selected: type,
            onSelect: (value) {
              setState(() => type = value);
              _search();
            },
          ),
          const Divider(),
          Expanded(child: _results()),
        ],
      ),
    );
  }

  Widget _results() {
    if (isLoading && results.isEmpty) return const SkeletonList(itemHeight: 88);
    if (results.isEmpty) {
      return ListView(
        children: [
          failed
              ? EmptyState(
                  title: "Recherche impossible",
                  text: "Vérifie ta connexion puis réessaie.",
                  action: "Réessayer",
                  onAction: _search,
                )
              : const EmptyState(title: "Aucun lieu trouvé", text: "Essaie un autre mot ou retire un filtre."),
        ],
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      itemCount: results.length + 1,
      separatorBuilder: (_, i) => i == 0 ? const SizedBox.shrink() : const Divider(),
      itemBuilder: (context, i) => i == 0
          ? Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 4),
              child: Text(
                results.length == 1 ? "1 lieu" : "${results.length} lieux",
                style: const TextStyle(color: AppColors.muted, fontSize: 15),
              ),
            )
          : _resultTile(results[i - 1]),
    );
  }

  Widget _resultTile(Map<String, dynamic> item) {
    final kind = item["subType"] ?? typeLabels[item["type"]] ?? "";
    return InkWell(
      onTap: () => openItem(context, item),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NetImage(
              url: item["imageUrl"],
              seed: item["name"],
              icon: typeIcons[item["type"]] ?? Icons.place_rounded,
              width: 96,
              height: 96,
              radius: AppTheme.corners,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item["name"] ?? "",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.display(size: 22),
                  ),
                  const SizedBox(height: 5),
                  Text("$kind, ${item["city"] ?? ""}", style: const TextStyle(fontSize: 15, color: AppColors.muted)),
                  const SizedBox(height: 5),
                  if (item["price"] != null && item["type"] == "hotel")
                    Text(
                      "${money(item["price"] as num)} la nuit",
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  RatingText(((item["rating"] ?? 0) as num).toDouble()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
