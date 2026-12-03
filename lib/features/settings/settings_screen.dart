import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/notifications/notification_service.dart';
import '../../core/storage/local_store.dart';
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
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Weekly reminder to check your kit'),
            subtitle: const Text('A local notification every Sunday morning'),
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
          const Divider(),
          ListTile(
            leading: const Icon(Icons.refresh),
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
    );
  }
}
