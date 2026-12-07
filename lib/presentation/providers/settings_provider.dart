import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../data/preferences/settings_service.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsService _service = SettingsService();
  AppSettings _settings = const AppSettings();
  bool _loaded = false;

  AppSettings get settings => _settings;
  bool get isLoaded => _loaded;
  ThemeMode get themeMode =>
      _settings.darkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> load() async {
    _settings = await _service.load();
    _loaded = true;
    notifyListeners();
  }

  Future<void> toggleVoice(bool value) async {
    _settings = _settings.copyWith(voiceEnabled: value);
    await _service.save(_settings);
    notifyListeners();
  }

  Future<void> toggleSound(bool value) async {
    _settings = _settings.copyWith(soundEnabled: value);
    await _service.save(_settings);
    notifyListeners();
  }

  Future<void> toggleVibration(bool value) async {
    _settings = _settings.copyWith(vibrationEnabled: value);
    await _service.save(_settings);
    notifyListeners();
  }

  Future<void> toggleKeepScreenAwake(bool value, {bool isWorkoutActive = false}) async {
    _settings = _settings.copyWith(keepScreenAwake: value);
    await _service.save(_settings);
    if (isWorkoutActive) {
      await WakelockPlus.toggle(enable: value);
    } else if (!value) {
      await WakelockPlus.disable();
    }
    notifyListeners();
  }

  Future<void> toggleDarkMode(bool value) async {
    _settings = _settings.copyWith(darkMode: value);
    await _service.save(_settings);
    notifyListeners();
  }

  Future<void> updateBodyMetrics({double? weightKg, double? strideCm}) async {
    _settings = _settings.copyWith(
      weightKg: weightKg ?? _settings.weightKg,
      strideCm: strideCm ?? _settings.strideCm,
    );
    await _service.save(_settings);
    notifyListeners();
  }

  Future<void> setSelectedProfileId(int id) async {
    _settings = _settings.copyWith(selectedProfileId: id);
    await _service.save(_settings);
    notifyListeners();
  }
}
