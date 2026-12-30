import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';
import '../widgets.dart';
import '../plan_data.dart';

class HomeScreen extends StatelessWidget {
  final void Function(int) onGo;
  const HomeScreen({super.key, required this.onGo});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final dayIdx = DateTime.now().weekday - 1; // Monday = 0
        final today = weekPlan[dayIdx];
        final h = DateTime.now().hour;
        final greet = h < 12 ? 'Good morning' : (h < 17 ? 'Good afternoon' : 'Good evening');
        final total = today.exercises.fold<int>(0, (a, e) => a + e.sets);
        final done = store.doneSets.length;
        final pct = total == 0 ? 0.0 : done / total;
        final left = (store.calorieGoal - store.eaten).clamp(0, 99999);

        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            FadeIn(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$greet, Kanai',
                            style: const TextStyle(
                                fontSize: 24, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        const Text('Ready to crush your goals today?',
                            style: TextStyle(color: AppColors.muted)),
                      ],
                    ),
                  ),
                  const CircleAvatar(
                    backgroundColor: AppColors.card2,
                    child: Icon(Icons.person, color: AppColors.green),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            FadeIn(
              delayMs: 80,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: cardDeco(),
                child: Row(
                  children: [
                    RingProgress(
                      value: store.eaten / store.calorieGoal,
                      size: 130,
                      stroke: 12,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('$left',
                              style: const TextStyle(
                                  fontSize: 30, fontWeight: FontWeight.w800)),
                          const Text('KCAL LEFT',
                              style: TextStyle(
                                  fontSize: 10, color: AppColors.muted)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        children: [
                          _stat('Eaten', '${store.eaten}'),
                          _stat('Goal', '${store.calorieGoal}'),
                          _stat('Water', '${(store.waterMl / 1000).toStringAsFixed(1)} L'),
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
                padding: const EdgeInsets.all(18),
                decoration: cardDeco(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Today's workout",
                        style: TextStyle(color: AppColors.muted)),
                    const SizedBox(height: 6),
                    Text(today.title,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                        today.rest
                            ? 'Rest and recover'
                            : '${today.exercises.length} exercises  -  $done of $total sets done',
                        style: const TextStyle(color: AppColors.muted)),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: pct),
                        duration: const Duration(milliseconds: 700),
                        builder: (c, v, _) => LinearProgressIndicator(
                          value: v,
                          minHeight: 8,
                          backgroundColor: const Color(0xFF232826),
                          color: AppColors.green,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (!today.rest)
                      GreenButton(
                          label: 'Start',
                          icon: Icons.play_arrow_rounded,
                          onTap: () => onGo(1)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            FadeIn(
              delayMs: 240,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: cardDeco(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Weekly progress',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 14),
                    BarChartW(
                      values: List.generate(7, (i) => weekPlan[i].rest ? 1.0 : (i <= dayIdx ? 5.0 : 2.0)),
                      labels: dayNames,
                      highlight: dayIdx,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            FadeIn(
              delayMs: 320,
              child: Row(
                children: [
                  _quick(Icons.fitness_center_rounded, 'Workouts', () => onGo(1)),
                  _quick(Icons.restaurant_rounded, 'Nutrition', () => onGo(2)),
                  _quick(Icons.bar_chart_rounded, 'Progress', () => onGo(3)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _stat(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k, style: const TextStyle(color: AppColors.muted)),
            Text(v, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      );

  Widget _quick(IconData i, String t, VoidCallback f) => Expanded(
        child: Tap(
          onTap: f,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: cardDeco(),
            child: Column(
              children: [
                Icon(i, color: AppColors.green),
                const SizedBox(height: 6),
                Text(t, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
      );
}
