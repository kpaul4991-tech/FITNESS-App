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

String keyFor(DateTime d) => '${d.year}-${d.month}-${d.day}';
String todayKey() => keyFor(DateTime.now());

class Store extends ChangeNotifier {
  SharedPreferences? _p;
  final Set<String> doneSets = {};
  final List<MealItem> meals = [];
  int waterMl = 0;
  int calorieGoal = 2200;
  int waterGoal = 2400;
  String userName = 'Kanai';
  double weightKg = 0;
  double heightCm = 0;
  bool remWater = true;
  bool remWorkout = true;
  bool remMeals = false;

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
    calorieGoal = _p!.getInt('calGoal') ?? 2200;
    waterGoal = _p!.getInt('waterGoal') ?? 2400;
    userName = _p!.getString('name') ?? 'Kanai';
    weightKg = _p!.getDouble('weight') ?? 0;
    heightCm = _p!.getDouble('height') ?? 0;
    remWater = _p!.getBool('remWater') ?? true;
    remWorkout = _p!.getBool('remWorkout') ?? true;
    remMeals = _p!.getBool('remMeals') ?? false;
    notifyListeners();
  }

  void _save() {
    final k = todayKey();
    _p?.setStringList('sets_$k', doneSets.toList());
    _p?.setInt('water_$k', waterMl);
    _p?.setString('meals_$k', jsonEncode(meals.map((e) => e.toJson()).toList()));
    // Daily summary used by the Progress graphs.
    _p?.setInt('kcal_$k', eaten);
    _p?.setInt('setsDay_$k', doneSets.length);
    final days = _p?.getStringList('activeDays') ?? [];
    if (doneSets.isNotEmpty && !days.contains(k)) {
      days.add(k);
      _p?.setStringList('activeDays', days);
    }
    if (doneSets.isEmpty && days.contains(k)) {
      days.remove(k);
      _p?.setStringList('activeDays', days);
    }
  }

  // ---- today ----
  bool isDone(int ex, int set) => doneSets.contains('$ex|$set');

  void toggleSet(int ex, int set) {
    final key = '$ex|$set';
    final added = !doneSets.remove(key);
    if (added) {
      doneSets.add(key);
      _p?.setInt('totalSets', totalSetsEver + 1);
    } else {
      _p?.setInt('totalSets', (totalSetsEver - 1).clamp(0, 999999));
    }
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

  // ---- history for Progress ----
  // Last 7 days, oldest first, ending today.
  List<DateTime> get last7 {
    final now = DateTime.now();
    return List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));
  }

  List<double> kcalHistory() => last7.map((d) {
        if (keyFor(d) == todayKey()) return eaten.toDouble();
        return (_p?.getInt('kcal_${keyFor(d)}') ?? 0).toDouble();
      }).toList();

  List<double> setsHistory() => last7.map((d) {
        if (keyFor(d) == todayKey()) return doneSets.length.toDouble();
        return (_p?.getInt('setsDay_${keyFor(d)}') ?? 0).toDouble();
      }).toList();

  List<String> get activeDays => _p?.getStringList('activeDays') ?? [];
  int get totalWorkouts => activeDays.length;
  int get totalSetsEver => _p?.getInt('totalSets') ?? 0;
  // Rough estimate: about 8 kcal burned per set.
  int get totalBurned => totalSetsEver * 8;

  int get workoutsThisWeek {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    int n = 0;
    for (int i = 0; i < 7; i++) {
      final d = monday.add(Duration(days: i));
      if (activeDays.contains(keyFor(d))) n++;
    }
    return n;
  }

  // ---- settings ----
  void setName(String n) {
    userName = n;
    _p?.setString('name', n);
    notifyListeners();
  }

  void setGoals(int cal, int water) {
    calorieGoal = cal;
    waterGoal = water;
    _p?.setInt('calGoal', cal);
    _p?.setInt('waterGoal', water);
    notifyListeners();
  }

  void setMeasure(double w, double h) {
    weightKg = w;
    heightCm = h;
    _p?.setDouble('weight', w);
    _p?.setDouble('height', h);
    notifyListeners();
  }

  void setReminder(String which, bool v) {
    if (which == 'water') remWater = v;
    if (which == 'workout') remWorkout = v;
    if (which == 'meals') remMeals = v;
    _p?.setBool('remWater', remWater);
    _p?.setBool('remWorkout', remWorkout);
    _p?.setBool('remMeals', remMeals);
    notifyListeners();
  }
}
