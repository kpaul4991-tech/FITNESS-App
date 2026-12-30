import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';
import '../widgets.dart';
import '../plan_data.dart';
import '../exercise_anim.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});
  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  late int selected = DateTime.now().weekday - 1;

  @override
  Widget build(BuildContext context) {
    final plan = weekPlan[selected];
    final isToday = selected == DateTime.now().weekday - 1;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text('Workouts',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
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
              key: ValueKey(selected),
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
                    Text(plan.rest ? 'Wednesday is rest' : '${plan.exercises.length} exercises',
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
            for (int e = 0; e < plan.exercises.length; e++)
              FadeIn(
                key: ValueKey('$selected-$e'),
                delayMs: e * 50,
                child: _exerciseCard(plan.exercises[e], e, isToday),
              ),
          ],
        );
      },
    );
  }

  Widget _exerciseCard(Exercise ex, int e, bool isToday) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: 300,
                      height: 220,
                      child: ExerciseAnim(name: ex.name, height: 220),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(ex.name,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700)),
              ),
              Text('${ex.sets} x ${ex.reps}',
                  style: const TextStyle(color: AppColors.green)),
            ],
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
