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

  // --- Gamified "what is" learning: points, badges, streak -----------------

  static int get points => _settingsBox.get('points', defaultValue: 0) as int;

  static Future<void> addPoints(int value) async {
    await _settingsBox.put('points', points + value);
  }

  static List<String> get badges =>
      List<String>.from(_settingsBox.get('badges', defaultValue: const <String>[]) as List);

  static Future<void> awardBadge(String id) async {
    final current = badges;
    if (!current.contains(id)) {
      current.add(id);
      await _settingsBox.put('badges', current);
    }
  }

  static int get streak => _settingsBox.get('streak', defaultValue: 0) as int;

  static DateTime? get lastQuizDate {
    final raw = _settingsBox.get('lastQuizDate') as String?;
    return raw == null ? null : DateTime.tryParse(raw);
  }

  /// Bumps the daily streak if the last completed quiz wasn't today, resets
  /// it if more than a day has passed.
  static Future<void> recordQuizCompletion() async {
    final now = DateTime.now();
    final last = lastQuizDate;
    var newStreak = streak;
    if (last == null) {
      newStreak = 1;
    } else {
      final difference = DateTime(now.year, now.month, now.day)
          .difference(DateTime(last.year, last.month, last.day))
          .inDays;
      if (difference == 0) {
        // already recorded today, keep streak as-is
      } else if (difference == 1) {
        newStreak = streak + 1;
      } else {
        newStreak = 1;
      }
    }
    await _settingsBox.put('streak', newStreak);
    await _settingsBox.put('lastQuizDate', now.toIso8601String());
  }

  // --- Offline pack snapshot -------------------------------------------------

  static bool get offlinePackSaved =>
      _settingsBox.get('offlinePackSaved', defaultValue: false) as bool;

  static Future<void> saveOfflinePackSnapshot(Map<String, dynamic> snapshot) async {
    await _settingsBox.put('offlinePackSnapshot', snapshot);
    await _settingsBox.put('offlinePackSaved', true);
  }

  static Map<String, dynamic>? get offlinePackSnapshot {
    final raw = _settingsBox.get('offlinePackSnapshot');
    if (raw == null) return null;
    return Map<String, dynamic>.from(raw as Map);
  }

  // --- "Here and now" plan step completion -----------------------------------

  static Set<String> get completedPlanSteps => Set<String>.from(
      _settingsBox.get('completedPlanSteps', defaultValue: const <String>[]) as List);

  static Future<void> setPlanStepCompleted(String id, bool completed) async {
    final current = completedPlanSteps;
    completed ? current.add(id) : current.remove(id);
    await _settingsBox.put('completedPlanSteps', current.toList());
  }
}
