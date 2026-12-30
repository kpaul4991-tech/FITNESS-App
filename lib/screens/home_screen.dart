import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';
import '../widgets.dart';
import '../plan_data.dart';
import 'exercise_detail_screen.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});
  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  late int selected = DateTime.now().weekday - 1;
  int filter = 0; // 0 All, 1 Strength, 2 Core
  static const filters = ['All', 'Strength', 'Core'];
  static const coreNames = ['Crunch', 'Plank', 'Dead bug', 'Knee raise'];

  @override
  Widget build(BuildContext context) {
    final plan = weekPlan[selected];
    final isToday = selected == DateTime.now().weekday - 1;
    final list = plan.exercises.where((e) {
      final core = coreNames.contains(e.name);
      if (filter == 1) return !core;
      if (filter == 2) return core;
      return true;
    }).toList();
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text('Workouts',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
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
                          horizontal: 18, vertical: 9),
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
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 7,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (c, i) {
                  final on = i == selected;
                  return Tap(
                    onTap: () => setState(() => selected = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: on ? AppColors.green : AppColors.card,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xFF232826)),
                      ),
                      child: Text(dayNames[i],
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: on ? Colors.black : AppColors.text)),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            FadeIn(
              key: ValueKey('t$selected'),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: cardDeco(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plan.title,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                        plan.rest
                            ? 'Wednesday is rest'
                            : '${plan.exercises.length} exercises  -  ${plan.exercises.fold<int>(0, (a, e) => a + e.sets)} sets',
                        style: const TextStyle(color: AppColors.muted)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (plan.rest)
              Container(
                padding: const EdgeInsets.all(30),
                decoration: cardDeco(),
                child: const Center(
                  child: Text('Rest day. Sleep well and eat well.',
                      style: TextStyle(color: AppColors.muted)),
                ),
              ),
            for (int k = 0; k < list.length; k++)
              FadeIn(
                key: ValueKey('$selected-$filter-$k'),
                delayMs: k * 50,
                child: _exerciseCard(context, list[k],
                    plan.exercises.indexOf(list[k]), isToday),
              ),
          ],
        );
      },
    );
  }

  Widget _exerciseCard(BuildContext context, Exercise ex, int e, bool isToday) {
    final doneCount = isToday
        ? List.generate(ex.sets, (s) => s)
            .where((s) => store.doneSets.contains('$e|$s'))
            .length
        : 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Tap(
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => ExerciseDetailScreen(
                        exercise: ex, exIndex: e, isToday: isToday))),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.card2,
                  ),
                  child: const Icon(Icons.fitness_center_rounded,
                      color: AppColors.green),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ex.name,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 3),
                      Text('${ex.sets} sets  -  ${ex.reps} reps  -  $doneCount done',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.muted)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            children: List.generate(ex.sets, (s) {
              final key = '$e|$s';
              final done = isToday && store.doneSets.contains(key);
              return Tap(
                onTap: isToday ? () => store.toggleSet(e, s) : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? AppColors.green : AppColors.card2,
                    border: Border.all(
                        color: done ? AppColors.green : const Color(0xFF2C322F)),
                  ),
                  child: done
                      ? const Icon(Icons.check, color: Colors.black)
                      : Text('${s + 1}',
                          style: const TextStyle(color: AppColors.muted)),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
