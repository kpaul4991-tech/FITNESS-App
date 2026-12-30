import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'theme.dart';

// Animated ring (circle progress), used on Home, Nutrition and Water.
class RingProgress extends StatelessWidget {
  final double value; // 0..1
  final double size;
  final double stroke;
  final Color color;
  final Widget? child;
  const RingProgress({
    super.key,
    required this.value,
    this.size = 120,
    this.stroke = 10,
    this.color = AppColors.green,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) {
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RingPainter(v, stroke, color),
            child: Center(child: child),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  final double v;
  final double stroke;
  final Color color;
  _RingPainter(this.v, this.stroke, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final bg = Paint()
      ..color = const Color(0xFF232826)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final fg = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, math.pi * 2, false, bg);
    canvas.drawArc(r, -math.pi / 2, math.pi * 2 * v, false, fg);
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.v != v || o.color != color;
}

// Multi colour donut for macro split / muscle groups.
class DonutChart extends StatelessWidget {
  final List<double> values;
  final List<Color> colors;
  final double size;
  final Widget? child;
  const DonutChart({
    super.key,
    required this.values,
    required this.colors,
    this.size = 90,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _DonutPainter(values, colors, t),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  final double t;
  _DonutPainter(this.values, this.colors, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<double>(0, (a, b) => a + b);
    if (total == 0) {
      final p = Paint()
        ..color = const Color(0xFF232826)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12;
      canvas.drawArc((Offset.zero & size).deflate(6), 0, math.pi * 2, false, p);
      return;
    }
    double start = -math.pi / 2;
    for (int i = 0; i < values.length; i++) {
      final sweep = (values[i] / total) * math.pi * 2 * t;
      final p = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12;
      canvas.drawArc((Offset.zero & size).deflate(6), start, sweep - 0.06, false, p);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter o) => true;
}

// Animated bar chart (weekly progress).
class BarChartW extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final double height;
  final int highlight;
  const BarChartW({
    super.key,
    required this.values,
    required this.labels,
    this.height = 90,
    this.highlight = -1,
  });

  @override
  Widget build(BuildContext context) {
    final maxV = values.fold<double>(1, (a, b) => math.max(a, b));
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutBack,
      builder: (context, t, _) => SizedBox(
        height: height + 22,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(values.length, (i) {
            final h = (values[i] / maxV) * height * t;
            return Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 18,
                  height: h < 4 ? 4 : h,
                  decoration: BoxDecoration(
                    color: i == highlight
                        ? AppColors.green
                        : AppColors.green.withOpacity(0.45),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(height: 6),
                Text(labels[i],
                    style: const TextStyle(
                        color: AppColors.muted, fontSize: 11)),
              ],
            );
          }),
        ),
      ),
    );
  }
}

// Animated line chart with soft green fill (progress graph).
class LineChartW extends StatelessWidget {
  final List<double> values;
  final double height;
  const LineChartW({super.key, required this.values, this.height = 110});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOut,
      builder: (context, t, _) => SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(painter: _LinePainter(values, t)),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<double> v;
  final double t;
  _LinePainter(this.v, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    if (v.length < 2) return;
    final maxV = v.reduce(math.max);
    final minV = v.reduce(math.min);
    final span = (maxV - minV) == 0 ? 1 : (maxV - minV);
    final pts = <Offset>[];
    for (int i = 0; i < v.length; i++) {
      final x = size.width * i / (v.length - 1);
      final y = size.height - ((v[i] - minV) / span) * (size.height - 12) - 6;
      pts.add(Offset(x, y));
    }
    final path = Path()..moveTo(pts[0].dx, pts[0].dy);
    for (int i = 1; i < pts.length; i++) {
      final c = (pts[i - 1].dx + pts[i].dx) / 2;
      path.cubicTo(c, pts[i - 1].dy, c, pts[i].dy, pts[i].dx, pts[i].dy);
    }
    final metric = path.computeMetrics().first;
    final drawn = metric.extractPath(0, metric.length * t);

    final fill = Path.from(drawn)
      ..lineTo(size.width * t, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.green.withOpacity(0.35),
            AppColors.green.withOpacity(0.0)
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      drawn,
      Paint()
        ..color = AppColors.green
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_LinePainter o) => o.t != t;
}

// Press animation for every button: shrinks a little when tapped.
class Tap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const Tap({super.key, required this.child, this.onTap});
  @override
  State<Tap> createState() => _TapState();
}

class _TapState extends State<Tap> {
  double s = 1;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => s = 0.94),
      onTapUp: (_) => setState(() => s = 1),
      onTapCancel: () => setState(() => s = 1),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: s,
        duration: const Duration(milliseconds: 110),
        child: widget.child,
      ),
    );
  }
}

class GreenButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  const GreenButton(
      {super.key, required this.label, required this.onTap, this.icon});
  @override
  Widget build(BuildContext context) {
    return Tap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.green,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.black, size: 18),
              const SizedBox(width: 6),
            ],
            Text(label,
                style: const TextStyle(
                    color: Colors.black, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

// Cards fade and slide in when a screen opens.
class FadeIn extends StatelessWidget {
  final Widget child;
  final int delayMs;
  const FadeIn({super.key, required this.child, this.delayMs = 0});
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + delayMs),
      curve: Curves.easeOut,
      builder: (context, t, c) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 18 * (1 - t)), child: c),
      ),
      child: child,
    );
  }
}
