import 'package:flutter/material.dart';
import '../../data/database/app_database.dart';
import '../../domain/models/workout_session.dart';

class HistoryProvider extends ChangeNotifier {
  final AppDatabase _db = AppDatabase.instance;
  List<WorkoutSession> _sessions = [];
  int _weeklyStreak = 0;
  bool _loading = true;

  List<WorkoutSession> get sessions => _sessions;
  int get weeklyStreak => _weeklyStreak;
  bool get isLoading => _loading;

  int get totalWorkouts => _sessions.length;
  int get totalMinutes =>
      _sessions.fold(0, (sum, s) => sum + (s.totalSeconds ~/ 60));
  int get totalFastMinutes =>
      _sessions.fold(0, (sum, s) => sum + (s.fastWalkSeconds ~/ 60));
  int get totalSteps => _sessions.fold(0, (sum, s) => sum + s.steps);

  Future<void> loadHistory() async {
    _loading = true;
    notifyListeners();

    _sessions = await _db.getAllSessions();
    _weeklyStreak = await _db.calculateWeeklyStreak();

    _loading = false;
    notifyListeners();
  }

  Future<void> addSession(WorkoutSession session) async {
    await _db.insertSession(session);
    await loadHistory();
  }

  Future<void> deleteSession(int id) async {
    await _db.deleteSession(id);
    await loadHistory();
  }
}
