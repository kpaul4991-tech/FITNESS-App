import 'package:flutter/material.dart';
import '../main.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class FoodItem {
  final String name;
  final int kcal, p, c, f;
  const FoodItem(this.name, this.kcal, this.p, this.c, this.f);
}

const foodList = <FoodItem>[
  FoodItem('Overnight oats and berries', 340, 14, 52, 9),
  FoodItem('Greek yogurt and honey', 180, 17, 19, 4),
  FoodItem('Grilled chicken power bowl', 585, 48, 54, 18),
  FoodItem('Boiled eggs (2)', 156, 12, 1, 10),
  FoodItem('Rice and dal', 420, 14, 78, 6),
  FoodItem('Roti (2) and sabzi', 320, 9, 52, 8),
  FoodItem('Paneer bhurji', 290, 18, 6, 21),
  FoodItem('Banana', 105, 1, 27, 0),
  FoodItem('Almonds, raw', 164, 6, 6, 14),
  FoodItem('Protein smoothie', 250, 25, 20, 6),
];

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});
  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  static const slots = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final p = store.protein.toDouble();
        final c = store.carbs.toDouble();
        final f = store.fat.toDouble();
        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Nutrition',
                    style:
                        TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                GreenButton(
                    label: 'Add',
                    icon: Icons.add,
                    onTap: () => _addSheet(context)),
              ],
            ),
            const SizedBox(height: 14),
            FadeIn(
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: cardDeco(),
                child: Row(
                  children: [
                    RingProgress(
                      value: store.eaten / store.calorieGoal,
                      size: 120,
                      stroke: 11,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${store.eaten}',
                              style: const TextStyle(
                                  fontSize: 26, fontWeight: FontWeight.w800)),
                          Text('/ ${store.calorieGoal}',
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.muted)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        children: [
                          _bar('Protein', store.protein, 140, AppColors.protein),
                          _bar('Carbs', store.carbs, 220, AppColors.carbs),
                          _bar('Fat', store.fat, 73, AppColors.fat),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            FadeIn(
              delayMs: 100,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: cardDeco(),
                      child: Row(
                        children: [
                          DonutChart(
                            size: 80,
                            values: [p, c, f],
                            colors: const [
                              AppColors.protein,
                              AppColors.carbs,
                              AppColors.fat
                            ],
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text('Macro split',
                                style: TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: _waterCard()),
                ],
              ),
            ),
            const SizedBox(height: 18),
            for (final s in slots) _slotSection(s),
          ],
        );
      },
    );
  }

  Widget _bar(String n, int v, int goal, Color col) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(n,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.muted)),
                Text('$v / ${goal}g', style: const TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: (v / goal).clamp(0.0, 1.0)),
                duration: const Duration(milliseconds: 700),
                builder: (c, x, _) => LinearProgressIndicator(
                  value: x,
                  minHeight: 6,
                  backgroundColor: const Color(0xFF232826),
                  color: col,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _waterCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Water', style: TextStyle(color: AppColors.muted)),
          const SizedBox(height: 4),
          Text('${(store.waterMl / 1000).toStringAsFixed(1)} / ${(store.waterGoal / 1000).toStringAsFixed(1)} L',
              style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(
                  begin: 0,
                  end: (store.waterMl / store.waterGoal).clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 700),
              builder: (c, x, _) => LinearProgressIndicator(
                value: x,
                minHeight: 8,
                backgroundColor: const Color(0xFF232826),
                color: AppColors.blue,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Tap(
            onTap: () => store.addWater(300),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.blue.withOpacity(0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text('+ 300 ml',
                  style: TextStyle(
                      color: AppColors.blue, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _slotSection(String slot) {
    final items = <int>[];
    for (int i = 0; i < store.meals.length; i++) {
      if (store.meals[i].slot == slot) items.add(i);
    }
    final total = items.fold<int>(0, (a, i) => a + store.meals[i].kcal);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(slot,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 16)),
              Text('$total kcal',
                  style: const TextStyle(color: AppColors.muted)),
            ],
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: cardDeco(),
              child: const Text('Nothing logged yet',
                  style: TextStyle(color: AppColors.muted)),
            ),
          for (final i in items)
            FadeIn(
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: cardDeco(),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(store.meals[i].name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(
                              'P ${store.meals[i].protein}  C ${store.meals[i].carbs}  F ${store.meals[i].fat}',
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.muted)),
                        ],
                      ),
                    ),
                    Text('${store.meals[i].kcal}',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(width: 8),
                    Tap(
                      onTap: () => store.removeMeal(i),
                      child: const Icon(Icons.close,
                          size: 18, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _addSheet(BuildContext context) {
    String slot = 'Breakfast';
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.72,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Add food',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: slots
                      .map((s) => ChoiceChip(
                            label: Text(s),
                            selected: slot == s,
                            selectedColor: AppColors.green,
                            labelStyle: TextStyle(
                                color: slot == s ? Colors.black : AppColors.text),
                            onSelected: (_) => setS(() => slot = s),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView(
                    children: foodList
                        .map((f) => ListTile(
                              title: Text(f.name),
                              subtitle: Text(
                                  '${f.kcal} kcal  P ${f.p}  C ${f.c}  F ${f.f}',
                                  style: const TextStyle(
                                      color: AppColors.muted)),
                              trailing: const Icon(Icons.add_circle,
                                  color: AppColors.green),
                              onTap: () {
                                store.addMeal(MealItem(
                                    f.name, slot, f.kcal, f.p, f.c, f.f));
                                Navigator.pop(ctx);
                              },
                            ))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
