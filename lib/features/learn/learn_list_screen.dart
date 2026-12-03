import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import 'learn_detail_screen.dart';
import 'learn_repository.dart';
import 'scenario_quiz_screen.dart';

class LearnListScreen extends ConsumerWidget {
  const LearnListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articlesAsync = ref.watch(learnArticlesProvider);
    final quizzesAsync = ref.watch(quizzesProvider);

    return Scaffold(
      appBar: PhoneHeader(onBack: () => Navigator.of(context).pop(), showHome: true),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const MonoLabel('Learn'),
            const SizedBox(height: 4),
            Text('What is...', style: AppTheme.display.copyWith(fontSize: 24)),
            const SizedBox(height: 16),
            articlesAsync.when(
              loading: () => const CircularProgressIndicator(),
              error: (e, st) => Text('Could not load content: $e'),
              data: (articles) => Column(
                children: articles
                    .map((a) => Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text(a.summary, style: TextStyle(color: AppColors.muted)),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => LearnDetailScreen(article: a)),
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 24),
            const MonoLabel('Scenario drills'),
            const SizedBox(height: 10),
            quizzesAsync.when(
              loading: () => const CircularProgressIndicator(),
              error: (e, st) => Text('Could not load quizzes: $e'),
              data: (quizzes) => Column(
                children: quizzes
                    .map((q) => Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: const Icon(Icons.quiz_outlined, color: AppColors.accent),
                            title: Text(q.title),
                            subtitle: Text('${q.questions.length} questions'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => ScenarioQuizScreen(quiz: q)),
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
