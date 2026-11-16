import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:spoonshare/utils/ds.dart';

/// SpoonShare mark: a spoon whose bowl holds a heart, on a round badge.
/// [t] drives the intro (0 → 1). Pass 1 for a static mark.
class SpoonShareMark extends StatelessWidget {
  const SpoonShareMark({super.key, this.size = 96, this.t = 1, this.inverted = false});

  final double size;
  final double t;

  /// inverted = white badge with saffron spoon, for use on saffron backgrounds.
  final bool inverted;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _MarkPainter(t, inverted)),
      );
}

/// Self-playing version: badge pops, spoon swings in, heart beats once.
class AnimatedSpoonShareMark extends StatefulWidget {
  const AnimatedSpoonShareMark({super.key, this.size = 120, this.inverted = false, this.onDone});
  final double size;
  final bool inverted;
  final VoidCallback? onDone;

  @override
  State<AnimatedSpoonShareMark> createState() => _AnimatedSpoonShareMarkState();
}

class _AnimatedSpoonShareMarkState extends State<AnimatedSpoonShareMark> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1700))
    ..forward().whenComplete(() => widget.onDone?.call());

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, __) => SpoonShareMark(size: widget.size, t: _c.value, inverted: widget.inverted),
      );
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.t, this.inverted);
  final double t;
  final bool inverted;

  double _seg(double a, double b, Curve c) => c.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 100; // design on a 100 x 100 grid
    canvas.save();
    canvas.scale(u);

    final badge = _seg(0.0, 0.40, Curves.elasticOut);
    final spoon = _seg(0.22, 0.65, Curves.easeOutBack);
    final heartT = _seg(0.55, 1.0, Curves.linear);
    // One soft heartbeat: 1 → 1.28 → 1 over the last stretch.
    final beat = 1 + 0.28 * math.sin(heartT * math.pi);
    final heartIn = _seg(0.5, 0.72, Curves.easeOutBack);

    final bg = inverted ? Colors.white : null;
    final spoonColor = inverted ? DS.saffron : Colors.white;
    final heartColor = inverted ? DS.chili : DS.saffronDeep;

    // Badge
    canvas.save();
    canvas.translate(50, 50);
    canvas.scale(badge.clamp(0.0, 1.2));
    final rect = Rect.fromCircle(center: Offset.zero, radius: 48);
    final paint = Paint()
      ..shader = bg == null
          ? const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFB02E), Color(0xFFF08A00)],
            ).createShader(rect)
          : null
      ..color = bg ?? Colors.white; // alpha must stay 1: Skia modulates the gradient by it
    canvas.drawShadow(Path()..addOval(rect), const Color(0xFF8A5A12).withValues(alpha: 0.5), 5, true);
    canvas.drawCircle(Offset.zero, 48, paint);
    canvas.restore();

    // Spoon: swings in from -90° to its resting tilt of 40°.
    canvas.save();
    canvas.translate(50, 50);
    final rot = (40 - 130 * (1 - spoon)) * math.pi / 180;
    canvas.rotate(rot);
    canvas.scale(spoon.clamp(0.0, 1.1));
    canvas.translate(-50, -50);

    final sp = Paint()..color = spoonColor;
    // Bowl
    canvas.drawOval(Rect.fromCenter(center: const Offset(50, 33), width: 32, height: 40), sp);
    // Neck + handle (single tapered path so it reads as one piece)
    final handle = Path()
      ..moveTo(46.5, 50)
      ..lineTo(53.5, 50)
      ..lineTo(55, 80)
      ..quadraticBezierTo(50, 88, 45, 80)
      ..close();
    canvas.drawPath(handle, sp);

    // Heart in the bowl (counter-rotates so it sits upright and pops/beats).
    canvas.save();
    canvas.translate(50, 33);
    canvas.rotate(-math.pi * 40 / 180 * spoon);
    canvas.scale((heartIn * beat).clamp(0.0, 1.5));
    canvas.drawPath(_heart(9.5), Paint()..color = heartColor);
    canvas.restore();
    canvas.restore();

    canvas.restore();
  }

  Path _heart(double r) {
    // Classic two-lobe heart centred on the origin, width ≈ 2r.
    return Path()
      ..moveTo(0, r * 0.95)
      ..cubicTo(-r * 1.9, -r * 0.1, -r * 0.9, -r * 1.35, 0, -r * 0.45)
      ..cubicTo(r * 0.9, -r * 1.35, r * 1.9, -r * 0.1, 0, r * 0.95)
      ..close();
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.t != t || old.inverted != inverted;
}
