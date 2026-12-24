import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class NetImage extends StatelessWidget {
  final String? url;
  final Object? seed;
  final IconData icon;
  final BorderRadius radius;
  final double? width;
  final double? height;
  final Object? heroTag;

  const NetImage({
    super.key,
    required this.url,
    this.seed,
    this.icon = Icons.landscape_rounded,
    this.radius = BorderRadius.zero,
    this.width,
    this.height,
    this.heroTag,
  });

  Widget _placeholder() {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _PaintedPanel(AppColors.placeholderFor(seed ?? url)),
        child: Center(child: Icon(icon, color: Colors.white, size: 30)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasUrl = url != null && url!.trim().isNotEmpty;
    final image = ClipRRect(
      borderRadius: radius,
      child: hasUrl
          ? Image.network(
              url!,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _placeholder(),
              frameBuilder: (context, child, frame, sync) {
                if (sync) return child;
                return Stack(
                  fit: StackFit.passthrough,
                  children: [
                    _placeholder(),
                    AnimatedOpacity(
                      opacity: frame == null ? 0 : 1,
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOut,
                      child: child,
                    ),
                  ],
                );
              },
            )
          : _placeholder(),
    );
    if (heroTag == null) return image;
    return Hero(tag: heroTag!, child: image);
  }
}

class _PaintedPanel extends CustomPainter {
  final Color color;

  _PaintedPanel(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    final step = (size.shortestSide / 5).clamp(18.0, 64.0);
    final light = Paint()..color = Colors.white.withValues(alpha: 0.07);
    final dark = Paint()..color = Colors.black.withValues(alpha: 0.08);
    var row = 0;
    for (var y = 0.0; y < size.height; y += step, row++) {
      for (var x = row.isEven ? 0.0 : -step / 2; x < size.width; x += step) {
        final triangle = Path()
          ..moveTo(x, y + step)
          ..lineTo(x + step / 2, y)
          ..lineTo(x + step, y + step)
          ..close();
        canvas.drawPath(triangle, row % 3 == 2 ? dark : light);
      }
    }
  }

  @override
  bool shouldRepaint(_PaintedPanel old) => old.color != color;
}
