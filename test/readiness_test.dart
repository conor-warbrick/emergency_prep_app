import 'package:flutter_test/flutter_test.dart';

import 'package:emergency_prep_app/core/models/checklist_item.dart';
import 'package:emergency_prep_app/core/models/enums.dart';
import 'package:emergency_prep_app/features/home/readiness_provider.dart';

ChecklistItem _item(String id, {bool completed = false, List<Scenario> scenarios = const []}) =>
    ChecklistItem(
      id: id,
      title: id,
      description: '',
      category: ChecklistCategory.essentials,
      source: 'test',
      completed: completed,
      scenarios: scenarios,
    );

void main() {
  group('itemsForScenario', () {
    test('includes items with no scenario tag in every scenario', () {
      final items = [_item('a'), _item('b', scenarios: const [Scenario.flooding])];
      final powerCut = itemsForScenario(items, Scenario.powerCut);
      expect(powerCut.map((i) => i.id), ['a']);

      final flooding = itemsForScenario(items, Scenario.flooding);
      expect(flooding.map((i) => i.id), containsAll(['a', 'b']));
    });
  });

  group('Readiness', () {
    test('ratio handles a zero denominator without dividing by zero', () {
      const readiness = Readiness(covered: 0, total: 0);
      expect(readiness.ratio, 0);
    });

    test('ratio reflects covered over total', () {
      const readiness = Readiness(covered: 2, total: 4);
      expect(readiness.ratio, 0.5);
    });
  });
}
