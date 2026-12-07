import 'package:flutter/material.dart';
import '../../data/database/app_database.dart';
import '../../domain/models/workout_profile.dart';
import 'settings_provider.dart';

class ProfilesProvider extends ChangeNotifier {
  final AppDatabase _db = AppDatabase.instance;
  List<WorkoutProfile> _profiles = [];
  WorkoutProfile? _selectedProfile;
  bool _loading = true;

  List<WorkoutProfile> get profiles => _profiles;
  WorkoutProfile? get selectedProfile => _selectedProfile;
  bool get isLoading => _loading;

  Future<void> loadProfiles(SettingsProvider settingsProvider) async {
    _loading = true;
    notifyListeners();

    _profiles = await _db.getAllProfiles();
    final savedId = settingsProvider.settings.selectedProfileId;

    if (_profiles.isNotEmpty) {
      _selectedProfile = _profiles.firstWhere(
        (p) => p.id == savedId,
        orElse: () => _profiles.firstWhere(
          (p) => p.isDefault,
          orElse: () => _profiles.first,
        ),
      );
    }

    _loading = false;
    notifyListeners();
  }

  Future<void> selectProfile(
    WorkoutProfile profile,
    SettingsProvider settingsProvider,
  ) async {
    _selectedProfile = profile;
    if (profile.id != null) {
      await settingsProvider.setSelectedProfileId(profile.id!);
    }
    notifyListeners();
  }

  Future<void> saveProfile(
    WorkoutProfile profile,
    SettingsProvider settingsProvider,
  ) async {
    if (profile.id == null) {
      final newId = await _db.insertProfile(profile);
      await loadProfiles(settingsProvider);
      final created = _profiles.where((p) => p.id == newId).firstOrNull;
      if (created != null) {
        await selectProfile(created, settingsProvider);
      }
    } else {
      await _db.updateProfile(profile);
      await loadProfiles(settingsProvider);
    }
  }

  Future<void> deleteProfile(
    int id,
    SettingsProvider settingsProvider,
  ) async {
    await _db.deleteProfile(id);
    await loadProfiles(settingsProvider);
  }
}
