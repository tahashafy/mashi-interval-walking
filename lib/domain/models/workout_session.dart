class WorkoutSession {
  final int? id;
  final String profileName;
  final DateTime completedAt;
  final int totalSeconds;
  final int fastWalkSeconds;
  final int steps;
  final double distanceKm;
  final double caloriesBurned;

  const WorkoutSession({
    this.id,
    required this.profileName,
    required this.completedAt,
    required this.totalSeconds,
    required this.fastWalkSeconds,
    required this.steps,
    required this.distanceKm,
    required this.caloriesBurned,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'profile_name': profileName,
      'completed_at': completedAt.toIso8601String(),
      'total_seconds': totalSeconds,
      'fast_walk_seconds': fastWalkSeconds,
      'steps': steps,
      'distance_km': distanceKm,
      'calories_burned': caloriesBurned,
    };
  }

  factory WorkoutSession.fromMap(Map<String, dynamic> map) {
    return WorkoutSession(
      id: map['id'] as int?,
      profileName: map['profile_name'] as String,
      completedAt: DateTime.parse(map['completed_at'] as String),
      totalSeconds: map['total_seconds'] as int,
      fastWalkSeconds: map['fast_walk_seconds'] as int,
      steps: map['steps'] as int,
      distanceKm: (map['distance_km'] as num).toDouble(),
      caloriesBurned: (map['calories_burned'] as num).toDouble(),
    );
  }
}
