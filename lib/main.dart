import 'package:flutter/material.dart';

void main() => runApp(const FitFlowApp());

class FitFlowApp extends StatelessWidget {
  const FitFlowApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FitFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF050606),
        colorScheme: const ColorScheme.dark(primary: Color(0xFF8CFF3F)),
      ),
      home: const Shell(),
    );
  }
}

const green = Color(0xFF8CFF3F);
const card = Color(0xFF0E1110);
const line = Color(0xFF1E2620);

const Map<String, List<String>> plan = {
  'Mon': ['Chest press 3x10-12', 'Incline dumbbell press 3x10-12', 'Pec deck 3x10-12', 'Triceps pushdown 2x12', 'Overhead extension 2x12', 'Crunch 3x12', 'Plank 3x20 sec'],
  'Tue': ['Lat pulldown 3x10-12', 'Cable row 3x10-12', 'One-arm row 3x10-12', 'Dumbbell curl 2x12', 'Hammer curl 2x12', 'Dead bug 3x8 per side', 'Knee raise 3x10'],
  'Wed': [],
  'Thu': ['Shoulder press 3x10-12', 'Leg press 3x10-12', 'Lateral raise 2x12', 'Leg curl 2x12', 'Leg extension 2x12', 'Biceps curl 2x12', 'Triceps pushdown 2x12', 'Calf raise 3x15'],
  'Fri': ['Chest press 3x10-12', 'Incline dumbbell press 3x10-12', 'Pec deck 3x10-12', 'Triceps pushdown 2x12', 'Overhead extension 2x12', 'Crunch 3x12', 'Plank 3x20 sec'],
  'Sat': ['Lat pulldown 3x10-12', 'Cable row 3x10-12', 'One-arm row 3x10-12', 'Dumbbell curl 2x12', 'Hammer curl 2x12', 'Dead bug 3x8 per side', 'Knee raise 3x10'],
  'Sun': ['Shoulder press 3x10-12', 'Leg press 3x10-12', 'Lateral raise 2x12', 'Leg curl 2x12', 'Leg extension 2x12', 'Biceps curl 2x12', 'Triceps pushdown 2x12', 'Calf raise 3x15'],
};

const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  late String selDay;
  final Map<String, Set<int>> done = {};

  @override
  void initState() {
    super.initState();
    selDay = days[DateTime.now().weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final pages = [home(), workouts()];
    return Scaffold(
      body: SafeArea(child: Padding(padding: const EdgeInsets.all(16), child: pages[tab])),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF0C0F0D),
        indicatorColor: const Color(0xFF14210F),
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: green), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.fitness_center_outlined), selectedIcon: Icon(Icons.fitness_center, color: green), label: 'Workouts'),
        ],
      ),
    );
  }

  Widget home() {
    final today = days[DateTime.now().weekday - 1];
    final list = plan[today]!;
    return ListView(children: [
      const Text('Hello, Kanai', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 4),
      const Text('Ready to crush your goals today?', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
      const SizedBox(height: 16),
      box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text("Today's Workout", style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 6),
        Text(list.isEmpty ? 'Rest day' : '$today session', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        Text(list.isEmpty ? 'Recover well' : '${list.length} exercises', style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 14),
        if (list.isNotEmpty) bigButton('Start', () => setState(() { selDay = today; tab = 1; })),
      ])),
    ]);
  }

  Widget workouts() {
    final list = plan[selDay]!;
    final d = done[selDay] ?? <int>{};
    return ListView(children: [
      const Text('Workouts', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w700)),
      const SizedBox(height: 14),
      Wrap(spacing: 8, runSpacing: 8, children: days.map((x) => GestureDetector(
        onTap: () => setState(() => selDay = x),
        child: Container(
          width: 46, height: 56, alignment: Alignment.center,
          decoration: BoxDecoration(color: x == selDay ? green : card, borderRadius: BorderRadius.circular(16), border: Border.all(color: x == selDay ? green : line)),
          child: Text(x, style: TextStyle(color: x == selDay ? Colors.black : Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
        ),
      )).toList()),
      const SizedBox(height: 14),
      if (list.isEmpty) box(const Text('Rest day. Recover well.')),
      for (int i = 0; i < list.length; i++)
        GestureDetector(
          onTap: () => setState(() { d.contains(i) ? d.remove(i) : d.add(i); done[selDay] = d; }),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(16), height: 66,
            decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(20), border: Border.all(color: d.contains(i) ? green : line)),
            child: Row(children: [
              Expanded(child: Text(list[i], style: TextStyle(fontSize: 15, decoration: d.contains(i) ? TextDecoration.lineThrough : null))),
              Icon(d.contains(i) ? Icons.check_circle : Icons.circle_outlined, color: green),
            ]),
          ),
        ),
    ]);
  }

  Widget box(Widget child) => Container(
        width: double.infinity, padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(22), border: Border.all(color: line)),
        child: child);

  Widget bigButton(String t, VoidCallback f) => SizedBox(
        width: double.infinity, height: 52,
        child: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: green, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
          onPressed: f, child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700))));
}
