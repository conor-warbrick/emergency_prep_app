import 'package:flutter_test/flutter_test.dart';

import 'package:emergency_prep_app/core/models/checklist_item.dart';
import 'package:emergency_prep_app/core/models/enums.dart';
import 'package:emergency_prep_app/core/models/user_profile.dart';
import 'package:emergency_prep_app/features/what_now/plan_builder.dart';

void main() {
  group('PlanBuilder.build', () {
    test('falls back to a household check-in step when there is no medical item', () {
      const profile = UserProfile(area: 'Bristol');
      final steps = PlanBuilder.build(profile: profile, checklist: const [], scenario: Scenario.powerCut);

      expect(steps.first.id, 'step_contacts');
      expect(steps.any((s) => s.id == 'step_light_phone'), isTrue);
      expect(steps.any((s) => s.id == 'step_local_updates'), isTrue);
    });

    test('leads with the medical step when a medical checklist item exists', () {
      const profile = UserProfile(area: 'Leeds');
      final checklist = [
        const ChecklistItem(
          id: 'med_prescriptions',
          title: 'Spare prescription medication',
          description: 'A week\'s supply',
          category: ChecklistCategory.medical,
          source: 'test',
        ),
      ];
      final steps = PlanBuilder.build(profile: profile, checklist: checklist, scenario: Scenario.powerCut);
      expect(steps.first.id, 'step_medical');
    });

    test('adds a job-tailored step when a job is set', () {
      const profile = UserProfile(area: 'York', job: Job.keyWorker);
      final steps = PlanBuilder.build(profile: profile, checklist: const [], scenario: Scenario.powerCut);
      expect(steps.any((s) => s.id == 'step_job'), isTrue);
    });

    test('adds a transport-tailored step when transport is set', () {
      const profile = UserProfile(area: 'York', transport: Transport.publicTransport);
      final steps = PlanBuilder.build(profile: profile, checklist: const [], scenario: Scenario.flooding);
      expect(steps.any((s) => s.id == 'step_transport'), isTrue);
    });

    test('adds a perishables step when perishable items are relevant to the scenario', () {
      const profile = UserProfile(area: 'York');
      final checklist = [
        ChecklistItem(
          id: 'ess_water',
          title: 'Drinking water',
          description: '',
          category: ChecklistCategory.essentials,
          source: 'test',
          perishable: true,
          expiryDate: DateTime.now().subtract(const Duration(days: 1)),
          scenarios: const [Scenario.powerCut],
        ),
      ];
      final steps = PlanBuilder.build(profile: profile, checklist: checklist, scenario: Scenario.powerCut);
      final perishableStep = steps.firstWhere((s) => s.id == 'step_perishables');
      expect(perishableStep.detail, contains('expired'));
    });
  });
}
