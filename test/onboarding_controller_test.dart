import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:emergency_prep_app/core/models/enums.dart';
import 'package:emergency_prep_app/features/onboarding/onboarding_controller.dart';

void main() {
  group('OnboardingController', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() => container.dispose());

    test('starts at step 0 with default profile', () {
      final state = container.read(onboardingControllerProvider);
      expect(state.step, 0);
      expect(state.profile.householdSize, 1);
    });

    test('next/back move the step within bounds', () {
      final controller = container.read(onboardingControllerProvider.notifier);
      controller.back();
      expect(container.read(onboardingControllerProvider).step, 0);

      controller.next();
      controller.next();
      expect(container.read(onboardingControllerProvider).step, 2);

      controller.back();
      expect(container.read(onboardingControllerProvider).step, 1);
    });

    test('setHasChildren(false) also clears hasInfants', () {
      final controller = container.read(onboardingControllerProvider.notifier);
      controller.setHasChildren(true);
      controller.setHasInfants(true);
      expect(container.read(onboardingControllerProvider).profile.hasInfants, isTrue);

      controller.setHasChildren(false);
      expect(container.read(onboardingControllerProvider).profile.hasInfants, isFalse);
    });

    test('toggleMedicalNeed adds then removes', () {
      final controller = container.read(onboardingControllerProvider.notifier);
      controller.toggleMedicalNeed(MedicalNeed.prescriptionMeds);
      expect(
        container.read(onboardingControllerProvider).profile.medicalNeeds,
        contains(MedicalNeed.prescriptionMeds),
      );

      controller.toggleMedicalNeed(MedicalNeed.prescriptionMeds);
      expect(
        container.read(onboardingControllerProvider).profile.medicalNeeds,
        isNot(contains(MedicalNeed.prescriptionMeds)),
      );
    });

    test('togglePet adds then removes', () {
      final controller = container.read(onboardingControllerProvider.notifier);
      controller.togglePet(PetType.dog);
      expect(container.read(onboardingControllerProvider).profile.pets, contains(PetType.dog));

      controller.togglePet(PetType.dog);
      expect(
        container.read(onboardingControllerProvider).profile.pets,
        isNot(contains(PetType.dog)),
      );
    });
  });
}
