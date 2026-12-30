import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MealItem {
  final String name;
  final String slot;
  final int kcal;
  final int protein;
  final int carbs;
  final int fat;
  MealItem(this.name, this.slot, this.kcal, this.protein, this.carbs, this.fat);

  Map<String, dynamic> toJson() => {
        'n': name, 's': slot, 'k': kcal, 'p': protein, 'c': carbs, 'f': fat
      };
  factory MealItem.fromJson(Map<String, dynamic> j) =>
      MealItem(j['n'], j['s'], j['k'], j['p'], j['c'], j['f']);
}

String todayKey() {
  final d = DateTime.now();
  return '${d.year}-${d.month}-${d.day}';
}

class Store extends ChangeNotifier {
  SharedPreferences? _p;
  // key: date, value: list of 'dayIndex|exerciseIndex|setIndex' done
  final Set<String> doneSets = {};
  final List<MealItem> meals = [];
  int waterMl = 0;
  int calorieGoal = 2200;
  int waterGoal = 2400;

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    final k = todayKey();
    doneSets.addAll(_p!.getStringList('sets_$k') ?? []);
    waterMl = _p!.getInt('water_$k') ?? 0;
    final m = _p!.getString('meals_$k');
    if (m != null) {
      for (final e in jsonDecode(m)) {
        meals.add(MealItem.fromJson(e));
      }
    }
    notifyListeners();
  }

  void _save() {
    final k = todayKey();
    _p?.setStringList('sets_$k', doneSets.toList());
    _p?.setInt('water_$k', waterMl);
    _p?.setString('meals_$k', jsonEncode(meals.map((e) => e.toJson()).toList()));
  }

  bool isDone(int ex, int set) => doneSets.contains('$ex|$set');

  void toggleSet(int ex, int set) {
    final key = '$ex|$set';
    if (!doneSets.remove(key)) doneSets.add(key);
    _save();
    notifyListeners();
  }

  void addMeal(MealItem m) {
    meals.add(m);
    _save();
    notifyListeners();
  }

  void removeMeal(int i) {
    meals.removeAt(i);
    _save();
    notifyListeners();
  }

  void addWater(int ml) {
    waterMl += ml;
    _save();
    notifyListeners();
  }

  int get eaten => meals.fold(0, (a, b) => a + b.kcal);
  int get protein => meals.fold(0, (a, b) => a + b.protein);
  int get carbs => meals.fold(0, (a, b) => a + b.carbs);
  int get fat => meals.fold(0, (a, b) => a + b.fat);
}
