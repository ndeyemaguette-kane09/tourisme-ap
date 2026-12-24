import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../services/favorite_service.dart';
import '../services/session.dart';
import 'motion.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'kit.dart';
import 'net_image.dart';

class DetailInfo {
  final String label;
  final String value;

  const DetailInfo(this.label, this.value);
}

class DetailSection {
  final String title;
  final String text;

  const DetailSection(this.title, this.text);
}

class DetailLayout extends StatefulWidget {
  final String type;
  final int id;
  final String name;
  final String? imageUrl;
  final List<String> tags;
  final String location;
  final double rating;
  final String? description;
  final List<DetailInfo> infos;
  final List<DetailSection> sections;
  final String? actionLabel;
  final String? actionNote;
  final VoidCallback? onAction;

  const DetailLayout({
    super.key,
    required this.type,
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.location,
    required this.rating,
    this.tags = const [],
    this.description,
    this.infos = const [],
    this.sections = const [],
    this.actionLabel,
    this.actionNote,
    this.onAction,
  });

  @override
  State<DetailLayout> createState() => _DetailLayoutState();
}

class _DetailLayoutState extends State<DetailLayout> {
  List reviews = [];
  bool _loadingReviews = true;
  bool _favorite = false;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _loadReviews();
    _loadFavorite();
  }

  Future<void> _loadReviews() async {
    try {
      final data = await ApiService.getReviews(widget.id, widget.type);
      if (!mounted) return;
      setState(() {
        reviews = data;
        _loadingReviews = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingReviews = false);
    }
  }

  Future<void> _loadFavorite() async {
    final favs = await FavoriteService.getFavorites();
    if (!mounted) return;
    setState(() {
      _favorite = favs.any((f) => f["id"] == widget.id && f["type"] == widget.type);
    });
  }

  Map<String, dynamic> get _favItem => {
        "id": widget.id,
        "type": widget.type,
        "title": widget.name,
        "image": widget.imageUrl,
        "subtitle": widget.location,
        "city": widget.location,
      };

  Future<void> _toggleFavorite() async {
    if (_favorite) {
      await FavoriteService.removeFavorite(_favItem);
    } else {
      await FavoriteService.addFavorite(_favItem);
    }
    if (mounted) setState(() => _favorite = !_favorite);
  }

  double get _average {
    if (reviews.isEmpty) return widget.rating;
    final total = reviews.fold<double>(0, (sum, r) => sum + ((r["rating"] ?? 0) as num).toDouble());
    return total / reviews.length;
  }

  void _openReviewSheet() {
    if (!Session.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Connecte-toi pour donner ton avis")),
      );
      return;
    }
    double rating = 5;
    final commentController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Ton avis sur ${widget.name}", style: AppTheme.display(size: 26)),
              const SizedBox(height: 12),
              Row(
                children: List.generate(5, (i) {
                  return IconButton(
                    tooltip: "${i + 1} sur 5",
                    onPressed: () => setSheetState(() => rating = i + 1.0),
                    icon: Icon(
                      i < rating ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: AppColors.laterite,
                      size: 32,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: commentController,
                maxLines: 3,
                decoration: const InputDecoration(hintText: "Raconte ta visite…"),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    try {
                      await ApiService.addReview({
                        "rating": rating,
                        "comment": commentController.text,
                        "entityId": widget.id,
                        "entityType": widget.type,
                      });
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      _loadReviews();
                    } catch (_) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Ton avis n'a pas pu être envoyé")),
                      );
                    }
                  },
                  child: const Text("Envoyer"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final description = widget.description ?? "";
    final photo = (MediaQuery.sizeOf(context).height * 0.46).clamp(300.0, 500.0);

    return Scaffold(
      bottomNavigationBar: widget.actionLabel == null ? null : _actionBar(),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 40),
          children: [
            Stack(
              children: [
                NetImage(
                  heroTag: "img-${widget.type}-${widget.id}",
                  url: widget.imageUrl,
                  seed: widget.name,
                  height: photo,
                  width: double.infinity,
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  top: MediaQuery.paddingOf(context).top + 12,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SquareButton(
                        icon: Icons.arrow_back_rounded,
                        label: "Retour",
                        onTap: () => Navigator.pop(context),
                      ),
                      PopOnChange(
                        active: _favorite,
                        child: SquareButton(
                          icon: _favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          label: _favorite ? "Retirer des favoris" : "Ajouter aux favoris",
                          iconColor: _favorite ? AppColors.laterite : AppColors.ink,
                          onTap: _toggleFavorite,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Frieze(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.name, style: AppTheme.display(size: 42)),
                  const SizedBox(height: 10),
                  Text(widget.location, style: const TextStyle(color: AppColors.muted, fontSize: 16)),
                  const SizedBox(height: 20),
                  _facts(),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Text(
                      description,
                      maxLines: _expanded ? null : 6,
                      overflow: _expanded ? null : TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 17, height: 1.5),
                    ),
                    if (description.length > 260)
                      TextButton(
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        onPressed: () => setState(() => _expanded = !_expanded),
                        child: Text(_expanded ? "Réduire" : "Lire la suite"),
                      ),
                  ],
                  for (final section in widget.sections.where((s) => s.text.trim().isNotEmpty)) ...[
                    const SizedBox(height: 30),
                    Text(section.title, style: AppTheme.display(size: 28)),
                    const SizedBox(height: 10),
                    Text(section.text.trim(), style: const TextStyle(fontSize: 16, height: 1.5)),
                  ],
                  if ((widget.imageUrl ?? "").contains("wikimedia"))
                    const Padding(
                      padding: EdgeInsets.only(top: 14),
                      child: Text(
                        "Photo : Wikimedia Commons, licence libre",
                        style: TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                    ),
                  const SizedBox(height: 34),
                  _reviewsHeader(),
                  const SizedBox(height: 6),
                  if (_loadingReviews)
                    const Skeleton(height: 72, radius: AppTheme.radius)
                  else if (reviews.isEmpty)
                    const Text(
                      "Personne n'a encore raconté sa visite.",
                      style: TextStyle(color: AppColors.muted, fontSize: 16),
                    )
                  else
                    for (final review in reviews) _reviewTile(review),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _facts() {
    final rows = [
      if (widget.tags.isNotEmpty) DetailInfo("Type", widget.tags.last),
      ...widget.infos,
    ];
    return Column(
      children: [
        for (final info in rows) ...[
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(
              children: [
                SizedBox(width: 110, child: Text(info.label, style: const TextStyle(color: AppColors.muted, fontSize: 16))),
                Expanded(
                  child: Text(info.value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ],
        const Divider(),
      ],
    );
  }

  Widget _reviewsHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Avis", style: AppTheme.display(size: 28)),
              if (reviews.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  "${decimal(_average)} sur 5, ${reviews.length} avis",
                  style: const TextStyle(color: AppColors.muted, fontSize: 15),
                ),
              ],
            ],
          ),
        ),
        TextButton(onPressed: _openReviewSheet, child: const Text("Donner mon avis")),
      ],
    );
  }

  Widget _actionBar() {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.field,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              if (widget.actionNote != null)
                Expanded(child: Text(widget.actionNote!, style: AppTheme.display(size: 22))),
              Expanded(
                child: ElevatedButton(onPressed: widget.onAction, child: Text(widget.actionLabel!)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _reviewTile(dynamic r) {
    final name = (r["username"] ?? "Visiteur").toString().trim();
    final comment = (r["comment"] ?? "").toString();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
              RatingText(((r["rating"] ?? 0) as num).toDouble()),
            ],
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(comment, style: const TextStyle(fontSize: 16, height: 1.4)),
          ],
          const SizedBox(height: 16),
          const Divider(),
        ],
      ),
    );
  }
}
