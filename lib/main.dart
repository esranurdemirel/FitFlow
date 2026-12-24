import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'services/api_service.dart';

const navy = Color(0xFF071426);
const navyCard = Color(0xFF10243D);
const navyLight = Color(0xFF183553);
const blue = Color(0xFF4D9EFF);
const cyan = Color(0xFF62D6E8);
const muted = Color(0xFF9BAFC5);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDatabase.instance.database;
  runApp(const FitFlowApp());
}

class FitFlowApp extends StatelessWidget {
  const FitFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FitFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navy,
        colorScheme: const ColorScheme.dark(
          primary: blue,
          secondary: cyan,
          surface: navyCard,
        ),
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: navyLight.withValues(alpha: .65),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: Colors.white.withValues(alpha: .06),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: blue),
          ),
          labelStyle: const TextStyle(color: muted),
        ),
      ),
      home: const MainShell(),
    );
  }
}

// ============================================================
// MODELS
// ============================================================

class Exercise {
  String name;
  int duration;
  int rest;

  Exercise({
    required this.name,
    required this.duration,
    required this.rest,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'duration': duration,
        'rest': rest,
      };

  factory Exercise.fromMap(Map<String, dynamic> map) {
    return Exercise(
      name: map['name'] as String,
      duration: map['duration'] as int,
      rest: map['rest'] as int,
    );
  }
}

class Workout {
  final int? id;
  String name;
  int rounds;
  List<Exercise> exercises;

  Workout({
    this.id,
    required this.name,
    required this.rounds,
    required this.exercises,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'rounds': rounds,
        'exercises': jsonEncode(
          exercises.map((e) => e.toMap()).toList(),
        ),
      };

  factory Workout.fromMap(Map<String, dynamic> map) {
    return Workout(
      id: map['id'] as int?,
      name: map['name'] as String,
      rounds: map['rounds'] as int,
      exercises: (jsonDecode(map['exercises'] as String) as List)
          .map(
            (e) => Exercise.fromMap(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList(),
    );
  }
}

class WorkoutRecord {
  final int? id;
  final String workoutName;
  final DateTime completedAt;
  final int durationSeconds;
  final int roundsCompleted;

  WorkoutRecord({
    this.id,
    required this.workoutName,
    required this.completedAt,
    required this.durationSeconds,
    required this.roundsCompleted,
  });

  Map<String, dynamic> toMap() => {
        'workout_name': workoutName,
        'completed_at': completedAt.toIso8601String(),
        'duration_seconds': durationSeconds,
        'rounds_completed': roundsCompleted,
      };

  factory WorkoutRecord.fromMap(Map<String, dynamic> map) {
    return WorkoutRecord(
      id: map['id'] as int?,
      workoutName: map['workout_name'] as String,
      completedAt: DateTime.parse(
        map['completed_at'] as String,
      ),
      durationSeconds: map['duration_seconds'] as int,
      roundsCompleted: map['rounds_completed'] as int,
    );
  }
}

// ============================================================
// SQLITE DATABASE
// ============================================================

class AppDatabase {
  AppDatabase._();

  static final instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;

    final dbPath = await getDatabasesPath();

    _db = await openDatabase(
      p.join(dbPath, 'fitflow.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE workouts(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            rounds INTEGER NOT NULL,
            exercises TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE history(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            workout_name TEXT NOT NULL,
            completed_at TEXT NOT NULL,
            duration_seconds INTEGER NOT NULL,
            rounds_completed INTEGER NOT NULL
          )
        ''');
      },
    );

    return _db!;
  }

  Future<List<Workout>> getWorkouts() async {
    final db = await database;

    final rows = await db.query(
      'workouts',
      orderBy: 'id DESC',
    );

    return rows.map(Workout.fromMap).toList();
  }

  Future<int> saveWorkout(Workout workout) async {
    final db = await database;

    if (workout.id == null) {
      return db.insert('workouts', workout.toMap());
    }

    return db.update(
      'workouts',
      workout.toMap(),
      where: 'id = ?',
      whereArgs: [workout.id],
    );
  }

  Future<void> deleteWorkout(int id) async {
    final db = await database;

    await db.delete(
      'workouts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> addRecord(WorkoutRecord record) async {
    final db = await database;

    await db.insert(
      'history',
      record.toMap(),
    );
  }

  Future<List<WorkoutRecord>> getHistory() async {
    final db = await database;

    final rows = await db.query(
      'history',
      orderBy: 'completed_at DESC',
    );

    return rows.map(WorkoutRecord.fromMap).toList();
  }
}

// ============================================================
// MAIN NAVIGATION
// ============================================================

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  int refreshKey = 0;

  void refresh() {
    setState(() {
      refreshKey++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        key: ValueKey('home$refreshKey'),
        onChanged: refresh,
      ),
      HistoryPage(
        key: ValueKey('history$refreshKey'),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: pages[index],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF0B1B30),
        indicatorColor: blue.withValues(alpha: .18),
        selectedIndex: index,
        onDestinationSelected: (v) {
          setState(() {
            index = v;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_rounded),
            label: 'History',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// HOME PAGE
// ============================================================

class HomePage extends StatefulWidget {
  final VoidCallback onChanged;

  const HomePage({
    super.key,
    required this.onChanged,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Workout> workouts = [];
  List<WorkoutRecord> history = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final w = await AppDatabase.instance.getWorkouts();
    final h = await AppDatabase.instance.getHistory();

    if (!mounted) return;

    setState(() {
      workouts = w;
      history = h;
      loading = false;
    });
  }

  Future<void> create() async {
    final result = await Navigator.push<Workout>(
      context,
      MaterialPageRoute(
        builder: (_) => const WorkoutEditorPage(),
      ),
    );

    if (result == null) return;

    // 1. Önce yerel SQLite veritabanına kaydet.
    await AppDatabase.instance.saveWorkout(result);

    await load();
    widget.onChanged();

    // 2. Ardından backend'e gönder.
    bool synced = false;

    try {
      synced = await ApiService.createWorkout({
        'name': result.name,
        'rounds': result.rounds,
        'exercises': result.exercises.map((exercise) {
          return {
            'name': exercise.name,
            'work_seconds': exercise.duration,
            'rest_seconds': exercise.rest,
          };
        }).toList(),
      });
    } catch (e) {
      debugPrint('Backend sync failed: $e');
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          synced
              ? 'Workout saved and synced with server!'
              : 'Workout saved locally. Server sync unavailable.',
        ),
      ),
    );
  }

  Future<void> remove(Workout workout) async {
    if (workout.id != null) {
      await AppDatabase.instance.deleteWorkout(
        workout.id!,
      );
    }

    await load();
  }

  void start(Workout workout) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TimerPage(workout: workout),
      ),
    ).then((_) => load());
  }

  @override
  Widget build(BuildContext context) {
    final totalSeconds = history.fold<int>(
      0,
      (s, r) => s + r.durationSeconds,
    );

    return loading
        ? const Center(
            child: CircularProgressIndicator(),
          )
        : RefreshIndicator(
            onRefresh: load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                20,
                18,
                20,
                28,
              ),
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          colors: [blue, cyan],
                        ),
                      ),
                      child: const Icon(
                        Icons.bolt_rounded,
                        color: navy,
                        size: 27,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FITFLOW',
                          style: TextStyle(
                            letterSpacing: 2.2,
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          'Your pace. Your progress.',
                          style: TextStyle(
                            color: muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: create,
                      icon: const Icon(
                        Icons.add_circle_outline,
                        color: cyan,
                        size: 28,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF173B62),
                        Color(0xFF10243D),
                        Color(0xFF0C1C31),
                      ],
                    ),
                    border: Border.all(
                      color: blue.withValues(alpha: .22),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'READY WHEN YOU ARE',
                        style: TextStyle(
                          color: cyan,
                          letterSpacing: 1.5,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 9),
                      const Text(
                        'Make every\nround count.',
                        style: TextStyle(
                          fontSize: 29,
                          fontWeight: FontWeight.w800,
                          height: 1.12,
                        ),
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: create,
                        icon: const Icon(Icons.add),
                        label: const Text('Create workout'),
                        style: FilledButton.styleFrom(
                          backgroundColor: blue,
                          foregroundColor: navy,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _StatCard(
                      label: 'WORKOUTS',
                      value: '${history.length}',
                      icon: Icons.fitness_center,
                    ),
                    const SizedBox(width: 10),
                    _StatCard(
                      label: 'TOTAL TIME',
                      value: _formatCompact(totalSeconds),
                      icon: Icons.timer_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 27),
                Row(
                  children: [
                    const Text(
                      'My workouts',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${workouts.length} saved',
                      style: const TextStyle(
                        color: muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (workouts.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: navyCard,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.playlist_add_rounded,
                          color: blue,
                          size: 34,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'No workouts yet',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Create your first routine and set your rounds.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...workouts.map(
                    (w) => _WorkoutCard(
                      workout: w,
                      onStart: () => start(w),
                      onDelete: () => remove(w),
                    ),
                  ),
                if (history.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const Text(
                    'Last session',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _HistoryTile(record: history.first),
                ],
              ],
            ),
          );
  }
}

// ============================================================
// STAT CARD
// ============================================================

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: navyCard,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: cyan,
              size: 19,
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: muted,
                fontSize: 9,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// WORKOUT CARD
// ============================================================

class _WorkoutCard extends StatelessWidget {
  final Workout workout;
  final VoidCallback onStart;
  final VoidCallback onDelete;

  const _WorkoutCard({
    required this.workout,
    required this.onStart,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: navyCard,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: Colors.white.withValues(alpha: .04),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: blue.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.fitness_center_rounded,
              color: blue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  workout.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${workout.exercises.length} exercises  •  ${workout.rounds} rounds',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline,
              color: muted,
              size: 20,
            ),
          ),
          IconButton(
            onPressed: onStart,
            style: IconButton.styleFrom(
              backgroundColor: blue,
              foregroundColor: navy,
            ),
            icon: const Icon(Icons.play_arrow_rounded),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// WORKOUT EDITOR
// ============================================================

class WorkoutEditorPage extends StatefulWidget {
  const WorkoutEditorPage({super.key});

  @override
  State<WorkoutEditorPage> createState() => _WorkoutEditorPageState();
}

class _WorkoutEditorPageState extends State<WorkoutEditorPage> {
  final nameController = TextEditingController();

  final List<Exercise> exercises = [
    Exercise(
      name: 'Squat',
      duration: 40,
      rest: 10,
    ),
    Exercise(
      name: 'Plank',
      duration: 40,
      rest: 10,
    ),
  ];

  int rounds = 3;

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  Future<void> editExercise([int? index]) async {
    final existing = index == null ? null : exercises[index];

    final result = await showDialog<Exercise>(
      context: context,
      builder: (_) {
        return _ExerciseDialog(
          existing: existing,
        );
      },
    );

    if (!mounted || result == null) return;

    setState(() {
      if (index == null) {
        exercises.add(result);
      } else {
        exercises[index] = result;
      }
    });
  }

  void save() {
    if (nameController.text.trim().isEmpty || exercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter a workout name and add at least one exercise.',
          ),
        ),
      );
      return;
    }

    Navigator.pop(
      context,
      Workout(
        name: nameController.text.trim(),
        rounds: rounds,
        exercises: exercises,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create workout'),
        backgroundColor: navy,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'BUILD YOUR ROUTINE',
            style: TextStyle(
              color: cyan,
              letterSpacing: 1.4,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Workout name',
              hintText: 'e.g. Full Body',
            ),
          ),
          const SizedBox(height: 23),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: navyCard,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rounds',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Number of times to repeat the full list',
                        style: TextStyle(
                          color: muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: rounds > 1 ? () => setState(() => rounds--) : null,
                  icon: const Icon(
                    Icons.remove_circle_outline,
                  ),
                ),
                Text(
                  '$rounds',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: cyan,
                  ),
                ),
                IconButton(
                  onPressed:
                      rounds < 30 ? () => setState(() => rounds++) : null,
                  icon: const Icon(
                    Icons.add_circle_outline,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          Row(
            children: [
              const Text(
                'Exercises',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${exercises.length} added',
                style: const TextStyle(
                  color: muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...List.generate(exercises.length, (i) {
            final e = exercises[i];

            return Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: navyCard,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: blue.withValues(alpha: .15),
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        color: cyan,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${e.duration}s work  •  ${e.rest}s rest',
                          style: const TextStyle(
                            color: muted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => editExercise(i),
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 19,
                      color: blue,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        exercises.removeAt(i);
                      });
                    },
                    icon: const Icon(
                      Icons.close,
                      size: 19,
                      color: muted,
                    ),
                  ),
                ],
              ),
            );
          }),
          OutlinedButton.icon(
            onPressed: () => editExercise(),
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
            style: OutlinedButton.styleFrom(
              foregroundColor: cyan,
              padding: const EdgeInsets.symmetric(
                vertical: 14,
              ),
              side: BorderSide(
                color: cyan.withValues(alpha: .4),
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: save,
            style: FilledButton.styleFrom(
              backgroundColor: blue,
              foregroundColor: navy,
              padding: const EdgeInsets.symmetric(
                vertical: 16,
              ),
            ),
            child: const Text(
              'Save workout',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// EXERCISE DIALOG
// Controllers are owned and disposed by this dialog's State.
// ============================================================

class _ExerciseDialog extends StatefulWidget {
  final Exercise? existing;

  const _ExerciseDialog({
    this.existing,
  });

  @override
  State<_ExerciseDialog> createState() => _ExerciseDialogState();
}

class _ExerciseDialogState extends State<_ExerciseDialog> {
  late final TextEditingController nameController;
  late final TextEditingController durationController;
  late final TextEditingController restController;

  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.existing?.name ?? '',
    );

    durationController = TextEditingController(
      text: '${widget.existing?.duration ?? 40}',
    );

    restController = TextEditingController(
      text: '${widget.existing?.rest ?? 10}',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    durationController.dispose();
    restController.dispose();

    super.dispose();
  }

  String? validateDuration(
    String? value, {
    required bool allowZero,
  }) {
    final parsed = int.tryParse(value ?? '');

    if (parsed == null || parsed < (allowZero ? 0 : 1)) {
      return allowZero ? 'Enter 0 or more seconds' : 'Enter at least 1 second';
    }

    return null;
  }

  void save() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final exercise = Exercise(
      name: nameController.text.trim(),
      duration: int.parse(durationController.text),
      rest: int.parse(restController.text),
    );

    Navigator.of(context).pop(exercise);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: navyCard,
      title: Text(
        widget.existing == null ? 'Add exercise' : 'Edit exercise',
      ),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Exercise name',
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a name';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: durationController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Exercise duration (seconds)',
                ),
                validator: (value) {
                  return validateDuration(
                    value,
                    allowZero: false,
                  );
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: restController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Rest after exercise (seconds)',
                ),
                validator: (value) {
                  return validateDuration(
                    value,
                    allowZero: true,
                  );
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

// ============================================================
// WORKOUT TIMER
// ============================================================

class TimerPage extends StatefulWidget {
  final Workout workout;

  const TimerPage({
    super.key,
    required this.workout,
  });

  @override
  State<TimerPage> createState() => _TimerPageState();
}

class _TimerPageState extends State<TimerPage> with WidgetsBindingObserver {
  Timer? ticker;

  int round = 1;
  int exerciseIndex = 0;

  bool isRest = false;
  bool running = false;
  bool finished = false;

  // True when the current round has ended and waits for user input.
  bool roundCompleted = false;

  int remaining = 0;

  DateTime? deadline;
  DateTime? startedAt;

  Exercise get current {
    return widget.workout.exercises[exerciseIndex];
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    remaining = current.duration;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    ticker?.cancel();

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(
    AppLifecycleState state,
  ) {
    if (state == AppLifecycleState.resumed && running && deadline != null) {
      _syncTime();
    }
  }

  // ----------------------------------------------------------
  // START
  // ----------------------------------------------------------

  void start() {
    if (running || finished) return;

    // If a round was completed, prepare the next round.
    // It starts only because the user pressed the button.
    if (roundCompleted) {
      if (round >= widget.workout.rounds) {
        finish();
        return;
      }

      setState(() {
        round++;

        exerciseIndex = 0;
        isRest = false;

        roundCompleted = false;

        remaining = current.duration;
      });
    }

    startedAt ??= DateTime.now();

    deadline = DateTime.now().add(
      Duration(seconds: remaining),
    );

    setState(() {
      running = true;
    });

    ticker?.cancel();

    ticker = Timer.periodic(
      const Duration(milliseconds: 200),
      (_) => _syncTime(),
    );
  }

  // ----------------------------------------------------------
  // PAUSE
  // ----------------------------------------------------------

  void pause() {
    if (!running) return;

    _syncTime();

    if (!mounted || roundCompleted || finished) {
      return;
    }

    ticker?.cancel();

    setState(() {
      running = false;
      deadline = null;
    });
  }

  // ----------------------------------------------------------
  // TIMER UPDATE
  // ----------------------------------------------------------

  void _syncTime() {
    if (!running || deadline == null || !mounted) {
      return;
    }

    final milliseconds = deadline!.difference(DateTime.now()).inMilliseconds;

    if (milliseconds <= 0) {
      _advance();
    } else {
      final next = (milliseconds / 1000).ceil();

      if (next != remaining) {
        setState(() {
          remaining = next;
        });
      }
    }
  }

  // ----------------------------------------------------------
  // MOVE TO NEXT PHASE
  // ----------------------------------------------------------

  void _advance() {
    if (!mounted || finished || roundCompleted) {
      return;
    }

    // Work phase -> rest phase.
    if (!isRest && current.rest > 0) {
      _setPhase(
        isRestPhase: true,
        seconds: current.rest,
      );

      return;
    }

    // Move to next exercise in the same round.
    if (exerciseIndex + 1 < widget.workout.exercises.length) {
      setState(() {
        exerciseIndex++;

        isRest = false;

        remaining = current.duration;

        deadline = running
            ? DateTime.now().add(
                Duration(seconds: remaining),
              )
            : null;
      });

      return;
    }

    // Last exercise of this round is completed.
    _completeRound();
  }

  void _setPhase({
    required bool isRestPhase,
    required int seconds,
  }) {
    setState(() {
      isRest = isRestPhase;

      remaining = seconds;

      deadline = running
          ? DateTime.now().add(
              Duration(seconds: seconds),
            )
          : null;
    });

    if (seconds == 0) {
      _advance();
    }
  }

  // ----------------------------------------------------------
  // ROUND COMPLETED
  // ----------------------------------------------------------

  void _completeRound() {
    ticker?.cancel();

    // If this was the final round, finish the workout.
    if (round >= widget.workout.rounds) {
      finish();
      return;
    }

    // Otherwise stop and wait for the user's decision.
    setState(() {
      running = false;

      roundCompleted = true;

      isRest = false;

      remaining = 0;

      deadline = null;
    });
  }

  // ----------------------------------------------------------
  // SKIP
  // ----------------------------------------------------------

  void skip() {
    if (finished || roundCompleted) return;

    ticker?.cancel();

    final wasRunning = running;

    _advance();

    // If the timer was running, continue with the next phase.
    if (mounted && wasRunning && !roundCompleted && !finished) {
      ticker = Timer.periodic(
        const Duration(milliseconds: 200),
        (_) => _syncTime(),
      );
    }
  }

  // ----------------------------------------------------------
  // PREVIOUS
  // ----------------------------------------------------------

  void previous() {
    if (finished) return;

    // If the round completion screen is visible,
    // return to the last exercise of that round.
    if (roundCompleted) {
      setState(() {
        roundCompleted = false;

        exerciseIndex = widget.workout.exercises.length - 1;

        isRest = false;

        remaining = current.duration;

        running = false;

        deadline = null;
      });

      return;
    }

    ticker?.cancel();

    setState(() {
      if (isRest) {
        isRest = false;

        remaining = current.duration;
      } else if (exerciseIndex > 0) {
        exerciseIndex--;

        isRest = false;

        remaining = current.duration;
      } else if (round > 1) {
        round--;

        exerciseIndex = widget.workout.exercises.length - 1;

        isRest = false;

        remaining = current.duration;
      } else {
        remaining = current.duration;
      }

      running = false;

      deadline = null;
    });
  }

  // ----------------------------------------------------------
  // FINISH WORKOUT
  // ----------------------------------------------------------

  Future<void> finish() async {
    if (finished) return;

    ticker?.cancel();

    final seconds =
        startedAt == null ? 0 : DateTime.now().difference(startedAt!).inSeconds;

    setState(() {
      running = false;

      finished = true;

      roundCompleted = false;

      remaining = 0;

      deadline = null;
    });

    await AppDatabase.instance.addRecord(
      WorkoutRecord(
        workoutName: widget.workout.name,
        completedAt: DateTime.now(),
        durationSeconds: seconds,
        roundsCompleted: widget.workout.rounds,
      ),
    );

    if (!mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: navyCard,
          title: const Text('Workout complete! 🎉'),
          content: Text(
            '${widget.workout.name} is done. Great work!',
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  String get clock {
    return '${(remaining ~/ 60).toString().padLeft(2, '0')}:'
        '${(remaining % 60).toString().padLeft(2, '0')}';
  }

  // ----------------------------------------------------------
  // TIMER UI
  // ----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final totalSlots = widget.workout.exercises.length * widget.workout.rounds;

    final currentSlot =
        (round - 1) * widget.workout.exercises.length + exerciseIndex + 1;

    final isRoundDone = roundCompleted;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.workout.name),
        backgroundColor: navy,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            22,
            14,
            22,
            24,
          ),
          child: Column(
            children: [
              // ROUND INFORMATION
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: navyCard,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.repeat_rounded,
                      color: cyan,
                      size: 19,
                    ),
                    const SizedBox(width: 9),
                    Text(
                      'ROUND $round / ${widget.workout.rounds}',
                      style: const TextStyle(
                        letterSpacing: 1.3,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$currentSlot / $totalSlots',
                      style: const TextStyle(
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // ROUND COMPLETED SCREEN
              if (isRoundDone) ...[
                const Icon(
                  Icons.check_circle_rounded,
                  color: cyan,
                  size: 64,
                ),
                const SizedBox(height: 18),
                Text(
                  'ROUND $round COMPLETED!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: cyan,
                    letterSpacing: 1.4,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Great work! Take a moment to recover.\n'
                  'Start the next round when you are ready.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: muted,
                    height: 1.5,
                  ),
                ),
              ] else ...[
                // WORK / REST LABEL
                Text(
                  isRest ? 'REST' : 'WORK',
                  style: TextStyle(
                    color: isRest ? cyan : blue,
                    letterSpacing: 4,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 14),

                // EXERCISE NAME
                Text(
                  isRest ? 'Take a breath' : current.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 30),

                // COUNTDOWN
                Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [navyLight, navy],
                    ),
                    border: Border.all(
                      color: (isRest ? cyan : blue).withValues(alpha: .7),
                      width: 5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isRest ? cyan : blue).withValues(alpha: .12),
                        blurRadius: 35,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      clock,
                      style: const TextStyle(
                        fontSize: 55,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 26),

                // PROGRESS
                LinearProgressIndicator(
                  value: currentSlot / totalSlots,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(20),
                  backgroundColor: navyLight,
                  color: cyan,
                ),

                const SizedBox(height: 10),

                Text(
                  'Exercise $currentSlot of $totalSlots',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                  ),
                ),
              ],

              const Spacer(),

              // NEXT ROUND BUTTON
              if (isRoundDone)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: start,
                    icon: const Icon(
                      Icons.play_arrow_rounded,
                    ),
                    label: Text(
                      'START ROUND ${round + 1}',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: blue,
                      foregroundColor: navy,
                      padding: const EdgeInsets.symmetric(
                        vertical: 17,
                      ),
                    ),
                  ),
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // PREVIOUS
                    IconButton.filledTonal(
                      onPressed: previous,
                      icon: const Icon(
                        Icons.skip_previous_rounded,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: navyLight,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                      ),
                    ),

                    const SizedBox(width: 18),

                    // START / PAUSE
                    FilledButton(
                      onPressed: finished ? null : (running ? pause : start),
                      style: FilledButton.styleFrom(
                        backgroundColor: blue,
                        foregroundColor: navy,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 34,
                          vertical: 17,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            running
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            running ? 'PAUSE' : 'START',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 18),

                    // SKIP
                    IconButton.filledTonal(
                      onPressed: skip,
                      icon: const Icon(
                        Icons.skip_next_rounded,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: navyLight,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ],
                ),

              const SizedBox(height: 18),

              // END WORKOUT
              TextButton(
                onPressed: () async {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (ctx) {
                      return AlertDialog(
                        backgroundColor: navyCard,
                        title: const Text('End workout?'),
                        content: const Text(
                          'This session will not be added to your history.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(ctx, false);
                            },
                            child: const Text('Keep going'),
                          ),
                          FilledButton(
                            onPressed: () {
                              Navigator.pop(ctx, true);
                            },
                            child: const Text('End'),
                          ),
                        ],
                      );
                    },
                  );

                  if (yes == true && context.mounted) {
                    Navigator.pop(context);
                  }
                },
                child: const Text(
                  'End workout',
                  style: TextStyle(color: muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// HISTORY PAGE
// ============================================================

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late Future<List<WorkoutRecord>> future;

  @override
  void initState() {
    super.initState();

    future = AppDatabase.instance.getHistory();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<WorkoutRecord>>(
      future: future,
      builder: (context, snapshot) {
        final records = snapshot.data ?? [];

        final total = records.fold<int>(
          0,
          (s, r) => s + r.durationSeconds,
        );

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Your progress',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Every session moves you forward.',
              style: TextStyle(color: muted),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                _StatCard(
                  label: 'COMPLETED',
                  value: '${records.length}',
                  icon: Icons.check_circle_outline,
                ),
                const SizedBox(width: 10),
                _StatCard(
                  label: 'TOTAL TIME',
                  value: _formatCompact(total),
                  icon: Icons.timer_outlined,
                ),
              ],
            ),
            const SizedBox(height: 26),
            const Text(
              'Workout history',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (snapshot.connectionState != ConnectionState.done)
              const Center(
                child: CircularProgressIndicator(),
              )
            else if (records.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: navyCard,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Text(
                  'Your completed workouts will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted),
                ),
              )
            else
              ...records.map(
                (r) => _HistoryTile(record: r),
              ),
          ],
        );
      },
    );
  }
}

// ============================================================
// HISTORY TILE
// ============================================================

class _HistoryTile extends StatelessWidget {
  final WorkoutRecord record;

  const _HistoryTile({
    required this.record,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: navyCard,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: cyan.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.check_rounded,
              color: cyan,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.workoutName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat(
                    'd MMM yyyy • HH:mm',
                  ).format(record.completedAt),
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatCompact(record.durationSeconds),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: cyan,
                ),
              ),
              Text(
                '${record.roundsCompleted} rounds',
                style: const TextStyle(
                  color: muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================
// TIME FORMAT
// ============================================================

String _formatCompact(int seconds) {
  if (seconds < 60) {
    return '${seconds}s';
  }

  final minutes = seconds ~/ 60;

  if (minutes < 60) {
    return '${minutes}m';
  }

  return '${minutes ~/ 60}h ${minutes % 60}m';
}
