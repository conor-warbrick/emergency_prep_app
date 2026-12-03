import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/checklist_item.dart';
import '../../core/models/user_profile.dart';
import '../../core/storage/local_store.dart';
import '../../rules/rules_engine.dart';
import '../../rules/rules_repository.dart';

class ChecklistController extends AsyncNotifier<List<ChecklistItem>> {
  @override
  Future<List<ChecklistItem>> build() async {
    final cached = LocalStore.loadChecklist();
    if (cached.isNotEmpty) return _applyExpiry(cached);
    return _generate();
  }

  /// Expired perishable items become unconfirmed again, per the perishable
  /// tracking feature.
  List<ChecklistItem> _applyExpiry(List<ChecklistItem> items) {
    var changed = false;
    final result = items.map((i) {
      if (i.isExpired && i.completed) {
        changed = true;
        return i.copyWith(completed: false);
      }
      return i;
    }).toList();
    if (changed) {
      LocalStore.saveChecklist(result);
    }
    return result;
  }

  /// Sets or clears the expiry date of a perishable item.
  Future<void> setExpiryDate(String id, DateTime? date) async {
    final current = state.valueOrNull;
    if (current == null) return;
    final updated = current
        .map((i) => i.id == id
            ? i.copyWith(expiryDate: date, clearExpiryDate: date == null)
            : i)
        .toList();
    state = AsyncData(updated);
    await LocalStore.saveChecklist(updated);
  }

  Future<List<ChecklistItem>> _generate() async {
    final profile = LocalStore.loadProfile() ?? const UserProfile();
    final rules = await RulesRepository.loadForCountry(profile.countryCode);
    final items = RulesEngine.evaluate(profile, rules);
    await LocalStore.saveChecklist(items);
    return items;
  }

  /// Regenerates the checklist from the current profile, preserving the
  /// completed state of any item that still applies (matched by id).
  Future<void> regenerateFromProfile() async {
    final previous = state.valueOrNull ?? [];
    final completedIds = previous.where((i) => i.completed).map((i) => i.id).toSet();
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final fresh = await _generate();
      final merged = fresh
          .map((i) => completedIds.contains(i.id) ? i.copyWith(completed: true) : i)
          .toList();
      await LocalStore.saveChecklist(merged);
      return merged;
    });
  }

  Future<void> toggleItem(String id) async {
    final current = state.valueOrNull;
    if (current == null) return;
    final updated = current
        .map((i) => i.id == id ? i.copyWith(completed: !i.completed) : i)
        .toList();
    state = AsyncData(updated);
    await LocalStore.saveChecklist(updated);
  }
}

final checklistControllerProvider =
    AsyncNotifierProvider<ChecklistController, List<ChecklistItem>>(ChecklistController.new);

final checklistProgressProvider = Provider<double>((ref) {
  final items = ref.watch(checklistControllerProvider).valueOrNull ?? [];
  if (items.isEmpty) return 0;
  return items.where((i) => i.completed).length / items.length;
});
