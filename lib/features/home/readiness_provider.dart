import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/checklist_item.dart';
import '../../core/models/enums.dart';
import '../checklist/checklist_controller.dart';
import '../checklist/scenario_provider.dart';

/// Readiness score: covered / total, overall or filtered to a scenario.
/// Always carries a denominator so the UI can show "X of N essentials
/// covered" even when nothing is confirmed yet.
class Readiness {
  final int covered;
  final int total;

  const Readiness({required this.covered, required this.total});

  double get ratio => total == 0 ? 0 : covered / total;
}

List<ChecklistItem> itemsForScenario(List<ChecklistItem> items, Scenario scenario) {
  return items.where((i) => i.scenarios.isEmpty || i.scenarios.contains(scenario)).toList();
}

/// Overall readiness across every checklist item.
final overallReadinessProvider = Provider<Readiness>((ref) {
  final items = ref.watch(checklistControllerProvider).valueOrNull ?? [];
  return Readiness(covered: items.where((i) => i.completed).length, total: items.length);
});

/// Readiness filtered to the currently selected scenario.
final scenarioReadinessProvider = Provider<Readiness>((ref) {
  final items = ref.watch(checklistControllerProvider).valueOrNull ?? [];
  final scenario = ref.watch(scenarioProvider);
  final scoped = itemsForScenario(items, scenario);
  return Readiness(covered: scoped.where((i) => i.completed).length, total: scoped.length);
});
