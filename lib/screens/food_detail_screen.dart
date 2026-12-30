import 'package:flutter/material.dart';
import '../main.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'nutrition_screen.dart';

class FoodDetailScreen extends StatefulWidget {
  final FoodItem food;
  final String slot;
  const FoodDetailScreen({super.key, required this.food, required this.slot});
  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  int servings = 1;

  @override
  Widget build(BuildContext context) {
    final f = widget.food;
    final kcal = f.kcal * servings;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: ListView(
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
                      AppColors.green.withOpacity(0.55),
                      const Color(0xFF1B2A12),
                      AppColors.bg,
                    ],
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.restaurant_rounded,
                      size: 80, color: Colors.white70),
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
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(f.name,
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w800)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.green.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('${f.health}\nHEALTH',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.green,
                                fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                FadeIn(
                  delayMs: 80,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: cardDeco(),
                    child: Row(
                      children: [
                        Column(
                          children: [
                            const Icon(Icons.local_fire_department,
                                color: AppColors.carbs),
                            Text('$kcal',
                                style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800)),
                            const Text('kcal',
                                style: TextStyle(
                                    fontSize: 11, color: AppColors.muted)),
                          ],
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(children: [
                            _m('Protein', f.p * servings, 60, AppColors.protein),
                            _m('Carbs', f.c * servings, 100, AppColors.carbs),
                            _m('Fat', f.f * servings, 40, AppColors.fat),
                            _m('Fibre', f.fibre * servings, 15, AppColors.green),
                          ]),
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
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Servings',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        Row(
                          children: [
                            _round(Icons.remove, () {
                              if (servings > 1) setState(() => servings--);
                            }),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Text('$servings',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800)),
                            ),
                            _round(Icons.add, () => setState(() => servings++)),
                          ],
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
                        const Text('VITAMINS AND MINERALS',
                            style: TextStyle(
                                fontSize: 11, color: AppColors.muted)),
                        const SizedBox(height: 10),
                        _v('Vitamin C', f.vitC),
                        _v('Iron', f.iron),
                        _v('Calcium', f.calcium),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                GreenButton(
                  label: 'Add to ${widget.slot}',
                  icon: Icons.add,
                  onTap: () {
                    store.addMeal(MealItem(
                        servings > 1 ? '${f.name} x$servings' : f.name,
                        widget.slot,
                        kcal,
                        f.p * servings,
                        f.c * servings,
                        f.f * servings));
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _round(IconData i, VoidCallback f) => Tap(
        onTap: f,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: AppColors.card2, borderRadius: BorderRadius.circular(10)),
          child: Icon(i, size: 18, color: AppColors.green),
        ),
      );

  Widget _m(String n, int v, int goal, Color c) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(n,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.muted)),
                Text('$v g', style: const TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 3),
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: (v / goal).clamp(0.0, 1.0)),
                duration: const Duration(milliseconds: 700),
                builder: (c2, x, _) => LinearProgressIndicator(
                  value: x,
                  minHeight: 5,
                  backgroundColor: const Color(0xFF232826),
                  color: c,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _v(String n, int pct) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            SizedBox(width: 80, child: Text(n)),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: pct / 100),
                  duration: const Duration(milliseconds: 800),
                  builder: (c2, x, _) => LinearProgressIndicator(
                    value: x,
                    minHeight: 6,
                    backgroundColor: const Color(0xFF232826),
                    color: AppColors.green,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text('$pct%',
                style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          ],
        ),
      );
}
