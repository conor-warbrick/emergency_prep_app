import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import 'learn_models.dart';

class LearnDetailScreen extends StatelessWidget {
  const LearnDetailScreen({super.key, required this.article});

  final LearnArticle article;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PhoneHeader(onBack: () => Navigator.of(context).pop(), showHome: true),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const MonoLabel('What If'),
            const SizedBox(height: 4),
            Text(article.title, style: AppTheme.display.copyWith(fontSize: 24)),
            const SizedBox(height: 16),
            for (final point in article.points)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('-  ', style: AppTheme.body.copyWith(fontSize: 15)),
                    Expanded(child: Text(point, style: AppTheme.body.copyWith(fontSize: 15, height: 1.4))),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            const DisclaimerText('Source: gov.uk - Prepare for Emergencies, Ready.gov'),
          ],
        ),
      ),
    );
  }
}
