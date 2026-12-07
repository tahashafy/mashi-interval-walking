class WorkoutProfile {
  final int? id;
  final String name;
  final int warmupSeconds;
  final int fastSeconds;
  final int slowSeconds;
  final int cooldownSeconds;
  final int cycles;
  final bool isDefault;

  const WorkoutProfile({
    this.id,
    required this.name,
    required this.warmupSeconds,
    required this.fastSeconds,
    required this.slowSeconds,
    required this.cooldownSeconds,
    required this.cycles,
    this.isDefault = false,
  });

  int get totalDurationSeconds =>
      warmupSeconds + (cycles * (fastSeconds + slowSeconds)) + cooldownSeconds;

  int get totalFastWalkSeconds => cycles * fastSeconds;

  WorkoutProfile copyWith({
    int? id,
    String? name,
    int? warmupSeconds,
    int? fastSeconds,
    int? slowSeconds,
    int? cooldownSeconds,
    int? cycles,
    bool? isDefault,
  }) {
    return WorkoutProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      warmupSeconds: warmupSeconds ?? this.warmupSeconds,
      fastSeconds: fastSeconds ?? this.fastSeconds,
      slowSeconds: slowSeconds ?? this.slowSeconds,
      cooldownSeconds: cooldownSeconds ?? this.cooldownSeconds,
      cycles: cycles ?? this.cycles,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'warmup_seconds': warmupSeconds,
      'fast_seconds': fastSeconds,
      'slow_seconds': slowSeconds,
      'cooldown_seconds': cooldownSeconds,
      'cycles': cycles,
      'is_default': isDefault ? 1 : 0,
    };
  }

  factory WorkoutProfile.fromMap(Map<String, dynamic> map) {
    return WorkoutProfile(
      id: map['id'] as int?,
      name: map['name'] as String,
      warmupSeconds: map['warmup_seconds'] as int,
      fastSeconds: map['fast_seconds'] as int,
      slowSeconds: map['slow_seconds'] as int,
      cooldownSeconds: map['cooldown_seconds'] as int,
      cycles: map['cycles'] as int,
      isDefault: (map['is_default'] as int? ?? 0) == 1,
    );
  }

  static List<WorkoutProfile> defaultPresets() {
    return const [
      WorkoutProfile(
        name: 'البروتوكول الياباني (المشي المتقطع)',
        warmupSeconds: 5 * 60, // 5 دقائق
        fastSeconds: 3 * 60, // 3 دقائق مشي سريع جداً
        slowSeconds: 2 * 60, // 2 دقيقة مشي بطيء
        cooldownSeconds: 5 * 60, // 5 دقائق
        cycles: 5,
        isDefault: true,
      ),
      WorkoutProfile(
        name: 'مبتدئ 15 دقيقة',
        warmupSeconds: 2 * 60, // 2 دقيقة
        fastSeconds: 2 * 60, // 2 دقيقة
        slowSeconds: 90, // دقيقة ونصف
        cooldownSeconds: 150, // دقيقتان ونصف
        cycles: 3,
        isDefault: false,
      ),
      WorkoutProfile(
        name: 'حرق مكثف 45 دقيقة',
        warmupSeconds: 5 * 60, // 5 دقائق
        fastSeconds: 3 * 60, // 3 دقائق
        slowSeconds: 2 * 60, // 2 دقيقة
        cooldownSeconds: 5 * 60, // 5 دقائق
        cycles: 7,
        isDefault: false,
      ),
    ];
  }
}
