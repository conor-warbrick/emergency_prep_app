import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/notifications/notification_service.dart';
import '../../core/storage/local_store.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import '../checklist/checklist_controller.dart';
import '../onboarding/onboarding_controller.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late bool _remindersEnabled = LocalStore.remindersEnabled;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PhoneHeader(onBack: () => Navigator.of(context).pop(), showHome: true),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const MonoLabel('Settings'),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: AppColors.panel,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Weekly reminder to check your kit'),
                    subtitle: const Text('A local notification every Sunday morning'),
                    activeColor: AppColors.accent,
                    value: _remindersEnabled,
                    onChanged: (value) async {
                      setState(() => _remindersEnabled = value);
                      await LocalStore.setRemindersEnabled(value);
                      if (value) {
                        await NotificationService.scheduleWeeklyReminder();
                      } else {
                        await NotificationService.cancelWeeklyReminder();
                      }
                    },
                  ),
                  const Divider(height: 1, color: AppColors.line),
                  ListTile(
                    leading: const Icon(Icons.refresh, color: AppColors.accent),
                    title: const Text('Redo the questionnaire'),
                    subtitle: const Text('Update your household details and regenerate the checklist'),
                    onTap: () async {
                      await LocalStore.setOnboardingComplete(false);
                      ref.invalidate(onboardingControllerProvider);
                      if (context.mounted) {
                        final updated = await Navigator.of(context).pushNamed('/onboarding');
                        if (updated == true) {
                          await ref.read(checklistControllerProvider.notifier).regenerateFromProfile();
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
