import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/enums.dart';
import '../../core/models/user_profile.dart';
import '../../core/storage/local_store.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import '../checklist/checklist_controller.dart';
import '../checklist/scenario_provider.dart';
import 'offline_pack_screen.dart';
import 'plan_builder.dart';

/// "What Now" response plan screen: numbered, tailored action steps that can
/// be ticked off (covering the "here and now" checklist requirement).
class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key});

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  late Set<String> _completed = LocalStore.completedPlanSteps;

  @override
  Widget build(BuildContext context) {
    final profile = LocalStore.loadProfile() ?? const UserProfile();
    final scenario = ref.watch(scenarioProvider);
    final checklist = ref.watch(checklistControllerProvider).valueOrNull ?? [];
    final steps = PlanBuilder.build(profile: profile, checklist: checklist, scenario: scenario);
    final area = profile.area.trim().isEmpty ? 'your area' : profile.area.trim();

    return Theme(
      data: AppTheme.crisis,
      child: Scaffold(
        appBar: PhoneHeader(onBack: () => Navigator.of(context).pop(), showHome: true),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              PlanHero(
                kicker: 'Your response plan',
                title: 'What Now',
                subtitle: '${scenario.label} · $area',
              ),
              const SizedBox(height: 20),
              const MonoLabel('Do these first', color: AppColors.crisisAccent),
              const SizedBox(height: 4),
              Text('Tailored to your household', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 12),
              for (var i = 0; i < steps.length; i++) _PlanStepTile(
                index: i + 1,
                step: steps[i],
                checked: _completed.contains(steps[i].id),
                onToggle: () async {
                  final id = steps[i].id;
                  setState(() {
                    _completed.contains(id) ? _completed.remove(id) : _completed.add(id);
                  });
                  await LocalStore.setPlanStepCompleted(id, _completed.contains(id));
                },
              ),
            ],
          ),
        ),
        bottomNavigationBar: ScreenFooterAction(
          label: 'View offline pack',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const OfflinePackScreen()),
          ),
        ),
      ),
    );
  }
}

class _PlanStepTile extends StatelessWidget {
  const _PlanStepTile({
    required this.index,
    required this.step,
    required this.checked,
    required this.onToggle,
  });

  final int index;
  final PlanStep step;
  final bool checked;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerTheme.color ?? AppColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(index.toString().padLeft(2, '0'),
              style: AppTheme.mono.copyWith(fontSize: 16, color: theme.colorScheme.primary)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(step.title, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(step.detail, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13)),
                const SizedBox(height: 6),
                Text(step.reason, style: AppTheme.mono.copyWith(fontSize: 9, color: theme.colorScheme.primary)),
              ],
            ),
          ),
          Checkbox(value: checked, onChanged: (_) => onToggle()),
        ],
      ),
    );
  }
}
