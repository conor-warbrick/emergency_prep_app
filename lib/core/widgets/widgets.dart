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
                  TextSpan(text: 'What Now', style: AppTheme.display.copyWith(fontSize: 18)),
                  TextSpan(
                    text: '.',
                    style: AppTheme.display.copyWith(fontSize: 18, color: AppColors.lime),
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

/// Step progress bar ported from Figma's `.tour-progress`: a thin top-border
/// track that fills left-to-right, with a "0X / TOTAL" mono counter.
class TourProgress extends StatelessWidget {
  const TourProgress({super.key, required this.step, required this.total});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    final fraction = total == 0 ? 0.0 : (step + 1) / total;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 3,
              backgroundColor: AppColors.line,
              valueColor: const AlwaysStoppedAnimation(AppColors.accent),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '0${step + 1} / 0$total',
            style: AppTheme.mono.copyWith(fontSize: 10, color: AppColors.muted),
          ),
        ],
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
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: selected ? AppColors.accent : AppColors.line, width: selected ? 1.5 : 1),
            boxShadow: selected
                ? [BoxShadow(color: AppColors.accent.withValues(alpha: 0.18), blurRadius: 0, spreadRadius: 1, offset: Offset.zero)]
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
              width: 20,
              height: 20,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                color: checked ? AppColors.accent : Colors.transparent,
                border: Border.all(color: checked ? AppColors.accent : AppColors.lavenderLine, width: 1.5),
                borderRadius: BorderRadius.circular(5),
              ),
              child: checked ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTheme.body.copyWith(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTheme.body.copyWith(fontSize: 11, color: AppColors.muted)),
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

/// Small status pill shown at the end of a [CheckRow]: Ready (lime, when
/// confirmed), Priority (orange, for urgent items) or Confirm (lavender).
class StatusPill extends StatelessWidget {
  const StatusPill.ready({super.key})
      : label = 'Ready',
        background = AppColors.lime,
        foreground = const Color(0xFF2B3B0F);
  const StatusPill.priority({super.key})
      : label = 'Priority',
        background = const Color(0xFFFFE5CC),
        foreground = const Color(0xFF874522);
  const StatusPill.confirm({super.key})
      : label = 'Confirm',
        background = AppColors.lavender,
        foreground = AppColors.accentDark;

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20)),
      child: Text(
        label.toUpperCase(),
        style: AppTheme.mono.copyWith(fontSize: 8, color: foreground, letterSpacing: 0.6),
      ),
    );
  }
}

/// Uppercase mono "kicker" chip with a leading icon, e.g. the storm chip atop
/// the Readiness checker. Ported from Figma's `.screen-kicker`.
class KickerChip extends StatelessWidget {
  const KickerChip({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.accentDark),
          const SizedBox(width: 6),
          Text(label.toUpperCase(), style: AppTheme.mono.copyWith(fontSize: 9)),
        ],
      ),
    );
  }
}

/// "X of N essentials covered" card with a segmented bar, styled on Figma's
/// lime `.coverage` card.
class CoverageCard extends StatelessWidget {
  const CoverageCard({
    super.key,
    required this.covered,
    required this.total,
    required this.label,
    this.caption,
  });

  final int covered;
  final int total;
  final String label;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lime,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFCFEB83)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '$covered', style: AppTheme.display.copyWith(fontSize: 34, height: 1)),
                    TextSpan(
                      text: ' / $total',
                      style: AppTheme.display.copyWith(fontSize: 20, color: const Color(0xFF4C5A2E)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    label,
                    style: AppTheme.body.copyWith(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.ink),
                  ),
                ),
              ),
            ],
          ),
          if (caption != null) ...[
            const SizedBox(height: 2),
            Text(caption!, style: AppTheme.body.copyWith(fontSize: 11, color: const Color(0xFF4C5A2E))),
          ],
          const SizedBox(height: 10),
          Row(
            children: List.generate(total == 0 ? 1 : total, (i) {
              final filled = total > 0 && i < covered;
              return Expanded(
                child: Container(
                  height: 5,
                  margin: EdgeInsets.only(right: i == total - 1 ? 0 : 3),
                  decoration: BoxDecoration(
                    color: filled ? const Color(0xFF35204B) : const Color(0xFFBDCF7F),
                    borderRadius: BorderRadius.circular(3),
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

/// Illustrated card used in the "What If" grid: a pastel icon badge over a
/// short scenario title.
class ScenarioCard extends StatelessWidget {
  const ScenarioCard({super.key, required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.panel,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(color: AppColors.lavender, shape: BoxShape.circle),
                child: Icon(icon, size: 20, color: AppColors.accentDark),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: AppTheme.body.copyWith(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Flat accent hero card for the "What Now" response plan screen, styled on
/// Figma's `.tour-art`: solid accent panel with a dotted texture and a fan
/// mark, no gradient.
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
        color: AppColors.accent,
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _DotsPainter())),
            Positioned(top: 0, right: 0, child: FanMark(size: 34, color: AppColors.lime)),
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

/// Sparse dot texture used behind [PlanHero] and [TourArt].
class _DotsPainter extends CustomPainter {
  const _DotsPainter({this.color = Colors.white, this.opacity = 0.18});

  final Color color;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: opacity);
    const spacing = 14.0;
    for (double y = 6; y < size.height; y += spacing) {
      for (double x = 6; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 1.2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Illustrative banner for onboarding ("From what if to what now."), styled
/// on Figma's `.tour-art`: flat lavender panel, dotted texture, fan mark.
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
              child: CustomPaint(painter: _DotsPainter(color: AppColors.accent, opacity: 0.16)),
            ),
            const Positioned(top: 0, right: 0, child: FanMark(size: 34, color: AppColors.accent)),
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

/// Alert illustration ported from Figma's incident banner: flat crisis-accent
/// panel with a bell mark, no pulsing circle chrome.
class AlertArt extends StatelessWidget {
  const AlertArt({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: AppColors.crisisLavender,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.crisisLine),
      ),
      alignment: Alignment.center,
      child: Icon(Icons.notifications_active, color: AppColors.crisisAccent, size: 32),
    );
  }
}

/// Label/value rows with a leading icon, e.g. area / time / source on the
/// alert screen (Figma's `.alert-details` grid).
class DetailRows extends StatelessWidget {
  const DetailRows({super.key, required this.rows, this.icons});

  final List<MapEntry<String, String>> rows;
  final List<IconData>? icons;

  static const _defaultIcons = [Icons.place_outlined, Icons.schedule_outlined, Icons.campaign_outlined];

  @override
  Widget build(BuildContext context) {
    final icns = icons ?? _defaultIcons;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: rows
          .asMap()
          .entries
          .map((entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Icon(
                      entry.key < icns.length ? icns[entry.key] : Icons.info_outline,
                      size: 16,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(entry.value.key, style: textTheme.bodyMedium),
                    ),
                    Expanded(
                      child: Text(
                        entry.value.value,
                        textAlign: TextAlign.right,
                        style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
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
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerTheme.color ?? AppColors.line),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(widget.icon, color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.title, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                        Text(widget.detail, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                      ],
                    ),
                  ),
                  if (widget.trailing != null) widget.trailing!,
                  Icon(_expanded ? Icons.expand_less : Icons.expand_more, color: theme.textTheme.bodyMedium?.color),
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
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: theme.dividerTheme.color ?? AppColors.line)),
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
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11),
    );
  }
}
