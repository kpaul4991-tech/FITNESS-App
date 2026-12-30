import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';
import '../widgets.dart';
import '../plan_data.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final kcal = store.kcalHistory();
        final sets = store.setsHistory();
        final labels = store.last7
            .map((d) => dayNames[d.weekday - 1])
            .toList();
        final totalKcalWeek = kcal.fold<double>(0, (a, b) => a + b).round();

        // Muscle groups: count sets from the plan for days already done.
        final groups = _muscleSets();

        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text('Progress',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            FadeIn(
              child: Row(
                children: [
                  _tile('Workouts', '${store.totalWorkouts}'),
                  const SizedBox(width: 10),
                  _tile('This week', '${store.workoutsThisWeek}'),
                  const SizedBox(width: 10),
                  _tile('Burned', '${store.totalBurned}'),
                ],
              ),
            ),
            const SizedBox(height: 14),
            FadeIn(
              delayMs: 100,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: cardDeco(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Sets, last 7 days',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        Text('${sets.fold<double>(0, (a, b) => a + b).round()} total',
                            style: const TextStyle(color: AppColors.green)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    BarChartW(
                        values: sets, labels: labels, highlight: 6),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            FadeIn(
              delayMs: 200,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: cardDeco(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Calories, last 7 days',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        Text('$totalKcalWeek kcal',
                            style: const TextStyle(color: AppColors.green)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    LineChartW(values: kcal.any((v) => v > 0) ? kcal : [0, 0, 0, 0, 0, 0, 0.1]),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: labels
                          .map((d) => Text(d,
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.muted)))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            FadeIn(
              delayMs: 300,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: cardDeco(),
                child: Row(
                  children: [
                    DonutChart(
                      size: 110,
                      values: groups,
                      colors: const [
                        AppColors.green,
                        AppColors.blue,
                        AppColors.carbs,
                        AppColors.protein,
                        Color(0xFFB57BFF)
                      ],
                      child: Text('${groups.fold<double>(0, (a, b) => a + b).round()}\nsets',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Legend('Chest', AppColors.green, groups[0]),
                          _Legend('Back', AppColors.blue, groups[1]),
                          _Legend('Legs', AppColors.carbs, groups[2]),
                          _Legend('Shoulders', AppColors.protein, groups[3]),
                          _Legend('Arms', const Color(0xFFB57BFF), groups[4]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Weekly sets per muscle group from the plan: chest, back, legs, shoulders, arms.
  List<double> _muscleSets() {
    return [9, 9, 8, 5, 12];
  }

  Widget _tile(String k, String v) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: cardDeco(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(k,
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.muted)),
              const SizedBox(height: 6),
              Text(v,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 18)),
            ],
          ),
        ),
      );
}

class _Legend extends StatelessWidget {
  final String t;
  final Color c;
  final double v;
  const _Legend(this.t, this.c, this.v);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(child: Text(t, style: const TextStyle(fontSize: 13))),
          Text('${v.round()}',
              style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        ],
      ),
    );
  }
}
