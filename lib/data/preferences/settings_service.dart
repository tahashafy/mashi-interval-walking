import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final bool voiceEnabled;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final bool keepScreenAwake;
  final bool darkMode;
  final double weightKg;
  final double strideCm;
  final int? selectedProfileId;

  const AppSettings({
    this.voiceEnabled = true,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.keepScreenAwake = false,
    this.darkMode = false,
    this.weightKg = 75.0,
    this.strideCm = 75.0,
    this.selectedProfileId,
  });

  AppSettings copyWith({
    bool? voiceEnabled,
    bool? soundEnabled,
    bool? vibrationEnabled,
    bool? keepScreenAwake,
    bool? darkMode,
    double? weightKg,
    double? strideCm,
    int? selectedProfileId,
  }) {
    return AppSettings(
      voiceEnabled: voiceEnabled ?? this.voiceEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
      darkMode: darkMode ?? this.darkMode,
      weightKg: weightKg ?? this.weightKg,
      strideCm: strideCm ?? this.strideCm,
      selectedProfileId: selectedProfileId ?? this.selectedProfileId,
    );
  }
}

class SettingsService {
  static const _kVoice = 'voice_enabled';
  static const _kSound = 'sound_enabled';
  static const _kVibration = 'vibration_enabled';
  static const _kWake = 'keep_screen_awake';
  static const _kDark = 'dark_mode';
  static const _kWeight = 'weight_kg';
  static const _kStride = 'stride_cm';
  static const _kSelectedProfile = 'selected_profile_id';

  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      voiceEnabled: prefs.getBool(_kVoice) ?? true,
      soundEnabled: prefs.getBool(_kSound) ?? true,
      vibrationEnabled: prefs.getBool(_kVibration) ?? true,
      keepScreenAwake: prefs.getBool(_kWake) ?? false,
      darkMode: prefs.getBool(_kDark) ?? false,
      weightKg: prefs.getDouble(_kWeight) ?? 75.0,
      strideCm: prefs.getDouble(_kStride) ?? 75.0,
      selectedProfileId: prefs.getInt(_kSelectedProfile),
    );
  }

  Future<void> save(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kVoice, settings.voiceEnabled);
    await prefs.setBool(_kSound, settings.soundEnabled);
    await prefs.setBool(_kVibration, settings.vibrationEnabled);
    await prefs.setBool(_kWake, settings.keepScreenAwake);
    await prefs.setBool(_kDark, settings.darkMode);
    await prefs.setDouble(_kWeight, settings.weightKg);
    await prefs.setDouble(_kStride, settings.strideCm);
    if (settings.selectedProfileId != null) {
      await prefs.setInt(_kSelectedProfile, settings.selectedProfileId!);
    }
  }
}
