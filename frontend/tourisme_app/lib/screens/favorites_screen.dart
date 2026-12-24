import 'package:flutter/material.dart';
import '../services/favorite_service.dart';
import '../widgets/motion.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/item_navigation.dart';
import '../widgets/kit.dart';
import '../widgets/net_image.dart';

class FavoritesScreen extends StatefulWidget {
  final bool inTabs;

  const FavoritesScreen({super.key, this.inTabs = false});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Map<String, dynamic>> favorites = [];
  bool _loading = true;
  String? _type;

  static const _segments = <(String?, String)>[
    (null, "Tout"),
    ("place", "Sites"),
    ("beach", "Plages"),
    ("hotel", "Hôtels"),
    ("restaurant", "Restaurants"),
  ];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final data = await FavoriteService.getFavorites();
    if (!mounted) return;
    setState(() {
      favorites = data;
      _loading = false;
    });
  }

  Future<void> _removeFavorite(Map<String, dynamic> item) async {
    await FavoriteService.removeFavorite(item);
    setState(() => favorites.remove(item));
  }

  List<Map<String, dynamic>> get _shown =>
      _type == null ? favorites : favorites.where((f) => f["type"] == _type).toList();

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    return Scaffold(
      appBar: widget.inTabs ? null : AppBar(),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.laterite,
          onRefresh: _loadFavorites,
          child: ListView(
            padding: EdgeInsets.only(top: widget.inTabs ? 20 : 0, bottom: 128),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text("Tes favoris", style: AppTheme.display(size: 42)),
              ),
              const SizedBox(height: 12),
              TextTabs<String?>(items: _segments, selected: _type, onSelect: (v) => setState(() => _type = v)),
              const Divider(),
              const SizedBox(height: 20),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Skeleton(height: 220, radius: AppTheme.radius),
                )
              else if (shown.isEmpty)
                const EmptyState(
                  title: "Rien de gardé ici",
                  text: "Touche le cœur sur une fiche : le lieu reste ici, même sans connexion.",
                )
              else
                _columns(shown),
            ],
          ),
        ),
      ),
    );
  }

  Widget _columns(List<Map<String, dynamic>> shown) {
    Widget column(int rest) {
      return Expanded(
        child: Column(
          children: [
            for (var i = rest; i < shown.length; i += 2) _card(shown[i], (i ~/ 2).isEven == (rest == 0)),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [column(0), const SizedBox(width: 12), column(1)],
      ),
    );
  }

  Widget _card(Map<String, dynamic> item, bool tall) {
    final type = item["type"] ?? "place";
    return GestureDetector(
      onTap: () async {
        await openItem(context, {"type": type, "id": item["id"]});
        _loadFavorites();
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                NetImage(
                  heroTag: "fav-$type-${item["id"]}",
                  url: item["image"],
                  seed: item["title"],
                  icon: typeIcons[type] ?? Icons.place_rounded,
                  radius: AppTheme.corners,
                  height: tall ? 220 : 156,
                  width: double.infinity,
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: SquareButton(
                    icon: Icons.favorite_rounded,
                    iconColor: AppColors.laterite,
                    label: "Retirer des favoris",
                    onTap: () => _removeFavorite(item),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              item["title"] ?? "",
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, height: 1.2),
            ),
            const SizedBox(height: 2),
            Text((item["city"] ?? "").toString(), style: const TextStyle(fontSize: 14, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}
