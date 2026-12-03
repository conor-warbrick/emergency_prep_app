import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/enums.dart';
import '../../core/models/user_profile.dart';
import '../../core/storage/local_store.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import '../checklist/checklist_controller.dart';
import '../checklist/checklist_section.dart';
import '../checklist/scenario_provider.dart';
import '../learn/learn_detail_screen.dart';
import '../learn/learn_list_screen.dart';
import '../learn/learn_repository.dart';
import '../learn/what_if_presentation.dart';
import '../onboarding/onboarding_controller.dart' as onboarding;
import '../settings/settings_screen.dart';
import '../what_now/alert_screen.dart';
import '../what_now/perishables_screen.dart';
import 'readiness_provider.dart';

/// Home: the Readiness checker dashboard (with the checklist built in),
/// What If scenarios, and Trigger Example Live Event at the bottom.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(checklistControllerProvider);
    final scenario = ref.watch(scenarioProvider);
    final scenarioReadiness = ref.watch(scenarioReadinessProvider);
    final overall = ref.watch(overallReadinessProvider);
    final profile = LocalStore.loadProfile() ?? const UserProfile();

    return Scaffold(
      appBar: PhoneHeader(onBack: null, badge: '${LocalStore.points} PTS'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            KickerChip(icon: Icons.bolt_outlined, label: 'What if a storm cuts the power?'),
            const SizedBox(height: 12),
            Text('Readiness checker', style: AppTheme.display.copyWith(fontSize: 32, height: 1)),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    _profileSummary(profile),
                    style: AppTheme.body.copyWith(fontSize: 12, color: AppColors.muted),
                  ),
                ),
                TextButton(
                  onPressed: () => _editProfile(context, ref),
                  child: const Text('Edit profile', style: TextStyle(decoration: TextDecoration.underline)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final s in Scenario.values) ...[
                  ChoicePill(
                    label: s.label,
                    selected: scenario == s,
                    onTap: () => ref.read(scenarioProvider.notifier).state = s,
                  ),
                  if (s != Scenario.values.last) const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 14),
            CoverageCard(
              covered: scenarioReadiness.covered,
              total: scenarioReadiness.total,
              label: 'Checklist items ready',
              caption: "Based on what you've confirmed, not a forecast.",
            ),
            const SizedBox(height: 8),
            Text(
              '${overall.covered} of ${overall.total} essentials ready across all scenarios',
              style: AppTheme.body.copyWith(fontSize: 11, color: AppColors.muted),
            ),
            if (profile.medicalNeeds.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFECD8),
                  border: Border.all(color: const Color(0xFFEFD5B5)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.medication_outlined, color: Color(0xFF874522), size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Medicine check', style: AppTheme.body.copyWith(fontWeight: FontWeight.w700, fontSize: 12)),
                          Text('Keep a few extra days of medication on hand.',
                              style: AppTheme.body.copyWith(fontSize: 11, color: AppColors.muted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            Text("What's at home?", style: AppTheme.display.copyWith(fontSize: 20)),
            const SizedBox(height: 10),
            itemsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Text('Could not load checklist: $e'),
              data: (items) {
                final scoped = itemsForScenario(items, scenario);
                return ChecklistSection(items: scoped);
              },
            ),
            const SizedBox(height: 8),
            const DisclaimerText('Self-reported - tick items as you confirm you have them.'),
            const SizedBox(height: 28),
            Text('What If', style: AppTheme.display.copyWith(fontSize: 20)),
            const SizedBox(height: 4),
            Text('Short guides for common emergencies.',
                style: AppTheme.body.copyWith(fontSize: 12, color: AppColors.muted)),
            const SizedBox(height: 12),
            Consumer(builder: (context, ref, _) {
              final articlesAsync = ref.watch(learnArticlesProvider);
              return articlesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) => Text('Could not load content: $e'),
                data: (articles) => GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: articles.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.35,
                  ),
                  itemBuilder: (context, i) {
                    final a = articles[i];
                    return ScenarioCard(
                      icon: whatIfIcon(a.id),
                      title: whatIfTitle(a),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => LearnDetailScreen(article: a)),
                      ),
                    );
                  },
                ),
              );
            }),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LearnListScreen()),
                ),
                child: const Text('See all + scenario drills'),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _LinkTile(
                    icon: Icons.inventory_2_outlined,
                    title: 'Perishables',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const PerishablesScreen()),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _LinkTile(
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                ),
              ],
            ),
            if (LocalStore.badges.isNotEmpty || LocalStore.streak > 0) ...[
              const SizedBox(height: 10),
              Text(
                '${LocalStore.badges.length} badge(s) - streak ${LocalStore.streak} day(s)',
                style: AppTheme.body.copyWith(color: AppColors.muted, fontSize: 12),
              ),
            ],
            const SizedBox(height: 28),
            _TriggerEventCard(
              onTrigger: () {
                ref.read(scenarioProvider.notifier).state = Scenario.flooding;
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AlertScreen()));
              },
            ),
          ],
        ),
      ),
    );
  }

  String _profileSummary(UserProfile profile) {
    final parts = <String>[
      profile.area.trim().isEmpty ? 'Area not set' : profile.area.trim(),
      '${profile.householdSize} ${profile.householdSize == 1 ? "person" : "people"}',
      if (profile.medicalNeeds.isNotEmpty) '${profile.medicalNeeds.length} medical need(s)',
    ];
    return parts.join(' · ');
  }

  Future<void> _editProfile(BuildContext context, WidgetRef ref) async {
    await LocalStore.setOnboardingComplete(false);
    ref.invalidate(onboarding.onboardingControllerProvider);
    if (!context.mounted) return;
    final updated = await Navigator.of(context).pushNamed('/onboarding');
    if (updated == true) {
      await ref.read(checklistControllerProvider.notifier).regenerateFromProfile();
    }
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(icon, color: AppColors.accent),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _TriggerEventCard extends StatelessWidget {
  const _TriggerEventCard({required this.onTrigger});

  final VoidCallback onTrigger;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.crisisBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.thunderstorm_outlined, color: AppColors.crisisAccent, size: 18),
              const SizedBox(width: 8),
              Text('TRIGGER EXAMPLE LIVE EVENT',
                  style: AppTheme.mono.copyWith(fontSize: 10, color: AppColors.crisisAccent)),
            ],
          ),
          const SizedBox(height: 10),
          Text('Storm Shifan', style: AppTheme.display.copyWith(fontSize: 20, color: AppColors.crisisInk)),
          const SizedBox(height: 4),
          Text(
            'See how What Now. guides you through a fictional flooding and power-cut scenario.',
            style: AppTheme.body.copyWith(fontSize: 12, color: AppColors.crisisMuted),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.crisisAccent,
                foregroundColor: AppColors.crisisBg,
              ),
              onPressed: onTrigger,
              child: const Text('Trigger example event'),
            ),
          ),
        ],
      ),
    );
  }
}
