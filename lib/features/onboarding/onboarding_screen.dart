import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/enums.dart';
import 'onboarding_controller.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final progress = (state.step + 1) / OnboardingController.totalSteps;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Build your plan'),
        leading: state.step > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: controller.back,
              )
            : null,
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(value: progress, minHeight: 6),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: _buildStep(context, ref, state.step),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context, WidgetRef ref, int step) {
    final controller = ref.read(onboardingControllerProvider.notifier);
    final profile = ref.watch(onboardingControllerProvider).profile;

    switch (step) {
      case 0:
        return _QuestionStepperPage(
          title: 'How many people live in your household?',
          value: profile.householdSize,
          onChanged: controller.setHouseholdSize,
          onNext: controller.next,
        );
      case 1:
        return _QuestionYesNoPage(
          title: 'Does your household include any children?',
          value: profile.hasChildren,
          onChanged: controller.setHasChildren,
          onNext: controller.next,
        );
      case 2:
        if (!profile.hasChildren) {
          WidgetsBinding.instance.addPostFrameCallback((_) => controller.next());
          return const SizedBox.shrink();
        }
        return _QuestionYesNoPage(
          title: 'Are any of the children infants (under 2)?',
          value: profile.hasInfants,
          onChanged: controller.setHasInfants,
          onNext: controller.next,
        );
      case 3:
        return _QuestionYesNoPage(
          title: 'Does your household include any elderly residents?',
          value: profile.hasElderly,
          onChanged: controller.setHasElderly,
          onNext: controller.next,
        );
      case 4:
        return _QuestionMultiSelectPage<MedicalNeed>(
          title: 'Does anyone have ongoing medical requirements?',
          options: MedicalNeed.values,
          labelOf: (m) => m.label,
          selected: profile.medicalNeeds,
          onToggle: controller.toggleMedicalNeed,
          onNext: controller.next,
        );
      case 5:
        return _QuestionMultiSelectPage<PetType>(
          title: 'Do you have any pets?',
          options: PetType.values,
          labelOf: (p) => p.label,
          selected: profile.pets,
          onToggle: controller.togglePet,
          onNext: controller.next,
        );
      case 6:
        return _QuestionSingleSelectPage<PropertyType>(
          title: 'What type of property do you live in?',
          options: PropertyType.values,
          labelOf: (p) => p.label,
          value: profile.propertyType,
          onSelected: (v) {
            controller.setPropertyType(v);
            controller.next();
          },
        );
      case 7:
        return _QuestionYesNoPage(
          title: 'Do you own or have regular access to a vehicle?',
          value: profile.hasVehicle,
          onChanged: controller.setHasVehicle,
          onNext: controller.next,
        );
      case 8:
        return _QuestionMultiSelectPage<DisasterConcern>(
          title: 'Which types of emergency are you most concerned about in your area?',
          options: DisasterConcern.values,
          labelOf: (d) => d.label,
          selected: profile.disasterConcerns,
          onToggle: controller.toggleDisasterConcern,
          onNext: () async {
            await controller.complete();
            onComplete();
          },
          nextLabel: 'Generate my checklist',
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

class _QuestionScaffold extends StatelessWidget {
  const _QuestionScaffold({required this.title, required this.child, this.footer});

  final String title;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 32),
        Expanded(child: child),
        if (footer != null) footer!,
      ],
    );
  }
}

class _QuestionYesNoPage extends StatelessWidget {
  const _QuestionYesNoPage({
    required this.title,
    required this.value,
    required this.onChanged,
    required this.onNext,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return _QuestionScaffold(
      title: title,
      child: Row(
        children: [
          Expanded(
            child: _ChoiceTile(
              label: 'Yes',
              selected: value,
              onTap: () {
                onChanged(true);
                onNext();
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _ChoiceTile(
              label: 'No',
              selected: !value,
              onTap: () {
                onChanged(false);
                onNext();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionStepperPage extends StatelessWidget {
  const _QuestionStepperPage({
    required this.title,
    required this.value,
    required this.onChanged,
    required this.onNext,
  });

  final String title;
  final int value;
  final ValueChanged<int> onChanged;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return _QuestionScaffold(
      title: title,
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filledTonal(
              iconSize: 32,
              onPressed: value > 1 ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text('$value', style: Theme.of(context).textTheme.displayMedium),
            ),
            IconButton.filledTonal(
              iconSize: 32,
              onPressed: value < 12 ? () => onChanged(value + 1) : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ),
      footer: FilledButton(onPressed: onNext, child: const Text('Next')),
    );
  }
}

class _QuestionSingleSelectPage<T> extends StatelessWidget {
  const _QuestionSingleSelectPage({
    required this.title,
    required this.options,
    required this.labelOf,
    required this.value,
    required this.onSelected,
  });

  final String title;
  final List<T> options;
  final String Function(T) labelOf;
  final T value;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return _QuestionScaffold(
      title: title,
      child: ListView(
        children: options
            .map((o) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ChoiceTile(
                    label: labelOf(o),
                    selected: o == value,
                    onTap: () => onSelected(o),
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class _QuestionMultiSelectPage<T> extends StatelessWidget {
  const _QuestionMultiSelectPage({
    required this.title,
    required this.options,
    required this.labelOf,
    required this.selected,
    required this.onToggle,
    required this.onNext,
    this.nextLabel = 'Next',
  });

  final String title;
  final List<T> options;
  final String Function(T) labelOf;
  final List<T> selected;
  final ValueChanged<T> onToggle;
  final VoidCallback onNext;
  final String nextLabel;

  @override
  Widget build(BuildContext context) {
    return _QuestionScaffold(
      title: title,
      child: ListView(
        children: options
            .map((o) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ChoiceTile(
                    label: labelOf(o),
                    selected: selected.contains(o),
                    onTap: () => onToggle(o),
                  ),
                ))
            .toList(),
      ),
      footer: FilledButton(onPressed: onNext, child: Text(nextLabel)),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
          child: Row(
            children: [
              Expanded(child: Text(label, style: Theme.of(context).textTheme.titleMedium)),
              if (selected) Icon(Icons.check_circle, color: scheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
