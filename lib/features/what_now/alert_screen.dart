import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/local_store.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import 'plan_screen.dart';

/// "Local power cut" demo alert screen.
class AlertScreen extends ConsumerWidget {
  const AlertScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = LocalStore.loadProfile();
    final area = (profile?.area.trim().isNotEmpty ?? false) ? profile!.area.trim() : 'your area';

    return Theme(
      data: AppTheme.crisis,
      child: Scaffold(
        appBar: PhoneHeader(
          onBack: () => Navigator.of(context).pop(),
          badge: 'ILLUSTRATIVE ALERT',
          showHome: true,
        ),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const MonoLabel('Illustrative local alert', color: AppColors.crisisAccent),
                const SizedBox(height: 12),
                const AlertArt(),
                const SizedBox(height: 20),
                Text('Storm Shifan', style: AppTheme.display.copyWith(fontSize: 26, color: AppColors.crisisInk)),
                const SizedBox(height: 4),
                Text('Flooding and power outages',
                    style: AppTheme.body.copyWith(color: AppColors.crisisInk, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text(
                  'A fictional storm exercise - see how What Now. would guide you through it.',
                  style: AppTheme.body.copyWith(color: AppColors.crisisMuted),
                ),
                const SizedBox(height: 20),
                DetailRows(rows: [
                  MapEntry('Area', area),
                  const MapEntry('Scenario time', 'Today, 6:42pm'),
                  const MapEntry('Example source', 'Met Office (demo)'),
                ]),
                const Spacer(),
                const DisclaimerText('Fictional storm exercise, not a live warning.'),
              ],
            ),
          ),
        ),
        bottomNavigationBar: ScreenFooterAction(
          label: 'See what to do now',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const PlanScreen()),
          ),
        ),
      ),
    );
  }
}
