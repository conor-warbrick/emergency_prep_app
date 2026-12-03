import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'app_logo.dart';

const _kPhoneWidth = 390.0;
const _kPhoneHeight = 844.0;
const _kWideBreakpoint = 560.0;
const _kAppUrl = 'https://conor-warbrick.github.io/emergency_prep_app/';

/// On wide (desktop/tablet web) viewports, renders [child] inside a
/// mocked-up phone body on a brand-gradient backdrop. On narrow viewports
/// (real phones) it passes [child] through untouched.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    if (size.width < _kWideBreakpoint) return child;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(decoration: BoxDecoration(gradient: AppColors.brandGradient)),
          Positioned(top: -120, left: -80, child: _glow(AppColors.lime, 320)),
          Positioned(bottom: -140, right: -100, child: _glow(Colors.white, 360)),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _Brand(),
                const SizedBox(width: 56),
                _DeviceBody(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _glow(Color color, double size) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.18)),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppLogo(size: 64, radius: 18),
          const SizedBox(height: 20),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Ready',
                  style: AppTheme.display.copyWith(fontSize: 36, color: Colors.white),
                ),
                TextSpan(
                  text: 'Together',
                  style: AppTheme.display.copyWith(fontSize: 36, color: AppColors.lime),
                ),
                TextSpan(
                  text: '.',
                  style: AppTheme.display.copyWith(fontSize: 36, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'From what if to what now — a calm plan for every household, built in minutes.',
            style: AppTheme.body.copyWith(color: Colors.white70, fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 32),
          const _QrCard(),
        ],
      ),
    );
  }
}

/// Desktop-only prompt to open the app on a phone. Never shown in the
/// narrow-viewport branch of [PhoneFrame], so it doesn't appear on phones.
class _QrCard extends StatelessWidget {
  const _QrCard();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: QrImageView(
            data: _kAppUrl,
            size: 96,
            backgroundColor: Colors.white,
            gapless: false,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            'Scan to open ReadyTogether on your phone.',
            style: AppTheme.body.copyWith(color: Colors.white70, fontSize: 13, height: 1.4),
          ),
        ),
      ],
    );
  }
}

class _DeviceBody extends StatelessWidget {
  const _DeviceBody({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _kPhoneWidth + 18,
      height: _kPhoneHeight + 18,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(52),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 60, offset: const Offset(0, 30)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(44),
        child: Stack(
          children: [
            SizedBox(
              width: _kPhoneWidth,
              height: _kPhoneHeight,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  size: const Size(_kPhoneWidth, _kPhoneHeight),
                  padding: const EdgeInsets.only(top: 40),
                ),
                child: child,
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                margin: const EdgeInsets.only(top: 8),
                width: 120,
                height: 26,
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
