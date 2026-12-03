import 'package:hive_flutter/hive_flutter.dart';

import '../models/checklist_item.dart';
import '../models/user_profile.dart';

/// Thin wrapper around Hive boxes. Stores plain JSON maps (no generated
/// TypeAdapters) so the MVP has no build_runner step.
class LocalStore {
  static const _profileBoxName = 'profile_box';
  static const _checklistBoxName = 'checklist_box';
  static const _settingsBoxName = 'settings_box';

  static late Box _profileBox;
  static late Box _checklistBox;
  static late Box _settingsBox;

  static Future<void> init() async {
    await Hive.initFlutter();
    _profileBox = await Hive.openBox(_profileBoxName);
    _checklistBox = await Hive.openBox(_checklistBoxName);
    _settingsBox = await Hive.openBox(_settingsBoxName);
  }

  static UserProfile? loadProfile() {
    final raw = _profileBox.get('profile');
    if (raw == null) return null;
    return UserProfile.fromJson(Map<dynamic, dynamic>.from(raw as Map));
  }

  static Future<void> saveProfile(UserProfile profile) async {
    await _profileBox.put('profile', profile.toJson());
  }

  static Future<void> clearProfile() async {
    await _profileBox.delete('profile');
  }

  static List<ChecklistItem> loadChecklist() {
    final raw = _checklistBox.get('items') as List?;
    if (raw == null) return [];
    return raw
        .map((e) => ChecklistItem.fromJson(Map<dynamic, dynamic>.from(e as Map)))
        .toList();
  }

  static Future<void> saveChecklist(List<ChecklistItem> items) async {
    await _checklistBox.put('items', items.map((e) => e.toJson()).toList());
  }

  static bool get remindersEnabled =>
      _settingsBox.get('remindersEnabled', defaultValue: true) as bool;

  static Future<void> setRemindersEnabled(bool value) async {
    await _settingsBox.put('remindersEnabled', value);
  }

  static bool get onboardingComplete =>
      _settingsBox.get('onboardingComplete', defaultValue: false) as bool;

  static Future<void> setOnboardingComplete(bool value) async {
    await _settingsBox.put('onboardingComplete', value);
  }
}
