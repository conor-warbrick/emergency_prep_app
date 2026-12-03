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
import 'perishables_screen.dart';
import 'plan_builder.dart';

/// Offline pack screen: expandable sections bundled and stored for offline
/// use, plus a Perishables entry point.
class OfflinePackScreen extends ConsumerStatefulWidget {
  const OfflinePackScreen({super.key});

  @override
  ConsumerState<OfflinePackScreen> createState() => _OfflinePackScreenState();
}

class _OfflinePackScreenState extends ConsumerState<OfflinePackScreen> {
  bool _saved = LocalStore.offlinePackSaved;

  @override
  Widget build(BuildContext context) {
    final profile = LocalStore.loadProfile() ?? const UserProfile();
    final scenario = ref.watch(scenarioProvider);
    final checklist = ref.watch(checklistControllerProvider).valueOrNull ?? [];
    final steps = PlanBuilder.build(profile: profile, checklist: checklist, scenario: scenario);
    final area = profile.area.trim().isEmpty ? 'your area' : profile.area.trim();

    const guide = 'Use a torch rather than candles. Keep the fridge and freezer doors closed. '
        'Follow your network operator for current information.';
    const phrases = '"Is there a power cut in this area?" · "Where can I charge my phone?" · '
        '"Could you help me contact the network operator?"';
    final planText = steps.map((s) => '${s.title}: ${s.detail}').join(' ');

    return Theme(
      data: AppTheme.crisis,
      child: Builder(builder: (context) {
        final theme = Theme.of(context);
        return Scaffold(
          appBar: PhoneHeader(onBack: () => Navigator.of(context).pop(), showHome: true),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                const MonoLabel('Offline pack', color: AppColors.crisisAccent),
                const SizedBox(height: 4),
                Text('Available without a connection', style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13)),
                const SizedBox(height: 16),
                PackRow(
                  icon: Icons.menu_book_outlined,
                  title: 'Situation guide',
                  detail: 'What to do in a ${scenario.label.toLowerCase()}',
                  body: Text(guide, style: theme.textTheme.bodyLarge),
                ),
                PackRow(
                  icon: Icons.map_outlined,
                  title: 'Offline area map',
                  detail: 'Sample map · not for navigation',
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomPaint(size: const Size(double.infinity, 90), painter: _MapSketchPainter()),
                      const SizedBox(height: 8),
                      Text('This sketch shows where an offline map for $area would appear.',
                          style: theme.textTheme.bodyLarge),
                    ],
                  ),
                ),
                PackRow(
                  icon: Icons.translate_outlined,
                  title: 'Local phrases',
                  detail: 'English · United Kingdom',
                  body: Text(phrases, style: theme.textTheme.bodyLarge),
                ),
                PackRow(
                  icon: Icons.list_alt_outlined,
                  title: 'Your action plan',
                  detail: '${steps.length} steps for your household',
                  body: Text(planText, style: theme.textTheme.bodyLarge),
                ),
                PackRow(
                  icon: Icons.inventory_2_outlined,
                  title: 'Perishables',
                  detail: 'Track expiry dates for stored supplies',
                  body: Text('Open the Perishables screen to set expiry dates and reminders.',
                      style: theme.textTheme.bodyLarge),
                  trailing: TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const PerishablesScreen()),
                    ),
                    child: const Text('Open'),
                  ),
                ),
                const SizedBox(height: 12),
                if (_saved)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.crisisLavender,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('Saved for offline use', style: theme.textTheme.bodyLarge),
                  ),
                const SizedBox(height: 12),
                const DisclaimerText('Sample content only. Not for emergency use.'),
                if (_saved) ...[
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                    child: const Text('Back to home'),
                  ),
                ],
              ],
            ),
          ),
          bottomNavigationBar: ScreenFooterAction(
            label: _saved ? 'Saved for offline use' : 'Save offline pack',
            onPressed: _saved
                ? null
                : () async {
                    await LocalStore.saveOfflinePackSnapshot({
                      'area': area,
                      'scenario': scenario.name,
                      'guide': guide,
                      'phrases': phrases,
                      'plan': planText,
                      'savedAt': DateTime.now().toIso8601String(),
                    });
                    setState(() => _saved = true);
                  },
          ),
        );
      }),
    );
  }
}

class _MapSketchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = AppColors.lavender;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
      bg,
    );
    final river = Paint()
      ..color = AppColors.lavenderLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11;
    final path = Path()
      ..moveTo(-10, size.height * 0.7)
      ..quadraticBezierTo(size.width * 0.4, size.height * 0.4, size.width + 10, size.height * 0.55);
    canvas.drawPath(path, river);

    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4;
    canvas.drawLine(Offset(size.width * 0.15, 0), Offset(size.width * 0.3, size.height), roadPaint);
    canvas.drawLine(Offset(size.width * 0.5, 0), Offset(size.width * 0.65, size.height), roadPaint);
    canvas.drawLine(Offset(0, size.height * 0.25), Offset(size.width, size.height * 0.4), roadPaint);

    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 8, Paint()..color = AppColors.accent);
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
