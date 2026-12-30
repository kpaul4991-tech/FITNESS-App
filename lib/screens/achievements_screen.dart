import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';
import '../widgets.dart';

class Achievement {
  final String title, desc;
  final IconData icon;
  final bool Function() done;
  final double Function() progress;
  const Achievement(this.title, this.desc, this.icon, this.done, this.progress);
}

final achievementList = <Achievement>[
  Achievement('First Workout', 'Complete your first workout', Icons.emoji_events_rounded,
      () => store.totalSetsEver >= 1, () => (store.totalSetsEver / 1).clamp(0.0, 1.0)),
  Achievement('Week Warrior', 'Finish 5 workouts in a week', Icons.local_fire_department_rounded,
      () => store.workoutsThisWeek >= 5, () => (store.workoutsThisWeek / 5).clamp(0.0, 1.0)),
  Achievement('Consistency King', 'Complete 20 workouts', Icons.workspace_premium_rounded,
      () => store.totalWorkouts >= 20, () => (store.totalWorkouts / 20).clamp(0.0, 1.0)),
  Achievement('Calorie Crusher', 'Burn 3000 kcal in total', Icons.bolt_rounded,
      () => store.totalBurned >= 3000, () => (store.totalBurned / 3000).clamp(0.0, 1.0)),
  Achievement('Hydration Hero', 'Drink 2.4 L water in a day', Icons.water_drop_rounded,
      () => store.waterMl >= store.waterGoal, () => (store.waterMl / store.waterGoal).clamp(0.0, 1.0)),
  Achievement('Set Master', 'Complete 200 sets', Icons.fitness_center_rounded,
      () => store.totalSetsEver >= 200, () => (store.totalSetsEver / 200).clamp(0.0, 1.0)),
];

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});
  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  int filter = 0; // 0 all, 1 completed, 2 in progress
  static const filters = ['All', 'Completed', 'In progress'];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final all = achievementList;
        final doneCount = all.where((a) => a.done()).length;
        final shown = all.where((a) {
          if (filter == 1) return a.done();
          if (filter == 2) return !a.done();
          return true;
        }).toList();
        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            title: const Text('Achievements'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              FadeIn(
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: cardDeco(),
                  child: Row(
                    children: [
                      RingProgress(
                        value: doneCount / all.length,
                        size: 100,
                        stroke: 10,
                        child: Text('$doneCount',
                            style: const TextStyle(
                                fontSize: 28, fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Overall progress',
                                style: TextStyle(color: AppColors.muted)),
                            const SizedBox(height: 4),
                            Text('$doneCount of ${all.length} unlocked',
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: List.generate(filters.length, (i) {
                  final on = filter == i;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Tap(
                      onTap: () => setState(() => filter = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 9),
                        decoration: BoxDecoration(
                          color: on ? AppColors.green : AppColors.card,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(filters[i],
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: on ? Colors.black : AppColors.text)),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 14),
              for (int i = 0; i < shown.length; i++)
                FadeIn(
                  delayMs: i * 60,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: cardDeco(),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: shown[i].done()
                                ? AppColors.green.withOpacity(0.2)
                                : AppColors.card2,
                          ),
                          child: Icon(shown[i].icon,
                              color: shown[i].done()
                                  ? AppColors.green
                                  : AppColors.muted),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(shown[i].title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Text(shown[i].desc,
                                  style: const TextStyle(
                                      fontSize: 12, color: AppColors.muted)),
                              if (!shown[i].done()) ...[
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: TweenAnimationBuilder<double>(
                                    tween: Tween(
                                        begin: 0, end: shown[i].progress()),
                                    duration:
                                        const Duration(milliseconds: 700),
                                    builder: (c, v, _) =>
                                        LinearProgressIndicator(
                                      value: v,
                                      minHeight: 6,
                                      backgroundColor:
                                          const Color(0xFF232826),
                                      color: AppColors.green,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (shown[i].done())
                          const Icon(Icons.check_circle,
                              color: AppColors.green),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
