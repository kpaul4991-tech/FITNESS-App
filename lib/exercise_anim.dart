import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'theme.dart';

// Which movement an exercise uses.
enum Move { pressForward, pressUp, pull, curl, extend, raise, legPress, legCurl, calf, crunch, plank, deadBug }

Move moveFor(String name) {
  final s = name.toLowerCase();
  if (s.contains('chest press') || s.contains('pec') || s.contains('incline')) return Move.pressForward;
  if (s.contains('shoulder press')) return Move.pressUp;
  if (s.contains('pulldown') || s.contains('row')) return Move.pull;
  if (s.contains('curl') && s.contains('leg')) return Move.legCurl;
  if (s.contains('curl')) return Move.curl;
  if (s.contains('pushdown') || s.contains('extension') && !s.contains('leg')) return Move.extend;
  if (s.contains('lateral') || s.contains('raise') && !s.contains('calf') && !s.contains('knee')) return Move.raise;
  if (s.contains('leg press') || s.contains('leg extension')) return Move.legPress;
  if (s.contains('calf')) return Move.calf;
  if (s.contains('plank')) return Move.plank;
  if (s.contains('dead bug') || s.contains('knee raise')) return Move.deadBug;
  return Move.crunch;
}

class ExerciseAnim extends StatefulWidget {
  final String name;
  final double height;
  const ExerciseAnim({super.key, required this.name, this.height = 220});
  @override
  State<ExerciseAnim> createState() => _ExerciseAnimState();
}

class _ExerciseAnimState extends State<ExerciseAnim>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final move = moveFor(widget.name);
    return Container(
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.green.withOpacity(0.30),
            const Color(0xFF14200E),
            AppColors.bg,
          ],
        ),
      ),
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_c.value);
          return CustomPaint(painter: _FigurePainter(move, t));
        },
      ),
    );
  }
}

class _FigurePainter extends CustomPainter {
  final Move move;
  final double t; // 0..1, goes back and forth
  _FigurePainter(this.move, this.t);

  late final Paint limb = Paint()
    ..color = AppColors.green
    ..style = PaintingStyle.stroke
    ..strokeWidth = 9
    ..strokeCap = StrokeCap.round;
  late final Paint body = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.stroke
    ..strokeWidth = 11
    ..strokeCap = StrokeCap.round;
  late final Paint gear = Paint()
    ..color = AppColors.carbs
    ..style = PaintingStyle.stroke
    ..strokeWidth = 8
    ..strokeCap = StrokeCap.round;
  late final Paint floor = Paint()
    ..color = const Color(0xFF2C322F)
    ..strokeWidth = 4;
  late final Paint head = Paint()..color = Colors.white;

  Offset _lerp(Offset a, Offset b) => Offset.lerp(a, b, t)!;

  // Limb with two segments: shoulder -> elbow -> hand, solved from the hand position.
  void _arm(Canvas c, Offset s, Offset hand, double len, {bool bendDown = true}) {
    final d = (hand - s);
    final dist = d.distance.clamp(1.0, len * 2 - 1);
    final h = math.sqrt(math.max(0, len * len - (dist / 2) * (dist / 2)));
    final mid = s + d / 2;
    final n = Offset(-d.dy, d.dx) / d.distance;
    final elbow = mid + n * h * (bendDown ? 1 : -1);
    c.drawLine(s, elbow, limb);
    c.drawLine(elbow, hand, limb);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final fy = h * 0.82; // floor line
    canvas.drawLine(Offset(w * 0.1, fy), Offset(w * 0.9, fy), floor);
    final cx = w / 2;

    switch (move) {
      case Move.pressForward:
        _lying(canvas, cx, fy, pressUp: true);
        break;
      case Move.pressUp:
        _standing(canvas, cx, fy, (s) {
          final hand = _lerp(Offset(s.dx - 30, s.dy - 5), Offset(s.dx - 22, s.dy - 85));
          final hand2 = _lerp(Offset(s.dx + 30, s.dy - 5), Offset(s.dx + 22, s.dy - 85));
          _arm(canvas, s, hand, 42);
          _arm(canvas, s, hand2, 42);
          canvas.drawLine(Offset(hand.dx - 14, hand.dy), Offset(hand2.dx + 14, hand2.dy), gear);
        });
        break;
      case Move.pull:
        _seated(canvas, cx, fy, pull: true);
        break;
      case Move.curl:
        _standing(canvas, cx, fy, (s) {
          final hand = _lerp(Offset(s.dx + 8, s.dy + 78), Offset(s.dx + 28, s.dy + 8));
          _arm(canvas, s, hand, 40, bendDown: false);
          canvas.drawCircle(hand, 9, gear);
        });
        break;
      case Move.extend:
        _standing(canvas, cx, fy, (s) {
          final hand = _lerp(Offset(s.dx + 36, s.dy + 20), Offset(s.dx + 12, s.dy + 78));
          _arm(canvas, s, hand, 40);
          canvas.drawLine(Offset(s.dx + 60, s.dy - 100), Offset(s.dx + 60, s.dy + 20), floor);
          canvas.drawLine(Offset(s.dx + 60, s.dy - 90), hand, gear..strokeWidth = 3);
          gear.strokeWidth = 8;
        });
        break;
      case Move.raise:
        _standing(canvas, cx, fy, (s) {
          final l = _lerp(Offset(s.dx - 14, s.dy + 78), Offset(s.dx - 85, s.dy + 4));
          final r = _lerp(Offset(s.dx + 14, s.dy + 78), Offset(s.dx + 85, s.dy + 4));
          canvas.drawLine(s, l, limb);
          canvas.drawLine(s, r, limb);
          canvas.drawCircle(l, 9, gear);
          canvas.drawCircle(r, 9, gear);
        });
        break;
      case Move.legPress:
        _legPress(canvas, cx, fy);
        break;
      case Move.legCurl:
        _lyingFront(canvas, cx, fy);
        break;
      case Move.calf:
        _calf(canvas, cx, fy);
        break;
      case Move.crunch:
        _crunch(canvas, cx, fy);
        break;
      case Move.plank:
        _plank(canvas, cx, fy);
        break;
      case Move.deadBug:
        _deadBug(canvas, cx, fy);
        break;
    }
  }

  // ---------- poses ----------
  void _standing(Canvas c, double cx, double fy, void Function(Offset shoulder) arms) {
    final hip = Offset(cx, fy - 105);
    final sh = Offset(cx, fy - 195);
    c.drawLine(Offset(cx - 18, fy), hip, body);
    c.drawLine(Offset(cx + 18, fy), hip, body);
    c.drawLine(hip, sh, body);
    c.drawCircle(Offset(cx, sh.dy - 24), 17, head);
    arms(sh);
  }

  void _lying(Canvas c, double cx, double fy, {required bool pressUp}) {
    final bench = Paint()
      ..color = const Color(0xFF3A423E)
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    c.drawLine(Offset(cx - 110, fy - 40), Offset(cx + 70, fy - 40), bench);
    final sh = Offset(cx - 60, fy - 62);
    final hip = Offset(cx + 30, fy - 62);
    c.drawLine(sh, hip, body);
    c.drawLine(hip, Offset(cx + 70, fy - 20), body);
    c.drawLine(Offset(cx + 70, fy - 20), Offset(cx + 70, fy), body);
    c.drawCircle(Offset(cx - 88, fy - 66), 16, head);
    final hand = _lerp(Offset(sh.dx + 5, sh.dy - 20), Offset(sh.dx + 5, sh.dy - 100));
    _arm(c, sh, hand, 42);
    c.drawLine(Offset(hand.dx - 34, hand.dy), Offset(hand.dx + 34, hand.dy), gear);
  }

  void _seated(Canvas c, double cx, double fy, {required bool pull}) {
    final hip = Offset(cx, fy - 40);
    final sh = Offset(cx, fy - 135);
    c.drawLine(hip, sh, body);
    c.drawLine(hip, Offset(cx + 70, fy - 40), body);
    c.drawLine(Offset(cx + 70, fy - 40), Offset(cx + 70, fy), body);
    c.drawCircle(Offset(cx, sh.dy - 24), 17, head);
    final hand = _lerp(Offset(sh.dx + 95, sh.dy - 20), Offset(sh.dx + 20, sh.dy + 40));
    _arm(c, sh, hand, 48);
    c.drawLine(Offset(sh.dx + 110, sh.dy - 60), hand, gear..strokeWidth = 3);
    gear.strokeWidth = 8;
    c.drawLine(Offset(hand.dx, hand.dy - 14), Offset(hand.dx, hand.dy + 14), gear);
  }

  void _legPress(Canvas c, double cx, double fy) {
    final hip = Offset(cx - 40, fy - 40);
    final sh = Offset(cx - 100, fy - 90);
    c.drawLine(sh, hip, body);
    c.drawCircle(Offset(sh.dx - 18, sh.dy - 12), 16, head);
    final foot = _lerp(Offset(cx + 5, fy - 70), Offset(cx + 100, fy - 130));
    final knee = Offset.lerp(Offset(cx + 20, fy - 115), Offset(cx + 50, fy - 90), t)!;
    c.drawLine(hip, knee, limb);
    c.drawLine(knee, foot, limb);
    c.drawLine(Offset(foot.dx, foot.dy - 30), Offset(foot.dx, foot.dy + 30), gear);
  }

  void _lyingFront(Canvas c, double cx, double fy) {
    final hip = Offset(cx, fy - 40);
    c.drawLine(Offset(cx - 110, fy - 40), hip, body);
    c.drawCircle(Offset(cx - 130, fy - 44), 16, head);
    final knee = Offset(cx + 60, fy - 40);
    c.drawLine(hip, knee, body);
    final foot = _lerp(Offset(knee.dx + 55, knee.dy), Offset(knee.dx + 5, knee.dy - 70));
    c.drawLine(knee, foot, limb);
  }

  void _calf(Canvas c, double cx, double fy) {
    final lift = 18 * t;
    final hip = Offset(cx, fy - 105 - lift);
    final sh = Offset(cx, fy - 195 - lift);
    c.drawLine(Offset(cx - 14, fy - lift), hip, body);
    c.drawLine(Offset(cx + 14, fy - lift), hip, body);
    c.drawLine(hip, sh, body);
    c.drawCircle(Offset(cx, sh.dy - 24), 17, head);
    c.drawLine(sh, Offset(cx - 26, sh.dy + 80), limb);
    c.drawLine(sh, Offset(cx + 26, sh.dy + 80), limb);
  }

  void _crunch(Canvas c, double cx, double fy) {
    final hip = Offset(cx, fy - 14);
    final knee = Offset(cx + 70, fy - 70);
    c.drawLine(hip, knee, body);
    c.drawLine(knee, Offset(cx + 120, fy - 14), body);
    final sh = Offset.lerp(Offset(cx - 110, fy - 14), Offset(cx - 70, fy - 90), t)!;
    c.drawLine(hip, sh, body);
    final hd = Offset(sh.dx - 14 * (1 - t) - 4, sh.dy - 20 + 12 * (1 - t));
    c.drawCircle(hd, 16, head);
    c.drawLine(sh, Offset(sh.dx + 30, sh.dy - 14), limb);
  }

  void _plank(Canvas c, double cx, double fy) {
    final wob = 3 * math.sin(t * math.pi);
    final sh = Offset(cx - 90, fy - 70 - wob);
    final foot = Offset(cx + 110, fy - 6);
    c.drawLine(sh, foot, body);
    c.drawCircle(Offset(sh.dx - 22, sh.dy - 6), 16, head);
    c.drawLine(sh, Offset(sh.dx + 6, fy - 4), limb);
    c.drawLine(Offset(sh.dx + 6, fy - 4), Offset(sh.dx + 40, fy - 4), limb);
  }

  void _deadBug(Canvas c, double cx, double fy) {
    final hip = Offset(cx, fy - 14);
    final sh = Offset(cx - 100, fy - 14);
    c.drawLine(sh, hip, body);
    c.drawCircle(Offset(sh.dx - 22, sh.dy - 4), 16, head);
    // right arm and left leg go out, left arm and right leg come in, then swap.
    final a1 = _lerp(Offset(sh.dx + 10, sh.dy - 80), Offset(sh.dx - 60, sh.dy - 10));
    final a2 = _lerp(Offset(sh.dx - 60, sh.dy - 10), Offset(sh.dx + 10, sh.dy - 80));
    c.drawLine(sh, a1, limb);
    c.drawLine(sh, a2, limb);
    final l1 = _lerp(Offset(hip.dx + 50, hip.dy - 70), Offset(hip.dx + 110, hip.dy - 10));
    final l2 = _lerp(Offset(hip.dx + 110, hip.dy - 10), Offset(hip.dx + 50, hip.dy - 70));
    c.drawLine(hip, l1, limb);
    c.drawLine(hip, l2, limb);
  }

  @override
  bool shouldRepaint(_FigurePainter o) => o.t != t || o.move != move;
}
