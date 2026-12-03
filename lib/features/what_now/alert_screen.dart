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
          badge: 'DEMO ALERT · NOT LIVE',
          showHome: true,
        ),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const MonoLabel('DEMO ALERT · NOT LIVE', color: AppColors.crisisAccent),
                const SizedBox(height: 12),
                const AlertArt(),
                const SizedBox(height: 20),
                Text('Local power cut', style: AppTheme.display.copyWith(fontSize: 24, color: AppColors.crisisInk)),
                const SizedBox(height: 8),
                Text(
                  'This is a sample alert so you can see how What Now. would guide you through a real power cut.',
                  style: AppTheme.body.copyWith(color: AppColors.crisisMuted),
                ),
                const SizedBox(height: 20),
                DetailRows(rows: [
                  MapEntry('Area', area),
                  const MapEntry('Example time', 'Today, 6:42pm'),
                  const MapEntry('Source', 'Network operator (demo)'),
                ]),
                const Spacer(),
                const DisclaimerText('Sample content only. Not for emergency use.'),
              ],
            ),
          ),
        ),
        bottomNavigationBar: ScreenFooterAction(
          label: 'Open What Now',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const PlanScreen()),
          ),
        ),
      ),
    );
  }
}
