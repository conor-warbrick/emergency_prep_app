import 'package:flutter_test/flutter_test.dart';

import 'package:emergency_prep_app/core/models/enums.dart';
import 'package:emergency_prep_app/core/models/user_profile.dart';
import 'package:emergency_prep_app/rules/rule.dart';
import 'package:emergency_prep_app/rules/rules_engine.dart';

ChecklistRule _rule(String id, {RuleWhen? when}) => ChecklistRule(
      id: id,
      title: id,
      descriptionTemplate: 'desc for $id, household {{householdSize}}',
      category: ChecklistCategory.essentials.name,
      source: 'test',
      when: when,
    );

void main() {
  group('RulesEngine.evaluate', () {
    test('always includes rules with no condition', () {
      final items = RulesEngine.evaluate(const UserProfile(), [_rule('always')]);
      expect(items.map((e) => e.id), contains('always'));
    });

    test('includes pet rule only when pets is non-empty', () {
      final rules = [
        _rule('pet_food', when: const RuleWhen(all: [Condition(field: 'pets', op: 'notEmpty')])),
      ];

      final withoutPets = RulesEngine.evaluate(const UserProfile(), rules);
      expect(withoutPets, isEmpty);

      final withPets =
          RulesEngine.evaluate(const UserProfile(pets: [PetType.dog]), rules);
      expect(withPets.map((e) => e.id), contains('pet_food'));
    });

    test('includes medical rule only when the specific need is selected', () {
      final rules = [
        _rule('prescriptions',
            when: const RuleWhen(all: [
              Condition(field: 'medicalNeeds', op: 'contains', value: 'prescriptionMeds'),
            ])),
      ];

      final withoutNeed = RulesEngine.evaluate(const UserProfile(), rules);
      expect(withoutNeed, isEmpty);

      final withNeed = RulesEngine.evaluate(
        const UserProfile(medicalNeeds: [MedicalNeed.prescriptionMeds]),
        rules,
      );
      expect(withNeed.map((e) => e.id), contains('prescriptions'));
    });

    test('any-of condition matches when at least one is true', () {
      final rules = [
        _rule('flood_prep',
            when: const RuleWhen(any: [
              Condition(field: 'disasterConcerns', op: 'contains', value: 'flood'),
              Condition(field: 'propertyType', op: 'equals', value: 'rural'),
            ])),
      ];

      final ruralOnly =
          RulesEngine.evaluate(const UserProfile(propertyType: PropertyType.rural), rules);
      expect(ruralOnly.map((e) => e.id), contains('flood_prep'));

      final neither = RulesEngine.evaluate(const UserProfile(), rules);
      expect(neither, isEmpty);
    });

    test('description template scales with household size', () {
      final items =
          RulesEngine.evaluate(const UserProfile(householdSize: 4), [_rule('water')]);
      expect(items.single.description, contains('household 4'));
    });
  });
}
