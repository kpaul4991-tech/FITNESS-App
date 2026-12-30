class Exercise {
  final String name;
  final int sets;
  final String reps;
  const Exercise(this.name, this.sets, this.reps);
}

class DayPlan {
  final String title;
  final bool rest;
  final List<Exercise> exercises;
  const DayPlan(this.title, this.exercises, {this.rest = false});
}

const chestDay = DayPlan('Chest, Triceps, Core', [
  Exercise('Chest press', 3, '10-12'),
  Exercise('Incline dumbbell press', 3, '10-12'),
  Exercise('Pec deck', 3, '10-12'),
  Exercise('Triceps pushdown', 2, '12'),
  Exercise('Overhead extension', 2, '12'),
  Exercise('Crunch', 3, '12'),
  Exercise('Plank', 3, '20 sec'),
]);

const backDay = DayPlan('Back, Biceps, Core', [
  Exercise('Lat pulldown', 3, '10-12'),
  Exercise('Cable row', 3, '10-12'),
  Exercise('One-arm row', 3, '10-12'),
  Exercise('Dumbbell curl', 2, '12'),
  Exercise('Hammer curl', 2, '12'),
  Exercise('Dead bug', 3, '8 per side'),
  Exercise('Knee raise', 3, '10'),
]);

const legDay = DayPlan('Shoulders, Legs, Arms', [
  Exercise('Shoulder press', 3, '10-12'),
  Exercise('Leg press', 3, '10-12'),
  Exercise('Lateral raise', 2, '12'),
  Exercise('Leg curl', 2, '12'),
  Exercise('Leg extension', 2, '12'),
  Exercise('Biceps curl', 2, '12'),
  Exercise('Triceps pushdown', 2, '12'),
  Exercise('Calf raise', 3, '15'),
]);

const restDay = DayPlan('Rest day', [], rest: true);

// Week starts Monday. Index 0 = Monday ... 6 = Sunday.
const weekPlan = <DayPlan>[
  chestDay, // Mon
  backDay, // Tue
  restDay, // Wed
  legDay, // Thu
  chestDay, // Fri
  backDay, // Sat
  legDay, // Sun
];

const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
