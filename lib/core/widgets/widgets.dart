import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'app_logo.dart';

/// Header bar ported from `.phone-header`: optional back button, brand mark
/// + wordmark, and a mono badge (e.g. "SETUP 1/2", "DEMO").
class PhoneHeader extends StatelessWidget implements PreferredSizeWidget {
  const PhoneHeader({super.key, this.onBack, this.badge, this.showHome = false});

  final VoidCallback? onBack;
  final String? badge;

  /// Shows a button that pops every route back to the dashboard. Set this on
  /// any screen that isn't the home screen itself, so users are never stuck
  /// more than one tap away from the dashboard.
  final bool showHome;

  @override
  Size get preferredSize => const Size.fromHeight(66);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        child: Row(
          children: [
            if (onBack != null)
              _BackButton(onTap: onBack!)
            else
              const SizedBox(width: 35),
            const SizedBox(width: 9),
            const AppLogo(size: 34, radius: 9),
            const SizedBox(width: 9),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: 'ReadyTogether', style: AppTheme.display.copyWith(fontSize: 18)),
                  TextSpan(
                    text: '.',
                    style: AppTheme.display.copyWith(fontSize: 18, color: AppColors.accent),
                  ),
                ],
              ),
            ),
            const Spacer(),
            if (showHome) _HomeButton(onTap: () => Navigator.of(context).popUntil((r) => r.isFirst)),
            if (showHome && badge != null) const SizedBox(width: 8),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.lavender,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badge!,
                  style: AppTheme.mono.copyWith(fontSize: 9),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 35,
        height: 35,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE8E2ED)),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Icon(Icons.arrow_back, size: 18, color: Color(0xFF514762)),
      ),
    );
  }
}

class _HomeButton extends StatelessWidget {
  const _HomeButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 35,
        height: 35,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE8E2ED)),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Icon(Icons.home_outlined, size: 18, color: Color(0xFF514762)),
      ),
    );
  }
}

/// Thin step dots, e.g. onboarding tour progress.
class TourProgress extends StatelessWidget {
  const TourProgress({super.key, required this.step, required this.total});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: List.generate(total, (i) {
          return Expanded(
            child: Container(
              margin: const EdgeInsets.only(right: 4),
              height: 4,
              decoration: BoxDecoration(
                gradient: i <= step ? AppColors.brandGradient : null,
                color: i <= step ? null : AppColors.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Uppercase mono "kicker" label, e.g. "ABOUT ME" or "WHAT IF · 48-HOUR POWER CUT".
class MonoLabel extends StatelessWidget {
  const MonoLabel(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTheme.mono.copyWith(fontSize: 11, color: color ?? AppColors.accentDark),
    );
  }
}

/// Pill-shaped choice chip (single or multi select), lavender when selected.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.lavender : AppColors.panel,
      borderRadius: BorderRadius.circular(10),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border(
              top: BorderSide(color: selected ? AppColors.lavenderLine : AppColors.line),
              right: BorderSide(color: selected ? AppColors.lavenderLine : AppColors.line),
              bottom: BorderSide(color: selected ? AppColors.lavenderLine : AppColors.line),
              left: BorderSide(color: selected ? AppColors.accent : AppColors.line, width: selected ? 3 : 1),
            ),
            boxShadow: selected
                ? [BoxShadow(color: AppColors.accent.withValues(alpha: 0.12), blurRadius: 10, offset: const Offset(0, 3))]
                : null,
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: selected ? AppColors.accent : AppColors.muted),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  label,
                  style: AppTheme.body.copyWith(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              if (selected) const Icon(Icons.check, size: 18, color: AppColors.accent),
            ],
          ),
        ),
      ),
    );
  }
}

/// A single checklist row with a checkbox-style tap target.
class CheckRow extends StatelessWidget {
  const CheckRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.checked,
    required this.onTap,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final bool checked;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 22,
              height: 22,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                color: checked ? AppColors.accent : Colors.transparent,
                border: Border.all(color: checked ? AppColors.accent : AppColors.line, width: 1.5),
                borderRadius: BorderRadius.circular(6),
              ),
              child: checked ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTheme.body.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTheme.body.copyWith(fontSize: 13, color: AppColors.muted)),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

/// "X of N essentials covered" card with a segmented bar.
class CoverageCard extends StatelessWidget {
  const CoverageCard({super.key, required this.covered, required this.total, required this.label});

  final int covered;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '$covered', style: AppTheme.display.copyWith(fontSize: 34)),
                TextSpan(
                  text: ' of $total',
                  style: AppTheme.display.copyWith(fontSize: 20, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: AppTheme.body.copyWith(color: AppColors.muted, fontSize: 13)),
          const SizedBox(height: 12),
          Row(
            children: List.generate(total == 0 ? 1 : total, (i) {
              final filled = total > 0 && i < covered;
              return Expanded(
                child: Container(
                  height: 8,
                  margin: EdgeInsets.only(right: i == total - 1 ? 0 : 4),
                  decoration: BoxDecoration(
                    color: filled ? AppColors.accent : AppColors.lavender,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

/// Purple hero card for the "What Now" response plan screen, with a
/// lightweight contour-line background.
class PlanHero extends StatelessWidget {
  const PlanHero({super.key, required this.kicker, required this.title, required this.subtitle});

  final String kicker;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(gradient: AppColors.brandGradient),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: ContoursPainter())),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kicker.toUpperCase(),
                  style: AppTheme.mono.copyWith(color: AppColors.lime, fontSize: 11),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: AppTheme.display.copyWith(color: Colors.white, fontSize: 30),
                ),
                const SizedBox(height: 6),
                Text(subtitle, style: AppTheme.body.copyWith(color: Colors.white70, fontSize: 14)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Faint curved contour lines used behind [PlanHero] and the tour art.
class ContoursPainter extends CustomPainter {
  const ContoursPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;
    for (var i = 0; i < 4; i++) {
      final path = Path();
      final yOffset = size.height * (0.2 + i * 0.22);
      path.moveTo(-20, yOffset);
      path.quadraticBezierTo(
        size.width * 0.4,
        yOffset - 30 - i * 6,
        size.width + 20,
        yOffset + 10,
      );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Simple illustrative banner for onboarding ("From what if to what now.").
class TourArt extends StatelessWidget {
  const TourArt({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 140,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(color: AppColors.lavender),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _AccentContoursPainter(),
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                title,
                style: AppTheme.display.copyWith(fontSize: 22, color: AppColors.accentDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccentContoursPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.lavenderLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11;
    for (var i = 0; i < 3; i++) {
      final path = Path();
      final yOffset = size.height * (0.1 + i * 0.3);
      path.moveTo(-10, yOffset);
      path.quadraticBezierTo(size.width * 0.5, yOffset - 24, size.width + 10, yOffset + 8);
      canvas.drawPath(path, paint);
    }
    final dotPaint = Paint()..color = AppColors.accent;
    canvas.drawCircle(Offset(size.width - 40, 36), 10, dotPaint);
    canvas.drawCircle(Offset(size.width - 40, 36), 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Pulsing bell illustration for the demo alert screen.
class AlertArt extends StatelessWidget {
  const AlertArt({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: AppColors.alertWarm,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 64,
        height: 64,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: Icon(Icons.notifications_active, color: AppColors.alertInk, size: 30),
      ),
    );
  }
}

/// Label/value rows, e.g. area / time / source on the alert screen.
class DetailRows extends StatelessWidget {
  const DetailRows({super.key, required this.rows});

  final List<MapEntry<String, String>> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: rows
          .map((e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(e.key, style: AppTheme.body.copyWith(color: AppColors.muted)),
                    ),
                    Expanded(
                      child: Text(
                        e.value,
                        textAlign: TextAlign.right,
                        style: AppTheme.body.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ))
          .toList(),
    );
  }
}

/// Expandable row used on the offline pack screen.
class PackRow extends StatefulWidget {
  const PackRow({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    required this.body,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String detail;
  final Widget body;
  final Widget? trailing;

  @override
  State<PackRow> createState() => _PackRowState();
}

class _PackRowState extends State<PackRow> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(widget.icon, color: AppColors.accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.title, style: AppTheme.body.copyWith(fontWeight: FontWeight.w600)),
                        Text(widget.detail,
                            style: AppTheme.body.copyWith(fontSize: 12, color: AppColors.muted)),
                      ],
                    ),
                  ),
                  if (widget.trailing != null) widget.trailing!,
                  Icon(_expanded ? Icons.expand_less : Icons.expand_more, color: AppColors.muted),
                ],
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Align(alignment: Alignment.centerLeft, child: widget.body),
            ),
        ],
      ),
    );
  }
}

/// Sticky full-width accent footer action button.
class ScreenFooterAction extends StatelessWidget {
  const ScreenFooterAction({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      decoration: const BoxDecoration(
        color: AppColors.paper,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: FilledButton(onPressed: onPressed, child: Text(label)),
      ),
    );
  }
}

/// Small print disclaimer text used throughout.
class DisclaimerText extends StatelessWidget {
  const DisclaimerText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTheme.body.copyWith(fontSize: 11, color: AppColors.muted),
    );
  }
}
