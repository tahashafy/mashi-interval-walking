import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../domain/models/workout_profile.dart';
import '../../domain/models/workout_session.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._internal();
  static Database? _database;

  AppDatabase._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'mashi_interval_walking.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE profiles (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            warmup_seconds INTEGER NOT NULL,
            fast_seconds INTEGER NOT NULL,
            slow_seconds INTEGER NOT NULL,
            cooldown_seconds INTEGER NOT NULL,
            cycles INTEGER NOT NULL,
            is_default INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE sessions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            profile_name TEXT NOT NULL,
            completed_at TEXT NOT NULL,
            total_seconds INTEGER NOT NULL,
            fast_walk_seconds INTEGER NOT NULL,
            steps INTEGER NOT NULL,
            distance_km REAL NOT NULL,
            calories_burned REAL NOT NULL
          )
        ''');

        for (final preset in WorkoutProfile.defaultPresets()) {
          await db.insert('profiles', preset.toMap());
        }
      },
    );
  }

  // --- Profiles CRUD ---

  Future<List<WorkoutProfile>> getAllProfiles() async {
    final db = await database;
    final rows = await db.query('profiles', orderBy: 'is_default DESC, id ASC');
    return rows.map(WorkoutProfile.fromMap).toList();
  }

  Future<int> insertProfile(WorkoutProfile profile) async {
    final db = await database;
    return db.insert('profiles', profile.toMap());
  }

  Future<int> updateProfile(WorkoutProfile profile) async {
    final db = await database;
    return db.update(
      'profiles',
      profile.toMap(),
      where: 'id = ?',
      whereArgs: [profile.id],
    );
  }

  Future<int> deleteProfile(int id) async {
    final db = await database;
    return db.delete('profiles', where: 'id = ?', whereArgs: [id]);
  }

  // --- Sessions CRUD ---

  Future<int> insertSession(WorkoutSession session) async {
    final db = await database;
    return db.insert('sessions', session.toMap());
  }

  Future<List<WorkoutSession>> getAllSessions() async {
    final db = await database;
    final rows = await db.query('sessions', orderBy: 'completed_at DESC');
    return rows.map(WorkoutSession.fromMap).toList();
  }

  Future<int> deleteSession(int id) async {
    final db = await database;
    return db.delete('sessions', where: 'id = ?', whereArgs: [id]);
  }

  /// Calculates consecutive weeks (including current week) with at least 1 workout,
  /// and workouts completed in the last 7 days.
  Future<int> calculateWeeklyStreak() async {
    final sessions = await getAllSessions();
    if (sessions.isEmpty) return 0;

    // Group sessions by ISO week key: YYYY-WW
    final weekKeys = <String>{};
    for (final s in sessions) {
      weekKeys.add(_isoWeekKey(s.completedAt));
    }

    int streak = 0;
    DateTime cursor = DateTime.now();
    // If no workout yet this week, check starting from last week so streak isn't prematurely 0 mid-week
    if (!weekKeys.contains(_isoWeekKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 7));
    }

    while (weekKeys.contains(_isoWeekKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 7));
    }
    return streak;
  }

  String _isoWeekKey(DateTime date) {
    final thursday = date.add(Duration(days: 4 - (date.weekday == 7 ? 7 : date.weekday)));
    final firstJan = DateTime(thursday.year, 1, 1);
    final weekNumber = ((thursday.difference(firstJan).inDays) / 7).floor() + 1;
    return '${thursday.year}-$weekNumber';
  }
}
