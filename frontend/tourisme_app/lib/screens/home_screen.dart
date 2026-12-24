import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'beach_swipe_screen.dart';
import 'events_screen.dart';
import 'favorites_screen.dart';
import 'hotel_swipe_screen.dart';
import 'itinerary_screen.dart';
import 'map_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'restaurant_swipe_screen.dart';
import 'search_screen.dart';
import '../services/discover_service.dart';
import '../services/event_service.dart';
import '../services/favorite_service.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/item_navigation.dart';
import '../widgets/kit.dart';
import '../widgets/motion.dart';
import '../widgets/net_image.dart';
import '../widgets/pill_nav_bar.dart';

class HomeScreen extends StatefulWidget {
  final String token;
  final int userId;
  final String userName;

  const HomeScreen({
    super.key,
    required this.token,
    required this.userId,
    required this.userName,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final Set<int> _opened = {0};

  static const _navItems = [
    PillNavItem(Icons.home_rounded, "Accueil"),
    PillNavItem(Icons.map_outlined, "Carte"),
    PillNavItem(Icons.route_rounded, "Circuit"),
    PillNavItem(Icons.favorite_border_rounded, "Favoris"),
    PillNavItem(Icons.person_outline_rounded, "Profil"),
  ];

  void _openTab(int i) {
    setState(() {
      _currentIndex = i;
      _opened.add(i);
    });
  }

  Widget _page(int i) {
    final active = i == _currentIndex;
    switch (i) {
      case 1:
        return MapScreen(token: widget.token, userId: widget.userId, userName: widget.userName);
      case 2:
        return const ItineraryScreen();
      case 3:
        return active ? const FavoritesScreen(inTabs: true) : const SizedBox.shrink();
      case 4:
        return active
            ? ProfileScreen(token: widget.token, userId: widget.userId, userName: widget.userName)
            : const SizedBox.shrink();
      default:
        return _HomeTab(
          token: widget.token,
          userId: widget.userId,
          userName: widget.userName,
          onOpenTab: _openTab,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: IndexedStack(
              index: _currentIndex,
              children: [
                for (var i = 0; i < _navItems.length; i++)
                  _opened.contains(i) ? _page(i) : const SizedBox.shrink(),
              ],
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              top: false,
              child: PillNavBar(currentIndex: _currentIndex, items: _navItems, onTap: _openTab),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeTab extends StatefulWidget {
  final String token;
  final int userId;
  final String userName;
  final ValueChanged<int> onOpenTab;

  const _HomeTab({
    required this.token,
    required this.userId,
    required this.userName,
    required this.onOpenTab,
  });

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  static const _filters = <(String?, String)>[
    (null, "Incontournables"),
    ("HISTORIQUE", "Histoire"),
    ("NATURE", "Nature"),
    ("RELIGIEUX", "Spiritualité"),
    ("CULTUREL", "Culture"),
    ("AVENTURE", "Aventure"),
  ];

  String? _filter;
  int _slide = 0;
  int _unread = 0;
  bool _loading = true;
  bool _failed = false;
  List<Map<String, dynamic>> _featured = [];
  List<Map<String, dynamic>> _recommended = [];
  Map<String, dynamic>? _nextEvent;
  final _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() => Future.wait([_loadFeatured(), _loadRecommended(), _loadNextEvent(), _loadUnread()]);

  Future<void> _loadFeatured() async {
    final filter = _filter;
    try {
      final data = await DiscoverService.search(type: "place", category: filter);
      if (!mounted || filter != _filter) return;
      setState(() {
        _featured = data.take(5).toList();
        _slide = 0;
        _loading = false;
        _failed = false;
      });
      if (_pageController.hasClients) _pageController.jumpToPage(0);
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = _featured.isEmpty;
        });
      }
    }
  }

  Future<void> _loadRecommended() async {
    try {
      final data = await DiscoverService.recommendations(limit: 8);
      if (mounted) setState(() => _recommended = data);
    } catch (_) {}
  }

  Future<void> _loadNextEvent() async {
    try {
      final events = await EventService.getUpcoming();
      if (mounted) setState(() => _nextEvent = events.isEmpty ? null : events.first);
    } catch (_) {}
  }

  Future<void> _loadUnread() async {
    final n = await NotificationService.unreadCount();
    if (mounted) setState(() => _unread = n);
  }

  Future<void> _open(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    _loadUnread();
  }

  String get _firstName => widget.userName.trim().split(RegExp(r"\s+")).first;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: RefreshIndicator(
        color: AppColors.laterite,
        onRefresh: _loadAll,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 128),
          children: [
            _hero(),
            _caption(),
            TextTabs<String?>(
              items: _filters,
              selected: _filter,
              onSelect: (value) {
                if (value == _filter) return;
                setState(() => _filter = value);
                _loadFeatured();
              },
            ),
            const Divider(),
            const SizedBox(height: 28),
            _around(),
            if (_recommended.isNotEmpty) ...[
              const SizedBox(height: 36),
              _recommendedList(),
            ],
            if (_nextEvent != null) ...[
              const SizedBox(height: 36),
              _eventBand(_nextEvent!),
            ],
            const SizedBox(height: 36),
            _itinerary(),
          ],
        ),
      ),
    );
  }

  Widget _hero() {
    final size = MediaQuery.sizeOf(context);
    final height = (size.height * 0.48).clamp(320.0, 520.0);
    return Column(
      children: [
        SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_loading)
                const Skeleton(height: double.infinity, radius: 0)
              else if (_featured.isEmpty)
                const ColoredBox(color: AppColors.ocean)
              else
                PageView.builder(
                  controller: _pageController,
                  itemCount: _featured.length,
                  onPageChanged: (i) => setState(() => _slide = i),
                  itemBuilder: (context, i) {
                    final item = _featured[i];
                    return Semantics(
                      button: true,
                      label: "Voir ${item["name"]}",
                      child: GestureDetector(
                        onTap: () => openItem(context, item),
                        child: NetImage(
                          url: item["imageUrl"],
                          seed: item["name"],
                          heroTag: "img-${item["type"]}-${item["id"]}",
                          width: double.infinity,
                          height: height,
                        ),
                      ),
                    );
                  },
                ),
              Positioned(
                left: 16,
                right: 16,
                top: MediaQuery.paddingOf(context).top + 12,
                child: Row(
                  children: [
                    Expanded(child: _searchField()),
                    const SizedBox(width: 8),
                    SquareButton(
                      icon: Icons.notifications_none_rounded,
                      label: _unread == 0 ? "Notifications" : "Notifications, $_unread non lues",
                      dot: _unread > 0,
                      onTap: () => _open(const NotificationsScreen()),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Frieze(count: _featured.length > 1 ? _featured.length : null, active: _slide),
      ],
    );
  }

  Widget _searchField() {
    return Material(
      color: AppColors.field,
      borderRadius: AppTheme.corners,
      child: InkWell(
        borderRadius: AppTheme.corners,
        onTap: () => _open(const SearchScreen()),
        child: SizedBox(
          height: 48,
          child: Row(
            children: [
              const SizedBox(width: 14),
              const Icon(Icons.search_rounded, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _firstName.isEmpty ? "Où va-t-on ?" : "Où va-t-on, $_firstName ?",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, color: AppColors.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _caption() {
    if (_loading) return const SizedBox(height: 100);
    if (_failed) {
      return EmptyState(
        title: "Pas de réseau",
        text: "Impossible de charger les lieux pour le moment.",
        action: "Réessayer",
        onAction: () {
          setState(() => _loading = true);
          _loadAll();
        },
      );
    }
    if (_featured.isEmpty) return const EmptyState(title: "Rien ici", text: "Aucun lieu dans cette catégorie.");

    final item = _featured[_slide];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => openItem(context, item),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 72),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  layoutBuilder: (child, previous) =>
                      Stack(alignment: Alignment.topLeft, children: [...previous, if (child != null) child]),
                  child: Column(
                    key: ValueKey(item["id"]),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item["name"] ?? "",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.display(size: 36),
                      ),
                      const SizedBox(height: 6),
                      Text(_meta(item), style: const TextStyle(color: AppColors.muted, fontSize: 15)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _FavoriteButton(key: ValueKey("fav-${item["id"]}"), item: item),
        ],
      ),
    );
  }

  String _meta(Map<String, dynamic> item) {
    final d = item["visitDuration"];
    return [
      item["subType"],
      item["city"],
      if (d is num) "${d % 1 == 0 ? d.toInt() : decimal(d)} h sur place",
    ].where((e) => e != null && e.toString().isNotEmpty).join(", ");
  }

  Widget _around() {
    Widget block(String title, String text, Color color, Color ink, Widget screen) {
      return Material(
        color: color,
        borderRadius: AppTheme.corners,
        child: InkWell(
          borderRadius: AppTheme.corners,
          onTap: () => _open(screen),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(title, style: AppTheme.display(size: 26, color: ink)),
                Text(text, style: TextStyle(color: ink, fontSize: 14)),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        height: 176,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 6,
              child: block(
                "Dormir",
                "Hôtels et campements",
                AppColors.ocean,
                Colors.white,
                HotelSwipeScreen(token: widget.token, userId: widget.userId, userName: widget.userName),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: block("Se baigner", "Plages", AppColors.ochre, AppColors.ink, BeachSwipeScreen(token: widget.token)),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: block("Manger", "Restaurants", AppColors.sage, Colors.white,
                        RestaurantSwipeScreen(token: widget.token, userId: widget.userId)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recommendedList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 8, 6),
          child: Row(
            children: [
              Expanded(child: Text("Choisis pour toi", style: AppTheme.display(size: 28))),
              TextButton(onPressed: () => _open(const SearchScreen(browse: true)), child: const Text("Tout voir")),
            ],
          ),
        ),
        SizedBox(
          height: 268,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _recommended.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final item = _recommended[i];
              return GestureDetector(
                onTap: () => openItem(context, item),
                child: SizedBox(
                  width: 152,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      NetImage(
                        url: item["imageUrl"],
                        seed: item["name"],
                        icon: typeIcons[item["type"]] ?? Icons.place_rounded,
                        radius: AppTheme.corners,
                        width: 152,
                        height: 184,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item["name"] ?? "",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item["reason"] ?? item["city"] ?? "",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, color: AppColors.muted, height: 1.25),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _eventBand(Map<String, dynamic> event) {
    return Material(
      color: AppColors.ocean,
      child: InkWell(
        onTap: () => _open(const EventsScreen()),
        child: Column(
          children: [
            const Frieze(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 26),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EventDate(event: event, color: AppColors.ochre),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(event["name"] ?? "", style: AppTheme.display(size: 26, color: Colors.white)),
                        const SizedBox(height: 6),
                        Text(
                          "À ${event["city"] ?? ""}, ${EventService.countdown(event).toLowerCase()}",
                          style: const TextStyle(color: Colors.white, fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itinerary() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Trois jours devant toi ?", style: AppTheme.display(size: 32)),
          const SizedBox(height: 8),
          const Text(
            "Dis-nous ce que tu aimes, on trace les étapes, la route et les nuits.",
            style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.4),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.laterite,
              padding: const EdgeInsets.symmetric(horizontal: 24),
            ),
            onPressed: () => widget.onOpenTab(2),
            child: const Text("Tracer mon circuit"),
          ),
        ],
      ),
    );
  }
}

class _FavoriteButton extends StatefulWidget {
  final Map<String, dynamic> item;

  const _FavoriteButton({super.key, required this.item});

  @override
  State<_FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<_FavoriteButton> {
  bool _added = false;

  @override
  void initState() {
    super.initState();
    FavoriteService.contains(widget.item["type"], widget.item["id"]).then((value) {
      if (mounted) setState(() => _added = value);
    });
  }

  Future<void> _toggle() async {
    final item = widget.item;
    final fav = {
      "id": item["id"],
      "type": item["type"],
      "title": item["name"],
      "image": item["imageUrl"],
      "subtitle": item["city"] ?? "",
      "city": item["city"] ?? "",
    };
    setState(() => _added = !_added);
    if (_added) {
      await FavoriteService.addFavorite(fav);
    } else {
      await FavoriteService.removeFavorite(fav);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopOnChange(
      active: _added,
      child: IconButton(
        tooltip: _added ? "Retirer des favoris" : "Ajouter aux favoris",
        onPressed: _toggle,
        icon: Icon(
          _added ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: _added ? AppColors.laterite : AppColors.ink,
          size: 28,
        ),
      ),
    );
  }
}
