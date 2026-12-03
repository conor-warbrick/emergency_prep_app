import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/local_store.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import '../checklist/checklist_screen.dart';
import '../learn/learn_list_screen.dart';
import '../settings/settings_screen.dart';
import '../what_now/alert_screen.dart';
import '../what_now/perishables_screen.dart';
import 'readiness_provider.dart';

/// Home hub for returning users: coverage card, "What Now" entry, Learn,
/// Perishables and Settings.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readiness = ref.watch(overallReadinessProvider);

    return Scaffold(
      appBar: PhoneHeader(
        onBack: null,
        badge: '${LocalStore.points} PTS',
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const MonoLabel('Home'),
            const SizedBox(height: 8),
            CoverageCard(
              covered: readiness.covered,
              total: readiness.total,
              label: 'essentials covered overall',
            ),
            const SizedBox(height: 16),
            _HomeTile(
              icon: Icons.bolt_outlined,
              title: 'What Now',
              subtitle: 'See your tailored response plan',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AlertScreen()),
              ),
            ),
            _HomeTile(
              icon: Icons.checklist_outlined,
              title: 'Your checklist',
              subtitle: 'Review and confirm what you have',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ChecklistScreen()),
              ),
            ),
            _HomeTile(
              icon: Icons.menu_book_outlined,
              title: 'Learn',
              subtitle: 'What is... articles and scenario drills',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const LearnListScreen()),
              ),
            ),
            _HomeTile(
              icon: Icons.inventory_2_outlined,
              title: 'Perishables',
              subtitle: 'Track expiry dates for stored supplies',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PerishablesScreen()),
              ),
            ),
            _HomeTile(
              icon: Icons.settings_outlined,
              title: 'Settings',
              subtitle: 'Reminders and your profile',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
            ),
            const SizedBox(height: 12),
            if (LocalStore.badges.isNotEmpty || LocalStore.streak > 0)
              Text(
                '${LocalStore.badges.length} badge(s) · streak ${LocalStore.streak} day(s)',
                style: AppTheme.body.copyWith(color: AppColors.muted, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }
}

class _HomeTile extends StatelessWidget {
  const _HomeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: AppColors.accent),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
