import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

String money(num? value) {
  final digits = (value ?? 0).round().toString();
  return "${digits.replaceAllMapped(RegExp(r"\B(?=(\d{3})+(?!\d))"), (_) => "\u202f")} FCFA";
}

String decimal(num value) => value.toStringAsFixed(1).replaceAll(".", ",");

String placeLabel(Iterable<Object?> parts) {
  final kept = <String>[];
  for (final part in parts) {
    final text = (part ?? "").toString().trim();
    if (text.isEmpty || kept.any((k) => k.toLowerCase().contains(text.toLowerCase()))) continue;
    kept.add(text);
  }
  return kept.join(", ");
}

String plural(int n, String word) => "$n $word${n > 1 ? 's' : ''}";

class Frieze extends StatelessWidget {
  final double height;
  final Color base;
  final int? count;
  final int active;

  const Frieze({super.key, this.height = 14, this.base = AppColors.ocean, this.count, this.active = 0});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _FriezePainter(base, count, active)),
    );
  }
}

class _FriezePainter extends CustomPainter {
  final Color base;
  final int? count;
  final int active;

  _FriezePainter(this.base, this.count, this.active);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = base);
    final n = (size.width / (size.height * 1.5)).round();
    final w = size.width / n;
    final h = size.height;
    for (var i = 0; i < n; i++) {
      final x = i * w;
      final on = count == null ? true : (i * count! ~/ n) == active;
      final up = Path()..moveTo(x, h)..lineTo(x + w / 2, 0)..lineTo(x + w, h)..close();
      canvas.drawPath(up, Paint()..color = on ? AppColors.ochre : Colors.white.withValues(alpha: 0.16));
      if (!on) continue;
      final core = Path()..moveTo(x + w * 0.25, h)..lineTo(x + w / 2, h * 0.5)..lineTo(x + w * 0.75, h)..close();
      canvas.drawPath(core, Paint()..color = AppColors.laterite);
    }
  }

  @override
  bool shouldRepaint(_FriezePainter old) => old.base != base || old.count != count || old.active != active;
}

class TextTabs<T> extends StatelessWidget {
  final List<(T, String)> items;
  final T selected;
  final ValueChanged<T> onSelect;

  const TextTabs({super.key, required this.items, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          for (final (value, label) in items)
            Semantics(
              button: true,
              selected: value == selected,
              child: InkWell(
                onTap: () => onSelect(value),
                child: Container(
                  height: 46,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: value == selected ? AppColors.laterite : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: value == selected ? FontWeight.w700 : FontWeight.w500,
                      color: value == selected ? AppColors.ink : AppColors.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class SquareButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color iconColor;
  final bool dot;

  const SquareButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.field,
    this.iconColor = AppColors.ink,
    this.dot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Material(
        color: color,
        borderRadius: AppTheme.corners,
        child: InkWell(
          borderRadius: AppTheme.corners,
          onTap: onTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, color: iconColor, size: 22),
                if (dot)
                  Positioned(
                    top: 11,
                    right: 11,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.laterite,
                        shape: BoxShape.circle,
                        border: Border.all(color: color, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String title;
  final String text;
  final String? action;
  final VoidCallback? onAction;
  final double side;

  const EmptyState({
    super.key,
    required this.title,
    required this.text,
    this.action,
    this.onAction,
    this.side = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(side, 48, side, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 84, child: Frieze(height: 14)),
          const SizedBox(height: 18),
          Text(title, style: AppTheme.display(size: 28)),
          const SizedBox(height: 8),
          Text(text, style: const TextStyle(color: AppColors.muted, fontSize: 16, height: 1.45)),
          if (action != null) ...[
            const SizedBox(height: 20),
            OutlinedButton(onPressed: onAction, child: Text(action!)),
          ],
        ],
      ),
    );
  }
}

class RatingText extends StatelessWidget {
  final double rating;
  final Color color;

  const RatingText(this.rating, {super.key, this.color = AppColors.ink});

  @override
  Widget build(BuildContext context) {
    if (rating <= 0) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: 17, color: color),
        const SizedBox(width: 3),
        Text(decimal(rating), style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: color)),
      ],
    );
  }
}
