import 'dart:developer' as developer;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/notifications/notification_service.dart';
import 'core/storage/local_store.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/phone_frame.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStore.init();

  try {
    await Firebase.initializeApp();
  } catch (e) {
    // Firebase config (google-services.json / GoogleService-Info.plist) is
    // added per-deployment via `flutterfire configure`. The app must still
    // run without it so local development and tests aren't blocked.
    developer.log('Firebase not configured: $e', name: 'main');
  }

  await NotificationService.init();
  if (LocalStore.remindersEnabled) {
    await NotificationService.scheduleWeeklyReminder();
  }

  runApp(const ProviderScope(child: EmergencyPrepApp()));
}

class EmergencyPrepApp extends StatelessWidget {
  const EmergencyPrepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReadyTogether',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      builder: (context, child) => PhoneFrame(child: child!),
      initialRoute: '/',
      routes: {
        '/': (context) => const _AppRoot(),
        '/onboarding': (context) => OnboardingScreen(
              onComplete: () => Navigator.of(context).pop(true),
            ),
      },
    );
  }
}

class _AppRoot extends StatelessWidget {
  const _AppRoot();

  @override
  Widget build(BuildContext context) {
    if (!LocalStore.onboardingComplete) {
      return OnboardingScreen(
        onComplete: () {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        },
      );
    }
    return const HomeScreen();
  }
}
