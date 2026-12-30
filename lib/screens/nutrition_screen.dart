import 'package:flutter/material.dart';
import '../main.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'food_detail_screen.dart';

class FoodItem {
  final String name;
  final int kcal, p, c, f, fibre, health, vitC, iron, calcium;
  const FoodItem(this.name, this.kcal, this.p, this.c, this.f,
      {this.fibre = 2,
      this.health = 80,
      this.vitC = 20,
      this.iron = 15,
      this.calcium = 10});
}

const foodList = <FoodItem>[
  FoodItem('Overnight oats and berries', 340, 14, 52, 9, fibre: 8, health: 88, vitC: 30, iron: 18, calcium: 20),
  FoodItem('Greek yogurt and honey', 180, 17, 19, 4, fibre: 0, health: 82, vitC: 2, iron: 2, calcium: 22),
  FoodItem('Grilled chicken power bowl', 585, 48, 54, 18, fibre: 11, health: 88, vitC: 62, iron: 34, calcium: 22),
  FoodItem('Boiled eggs (2)', 156, 12, 1, 10, fibre: 0, health: 78, vitC: 0, iron: 12, calcium: 6),
  FoodItem('Rice and dal', 420, 14, 78, 6, fibre: 9, health: 80, vitC: 8, iron: 28, calcium: 10),
  FoodItem('Roti (2) and sabzi', 320, 9, 52, 8, fibre: 7, health: 79, vitC: 25, iron: 20, calcium: 8),
  FoodItem('Paneer bhurji', 290, 18, 6, 21, fibre: 1, health: 76, vitC: 12, iron: 8, calcium: 40),
  FoodItem('Banana', 105, 1, 27, 0, fibre: 3, health: 85, vitC: 17, iron: 2, calcium: 1),
  FoodItem('Almonds, raw', 164, 6, 6, 14, fibre: 4, health: 86, vitC: 0, iron: 6, calcium: 8),
  FoodItem('Protein smoothie', 250, 25, 20, 6, fibre: 3, health: 84, vitC: 15, iron: 10, calcium: 25),
  FoodItem('Miso salmon and greens', 520, 38, 22, 28, fibre: 5, health: 90, vitC: 40, iron: 14, calcium: 12),
  FoodItem('Cottage cheese', 120, 14, 4, 5, fibre: 0, health: 80, vitC: 0, iron: 1, calcium: 14),
];

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});
  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  static const slots = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];
  int dayTab = 1; // 0 yesterday, 1 today, 2 tomorrow

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final p = store.protein.toDouble();
        final c = store.carbs.toDouble();
        final f = store.fat.toDouble();
        final left = (store.calorieGoal - store.eaten).clamp(0, 99999);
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
                    onTap: () => _addSheet(context, 'Breakfast')),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: List.generate(3, (i) {
                const t = ['Yesterday', 'Today', 'Tomorrow'];
                final on = dayTab == i;
                return Expanded(
                  child: Tap(
                    onTap: () => setState(() => dayTab = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: on ? AppColors.green : AppColors.card,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(t[i],
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: on ? Colors.black : AppColors.text)),
                    ),
                  ),
                );
              }),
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
                          Text('$left',
                              style: const TextStyle(
                                  fontSize: 28, fontWeight: FontWeight.w800)),
                          const Text('KCAL LEFT',
                              style: TextStyle(
                                  fontSize: 10, color: AppColors.muted)),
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
              delayMs: 80,
              child: Row(
                children: [
                  _tool(Icons.qr_code_scanner_rounded, 'Scan food', () => _soon(context, 'Scan food')),
                  _tool(Icons.search_rounded, 'Search', () => _addSheet(context, 'Snack')),
                  _tool(Icons.mic_rounded, 'Voice log', () => _soon(context, 'Voice log')),
                ],
              ),
            ),
            const SizedBox(height: 14),
            FadeIn(
              delayMs: 140,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: cardDeco(),
                      child: Row(
                        children: [
                          DonutChart(
                            size: 76,
                            values: [p, c, f],
                            colors: const [
                              AppColors.protein,
                              AppColors.carbs,
                              AppColors.fat
                            ],
                          ),
                          const SizedBox(width: 10),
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
            for (final s in slots) _slotSection(context, s),
          ],
        );
      },
    );
  }

  void _soon(BuildContext context, String t) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: AppColors.card2,
      content: Text('$t: pick food from Search for now'),
    ));
  }

  Widget _tool(IconData i, String t, VoidCallback f) => Expanded(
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

  Widget _slotSection(BuildContext context, String slot) {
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
            Tap(
              onTap: () => _addSheet(context, slot),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: cardDeco(),
                child: const Row(
                  children: [
                    Icon(Icons.add, color: AppColors.muted),
                    SizedBox(width: 10),
                    Text('Nothing logged yet',
                        style: TextStyle(color: AppColors.muted)),
                  ],
                ),
              ),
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

  void _addSheet(BuildContext context, String startSlot) {
    String slot = startSlot;
    String q = '';
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final shown = foodList
              .where((f) => f.name.toLowerCase().contains(q.toLowerCase()))
              .toList();
          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.75,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Add food',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 10),
                    TextField(
                      onChanged: (v) => setS(() => q = v),
                      decoration: InputDecoration(
                        hintText: 'Search foods',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: AppColors.card2,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: slots
                          .map((s) => ChoiceChip(
                                label: Text(s),
                                selected: slot == s,
                                selectedColor: AppColors.green,
                                labelStyle: TextStyle(
                                    color: slot == s
                                        ? Colors.black
                                        : AppColors.text),
                                onSelected: (_) => setS(() => slot = s),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView(
                        children: shown
                            .map((f) => ListTile(
                                  title: Text(f.name),
                                  subtitle: Text(
                                      '${f.kcal} kcal  P ${f.p}  C ${f.c}  F ${f.f}',
                                      style: const TextStyle(
                                          color: AppColors.muted)),
                                  trailing: const Icon(Icons.chevron_right,
                                      color: AppColors.green),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) => FoodDetailScreen(
                                                food: f, slot: slot)));
                                  },
                                ))
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
