import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';
import '../widgets.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            title: const Text('Reminders'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              _item(context, 'Water', 'Every 2 hours', Icons.water_drop_rounded,
                  store.remWater, (v) => store.setReminder('water', v)),
              _item(context, 'Workout time', 'Daily reminder', Icons.fitness_center_rounded,
                  store.remWorkout, (v) => store.setReminder('workout', v)),
              _item(context, 'Log meals', 'After every meal', Icons.restaurant_rounded,
                  store.remMeals, (v) => store.setReminder('meals', v)),
            ],
          ),
        );
      },
    );
  }

  Widget _item(BuildContext c, String t, String s, IconData i, bool on,
      void Function(bool) f) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: cardDeco(),
      child: Row(
        children: [
          Icon(i, color: AppColors.green),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(s,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.muted)),
              ],
            ),
          ),
          Switch(
            value: on,
            activeColor: AppColors.green,
            onChanged: f,
          ),
        ],
      ),
    );
  }
}
