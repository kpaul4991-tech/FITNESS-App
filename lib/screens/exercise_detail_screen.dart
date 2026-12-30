import 'dart:async';
import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';
import '../widgets.dart';
import '../plan_data.dart';

class ExerciseDetailScreen extends StatefulWidget {
  final Exercise exercise;
  final int exIndex;
  final bool isToday;
  const ExerciseDetailScreen({
    super.key,
    required this.exercise,
    required this.exIndex,
    required this.isToday,
  });
  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  Timer? _t;
  int restLeft = 0;
  static const restTotal = 60;

  void _startRest() {
    _t?.cancel();
    setState(() => restLeft = restTotal);
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      if (restLeft <= 1) {
        t.cancel();
        setState(() => restLeft = 0);
      } else {
        setState(() => restLeft--);
      }
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  String _tip(String n) {
    final s = n.toLowerCase();
    if (s.contains('press')) {
      return 'Keep your back flat and feet on the floor. Lower slowly, then push up without locking your elbows.';
    }
    if (s.contains('pulldown') || s.contains('row')) {
      return 'Pull with your elbows, not your hands. Squeeze your shoulder blades together at the end.';
    }
    if (s.contains('curl')) {
      return 'Keep your elbows close to your body. Lift slowly and lower for a count of two.';
    }
    if (s.contains('raise')) {
      return 'Use light weight. Lift to shoulder height and lower with control, no swinging.';
    }
    if (s.contains('extension') || s.contains('pushdown')) {
      return 'Keep your upper arms still. Move only your forearms and squeeze at the end.';
    }
    if (s.contains('plank') || s.contains('crunch') || s.contains('dead bug')) {
      return 'Keep your core tight and breathe steadily. Do not let your lower back arch.';
    }
    return 'Move slowly, control the weight on the way down, and breathe out as you push or pull.';
  }

  List<String> _muscles(String n) {
    final s = n.toLowerCase();
    if (s.contains('chest') || s.contains('pec') || s.contains('incline')) {
      return ['Chest', 'Triceps', 'Front shoulders'];
    }
    if (s.contains('pulldown') || s.contains('row')) {
      return ['Back', 'Biceps', 'Rear shoulders'];
    }
    if (s.contains('curl')) return ['Biceps', 'Forearms'];
    if (s.contains('tricep') || s.contains('overhead') || s.contains('pushdown')) {
      return ['Triceps'];
    }
    if (s.contains('shoulder') || s.contains('lateral')) {
      return ['Shoulders', 'Triceps'];
    }
    if (s.contains('leg') || s.contains('calf')) {
      return ['Quads', 'Hamstrings', 'Calves'];
    }
    return ['Core', 'Abs'];
  }

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercise;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          return ListView(
            children: [
              Stack(
                children: [
                  Container(
                    height: 220,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.green.withOpacity(0.45),
                          const Color(0xFF1B2A12),
                          AppColors.bg,
                        ],
                      ),
                    ),
                    child: const Center(
                      child: Icon(Icons.fitness_center_rounded,
                          size: 84, color: Colors.white70),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeIn(
                      child: Text(ex.name,
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(height: 6),
                    Text('${ex.sets} sets  -  ${ex.reps} reps  -  60 sec rest',
                        style: const TextStyle(color: AppColors.muted)),
                    const SizedBox(height: 16),
                    FadeIn(
                      delayMs: 80,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: cardDeco(),
                        child: Row(
                          children: [
                            RingProgress(
                              value: restLeft / restTotal,
                              size: 84,
                              stroke: 8,
                              color: AppColors.blue,
                              child: Text(restLeft == 0 ? 'Rest' : '$restLeft',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Rest timer',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 8),
                                  GreenButton(
                                      label: 'Start rest',
                                      icon: Icons.timer_rounded,
                                      onTap: _startRest),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FadeIn(
                      delayMs: 160,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: cardDeco(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Sets',
                                style:
                                    TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 10,
                              children: List.generate(ex.sets, (s) {
                                final done = widget.isToday &&
                                    store.doneSets
                                        .contains('${widget.exIndex}|$s');
                                return Tap(
                                  onTap: widget.isToday
                                      ? () {
                                          store.toggleSet(widget.exIndex, s);
                                          if (!done) _startRest();
                                        }
                                      : null,
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 220),
                                    width: 52,
                                    height: 52,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: done
                                          ? AppColors.green
                                          : AppColors.card2,
                                      border: Border.all(
                                          color: done
                                              ? AppColors.green
                                              : const Color(0xFF2C322F)),
                                    ),
                                    child: done
                                        ? const Icon(Icons.check,
                                            color: Colors.black)
                                        : Text('${s + 1}',
                                            style: const TextStyle(
                                                color: AppColors.muted)),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FadeIn(
                      delayMs: 240,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: cardDeco(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Instructions',
                                style:
                                    TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 8),
                            Text(_tip(ex.name),
                                style: const TextStyle(
                                    color: AppColors.muted, height: 1.4)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FadeIn(
                      delayMs: 320,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: cardDeco(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Muscles worked',
                                style:
                                    TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _muscles(ex.name)
                                  .map((m) => Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: AppColors.green
                                              .withOpacity(0.15),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        child: Text(m,
                                            style: const TextStyle(
                                                color: AppColors.green,
                                                fontSize: 13)),
                                      ))
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
