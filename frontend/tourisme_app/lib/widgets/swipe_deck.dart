import 'package:flutter/material.dart';
import 'package:swipe_cards/swipe_cards.dart';
import '../services/favorite_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'kit.dart';
import 'net_image.dart';

class SwipeEntry {
  final int id;
  final String type;
  final String name;
  final String? imageUrl;
  final String location;
  final double rating;
  final String? badge;
  final VoidCallback onOpen;

  const SwipeEntry({
    required this.id,
    required this.type,
    required this.name,
    required this.imageUrl,
    required this.location,
    required this.rating,
    required this.onOpen,
    this.badge,
  });

  Map<String, dynamic> get favorite => {
        "id": id,
        "type": type,
        "title": name,
        "image": imageUrl,
        "subtitle": location,
        "city": location,
      };
}

class SwipeDeck extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Future<List<SwipeEntry>> Function() load;
  final void Function(SwipeEntry entry, bool liked)? onSwipe;

  const SwipeDeck({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.load,
    this.onSwipe,
  });

  @override
  State<SwipeDeck> createState() => _SwipeDeckState();
}

class _SwipeDeckState extends State<SwipeDeck> {
  MatchEngine? _engine;
  List<SwipeEntry> _entries = [];
  bool _loading = true;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _finished = false;
    });
    try {
      final entries = await widget.load();
      if (!mounted) return;
      setState(() {
        _entries = entries;
        _engine = entries.isEmpty
            ? null
            : MatchEngine(
                swipeItems: entries
                    .map((e) => SwipeItem(
                          content: e,
                          likeAction: () => _onLike(e),
                          nopeAction: () => widget.onSwipe?.call(e, false),
                        ))
                    .toList(),
              );
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _onLike(SwipeEntry e) async {
    widget.onSwipe?.call(e, true);
    await FavoriteService.addFavorite(e.favorite);
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${e.name} ajouté à tes favoris"), duration: const Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                widget.subtitle,
                style: const TextStyle(color: AppColors.muted, fontSize: 16, height: 1.35),
              ),
            ),
            Expanded(child: _deck()),
            if (_engine != null && !_finished) _actions(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _deck() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.laterite));
    }
    if (_engine == null || _finished) {
      return Align(
        alignment: Alignment.topLeft,
        child: _entries.isEmpty
            ? EmptyState(
                title: "Rien à afficher",
                text: "Vérifie ta connexion puis réessaie.",
                action: "Réessayer",
                onAction: _load,
              )
            : EmptyState(
                title: "Tu as tout vu",
                text: "Ce que tu as gardé t'attend dans tes favoris.",
                action: "Recommencer",
                onAction: _load,
              ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SwipeCards(
        matchEngine: _engine!,
        upSwipeAllowed: false,
        fillSpace: true,
        onStackFinished: () => setState(() => _finished = true),
        itemBuilder: (context, index) => _card(_entries[index]),
      ),
    );
  }

  Widget _card(SwipeEntry e) {
    return GestureDetector(
      onTap: e.onOpen,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: AppColors.field, borderRadius: BorderRadius.circular(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: NetImage(
                url: e.imageUrl,
                seed: e.name,
                icon: widget.icon,
                heroTag: "img-${e.type}-${e.id}",
                height: double.infinity,
              ),
            ),
            const Frieze(),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 32)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          [e.location, if (e.badge != null) e.badge].join(", "),
                          style: const TextStyle(color: AppColors.muted, fontSize: 16),
                        ),
                      ),
                      RatingText(e.rating),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 54)),
              onPressed: () => _engine?.currentItem?.nope(),
              child: const Text("Passer"),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: ElevatedButton.icon(
              onPressed: () => _engine?.currentItem?.like(),
              icon: const Icon(Icons.favorite_rounded, size: 20),
              label: const Text("Garder"),
            ),
          ),
        ],
      ),
    );
  }
}
