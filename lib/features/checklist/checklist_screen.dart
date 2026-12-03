import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/checklist_item.dart';
import '../../core/models/enums.dart';
import '../../core/models/user_profile.dart';
import '../../core/storage/local_store.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import '../home/readiness_provider.dart';
import '../onboarding/onboarding_controller.dart' as onboarding;
import '../settings/settings_screen.dart';
import '../what_now/alert_screen.dart';
import 'checklist_controller.dart';
import 'scenario_provider.dart';

class ChecklistScreen extends ConsumerWidget {
  const ChecklistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(checklistControllerProvider);
    final scenario = ref.watch(scenarioProvider);
    final readiness = ref.watch(scenarioReadinessProvider);
    final profile = LocalStore.loadProfile() ?? const UserProfile();

    return Scaffold(
      appBar: PhoneHeader(onBack: () => Navigator.of(context).pop(), showHome: true),
      body: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Could not load checklist: $e')),
        data: (items) {
          final scoped = itemsForScenario(items, scenario);
          final byCategory = <ChecklistCategory, List<ChecklistItem>>{};
          for (final item in scoped) {
            byCategory.putIfAbsent(item.category, () => []).add(item);
          }

          return SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: MonoLabel(
                        'WHAT IF · ${scenario == Scenario.powerCut ? "48-HOUR POWER CUT" : "FLOODING"}',
                      ),
                    ),
                    DropdownButton<Scenario>(
                      value: scenario,
                      underline: const SizedBox.shrink(),
                      items: Scenario.values
                          .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                          .toList(),
                      onChanged: (s) {
                        if (s != null) ref.read(scenarioProvider.notifier).state = s;
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.lavender,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'What we know about you: ${profile.area.isEmpty ? "area not set" : profile.area}, '
                          '${profile.householdSize} in household',
                          style: AppTheme.body.copyWith(fontSize: 13),
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          await LocalStore.setOnboardingComplete(false);
                          ref.invalidate(onboarding.onboardingControllerProvider);
                          if (context.mounted) {
                            final updated = await Navigator.of(context).pushNamed('/onboarding');
                            if (updated == true) {
                              await ref
                                  .read(checklistControllerProvider.notifier)
                                  .regenerateFromProfile();
                            }
                          }
                        },
                        child: const Text('Edit profile'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                CoverageCard(
                  covered: readiness.covered,
                  total: readiness.total,
                  label: 'essentials covered',
                ),
                const SizedBox(height: 16),
                if (scoped.isEmpty) const Text('No checklist items yet.'),
                for (final category in ChecklistCategory.values)
                  if (byCategory.containsKey(category))
                    _CategorySection(category: category, items: byCategory[category]!),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.small(
        heroTag: 'settings',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SettingsScreen()),
        ),
        child: const Icon(Icons.settings_outlined),
      ),
      bottomNavigationBar: ScreenFooterAction(
        label: 'See a demo alert',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AlertScreen()),
        ),
      ),
    );
  }
}

class _CategorySection extends ConsumerWidget {
  const _CategorySection({required this.category, required this.items});

  final ChecklistCategory category;
  final List<ChecklistItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(category.label, style: AppTheme.display.copyWith(fontSize: 15)),
          ),
          for (final item in items)
            CheckRow(
              title: item.title,
              subtitle: '${item.description}\nConfirmed by you · Source: ${item.source}',
              checked: item.completed,
              onTap: () => ref.read(checklistControllerProvider.notifier).toggleItem(item.id),
            ),
        ],
      ),
    );
  }
}
