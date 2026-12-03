import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import 'onboarding_controller.dart';

/// "Build my profile" onboarding flow, ported from the Figma Make
/// prototype's "From what if to what now." screen.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);

    return Scaffold(
      appBar: PhoneHeader(
        onBack: state.step > 0 ? controller.back : null,
        badge: 'SETUP ${state.step + 1}/${OnboardingController.totalSteps}',
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            TourProgress(step: state.step, total: OnboardingController.totalSteps),
            const SizedBox(height: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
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
        return _Step(
          kicker: 'ABOUT ME',
          title: 'From what if to what now.',
          art: true,
          sectionTitle: 'How many people live in your household?',
          sectionIcon: Icons.people_outline,
          child: _StepperRow(
            value: profile.householdSize,
            onChanged: controller.setHouseholdSize,
          ),
          footer: 'Next',
          onNext: controller.next,
        );
      case 1:
        return _Step(
          kicker: 'ABOUT ME',
          sectionTitle: 'Who lives with you?',
          sectionIcon: Icons.home_outlined,
          child: _YesNoPills(
            value: profile.hasChildren,
            onChanged: (v) {
              controller.setHasChildren(v);
              controller.next();
            },
            yesLabel: 'With children',
            noLabel: 'Just me / other adults',
          ),
        );
      case 2:
        if (!profile.hasChildren) {
          WidgetsBinding.instance.addPostFrameCallback((_) => controller.next());
          return const SizedBox.shrink();
        }
        return _Step(
          kicker: 'ABOUT ME',
          sectionTitle: 'Are any of the children infants (under 2)?',
          sectionIcon: Icons.child_care_outlined,
          child: _YesNoPills(
            value: profile.hasInfants,
            onChanged: (v) {
              controller.setHasInfants(v);
              controller.next();
            },
          ),
        );
      case 3:
        return _Step(
          kicker: 'ABOUT ME',
          sectionTitle: 'Does your household include any elderly residents?',
          sectionIcon: Icons.elderly_outlined,
          child: _YesNoPills(
            value: profile.hasElderly,
            onChanged: (v) {
              controller.setHasElderly(v);
              controller.next();
            },
          ),
        );
      case 4:
        return _Step(
          kicker: 'ANYTHING WE SHOULD PLAN FOR?',
          sectionTitle: 'Does anyone need fridge-stored medicine or other medical support?',
          sectionIcon: Icons.medical_services_outlined,
          child: _MultiPills<MedicalNeed>(
            options: MedicalNeed.values,
            labelOf: (m) => m.label,
            selected: profile.medicalNeeds,
            onToggle: controller.toggleMedicalNeed,
          ),
          footer: 'Next',
          onNext: controller.next,
        );
      case 5:
        return _Step(
          kicker: 'ANYTHING WE SHOULD PLAN FOR?',
          sectionTitle: 'Do you have any pets?',
          sectionIcon: Icons.pets_outlined,
          child: _MultiPills<PetType>(
            options: PetType.values,
            labelOf: (p) => p.label,
            selected: profile.pets,
            onToggle: controller.togglePet,
          ),
          footer: 'Next',
          onNext: controller.next,
        );
      case 6:
        return _Step(
          kicker: 'ANYTHING WE SHOULD PLAN FOR?',
          sectionTitle: 'What type of property do you live in?',
          sectionIcon: Icons.house_outlined,
          child: _SinglePills<PropertyType>(
            options: PropertyType.values,
            labelOf: (p) => p.label,
            value: profile.propertyType,
            onSelected: (v) {
              controller.setPropertyType(v);
              controller.next();
            },
          ),
        );
      case 7:
        return _Step(
          kicker: 'ANYTHING WE SHOULD PLAN FOR?',
          sectionTitle: 'Do you own or have regular access to a vehicle?',
          sectionIcon: Icons.directions_car_outlined,
          child: _YesNoPills(
            value: profile.hasVehicle,
            onChanged: (v) {
              controller.setHasVehicle(v);
              controller.next();
            },
          ),
        );
      case 8:
        return _Step(
          kicker: 'WHERE ARE YOU BASED?',
          sectionTitle: 'Town or postcode area',
          sectionIcon: Icons.location_on_outlined,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: _AreaField(initialValue: profile.area, onChanged: controller.setArea),
          ),
          footer: 'Next',
          onNext: controller.next,
        );
      case 9:
        return _Step(
          kicker: 'WHAT DO YOU DO?',
          sectionTitle: 'What best describes your work?',
          sectionIcon: Icons.work_outline,
          child: _SinglePills<Job>(
            options: Job.values,
            labelOf: (j) => j.label,
            value: profile.job,
            onSelected: (v) {
              controller.setJob(v);
              controller.next();
            },
          ),
        );
      case 10:
        return _Step(
          kicker: 'HOW DO YOU GET AROUND?',
          sectionTitle: 'How do you usually get around?',
          sectionIcon: Icons.directions_outlined,
          child: _SinglePills<Transport>(
            options: Transport.values,
            labelOf: (t) => t.label,
            value: profile.transport,
            onSelected: (v) {
              controller.setTransport(v);
              controller.next();
            },
          ),
        );
      case 11:
        return _Step(
          kicker: "WHAT'S READY AT HOME?",
          sectionTitle: 'Which types of emergency are you most concerned about?',
          sectionIcon: Icons.warning_amber_outlined,
          child: _MultiPills<DisasterConcern>(
            options: DisasterConcern.values,
            labelOf: (d) => d.label,
            selected: profile.disasterConcerns,
            onToggle: controller.toggleDisasterConcern,
          ),
          footer: 'Build my checklist',
          onNext: () async {
            await controller.complete();
            onComplete();
          },
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

class _AreaField extends StatefulWidget {
  const _AreaField({required this.initialValue, required this.onChanged});

  final String initialValue;
  final ValueChanged<String> onChanged;

  @override
  State<_AreaField> createState() => _AreaFieldState();
}

class _AreaFieldState extends State<_AreaField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      decoration: const InputDecoration(hintText: 'e.g. Bristol, BS1'),
      onChanged: widget.onChanged,
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.kicker,
    required this.sectionTitle,
    required this.sectionIcon,
    required this.child,
    this.title,
    this.art = false,
    this.footer,
    this.onNext,
  });

  final String kicker;
  final String sectionTitle;
  final IconData sectionIcon;
  final Widget child;
  final String? title;
  final bool art;
  final String? footer;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (art) ...[
          TourArt(title: title ?? ''),
          const SizedBox(height: 16),
        ],
        MonoLabel(kicker),
        const SizedBox(height: 10),
        Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.lavender,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(sectionIcon, color: AppColors.accent, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(sectionTitle, style: AppTheme.display.copyWith(fontSize: 19)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(child: SingleChildScrollView(child: child)),
        if (footer != null) ScreenFooterAction(label: footer!, onPressed: onNext),
      ],
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton.filledTonal(
            iconSize: 28,
            onPressed: value > 1 ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Text('$value', style: AppTheme.display.copyWith(fontSize: 40)),
          ),
          IconButton.filledTonal(
            iconSize: 28,
            onPressed: value < 12 ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

class _YesNoPills extends StatelessWidget {
  const _YesNoPills({
    required this.value,
    required this.onChanged,
    this.yesLabel = 'Yes',
    this.noLabel = 'No',
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String yesLabel;
  final String noLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ChoicePill(label: yesLabel, selected: value, onTap: () => onChanged(true)),
        ),
        ChoicePill(label: noLabel, selected: !value, onTap: () => onChanged(false)),
      ],
    );
  }
}

class _SinglePills<T> extends StatelessWidget {
  const _SinglePills({
    required this.options,
    required this.labelOf,
    required this.value,
    required this.onSelected,
  });

  final List<T> options;
  final String Function(T) labelOf;
  final T? value;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: options
          .map((o) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ChoicePill(
                  label: labelOf(o),
                  selected: o == value,
                  onTap: () => onSelected(o),
                ),
              ))
          .toList(),
    );
  }
}

class _MultiPills<T> extends StatelessWidget {
  const _MultiPills({
    required this.options,
    required this.labelOf,
    required this.selected,
    required this.onToggle,
  });

  final List<T> options;
  final String Function(T) labelOf;
  final List<T> selected;
  final ValueChanged<T> onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: options
          .map((o) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ChoicePill(
                  label: labelOf(o),
                  selected: selected.contains(o),
                  onTap: () => onToggle(o),
                ),
              ))
          .toList(),
    );
  }
}
