import 'package:flutter/material.dart';

import '../../core/storage/local_store.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import 'learn_models.dart';

/// Short, gamified multiple-choice drill per hazard. Points, badges and a
/// streak are persisted via [LocalStore].
class ScenarioQuizScreen extends StatefulWidget {
  const ScenarioQuizScreen({super.key, required this.quiz});

  final Quiz quiz;

  @override
  State<ScenarioQuizScreen> createState() => _ScenarioQuizScreenState();
}

class _ScenarioQuizScreenState extends State<ScenarioQuizScreen> {
  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _finished = false;

  QuizQuestion get _question => widget.quiz.questions[_index];

  void _select(int optionIndex) {
    if (_selected != null) return;
    setState(() {
      _selected = optionIndex;
      if (optionIndex == _question.correctIndex) _score++;
    });
  }

  Future<void> _next() async {
    if (_index < widget.quiz.questions.length - 1) {
      setState(() {
        _index++;
        _selected = null;
      });
    } else {
      await LocalStore.addPoints(_score * 10);
      await LocalStore.recordQuizCompletion();
      if (_score == widget.quiz.questions.length) {
        await LocalStore.awardBadge('${widget.quiz.id}_perfect');
      }
      setState(() => _finished = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return Scaffold(
        appBar: PhoneHeader(onBack: () => Navigator.of(context).pop(), showHome: true),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const MonoLabel('Drill complete'),
                const SizedBox(height: 8),
                Text('$_score / ${widget.quiz.questions.length} correct',
                    style: AppTheme.display.copyWith(fontSize: 28)),
                const SizedBox(height: 8),
                Text('+${_score * 10} points · streak ${LocalStore.streak} day(s)',
                    style: AppTheme.body.copyWith(color: AppColors.muted)),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to What If'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: PhoneHeader(onBack: () => Navigator.of(context).pop(), showHome: true),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MonoLabel('${widget.quiz.title} · ${_index + 1}/${widget.quiz.questions.length}'),
              const SizedBox(height: 12),
              Text(_question.prompt, style: AppTheme.display.copyWith(fontSize: 20)),
              const SizedBox(height: 16),
              for (var i = 0; i < _question.options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ChoicePill(
                    label: _question.options[i],
                    selected: _selected == i,
                    onTap: () => _select(i),
                  ),
                ),
              const Spacer(),
              if (_selected != null)
                Text(
                  _selected == _question.correctIndex
                      ? 'Correct!'
                      : 'Not quite - the right answer is "${_question.options[_question.correctIndex]}".',
                  style: AppTheme.body.copyWith(
                    color: _selected == _question.correctIndex ? Colors.green : AppColors.alertInk,
                  ),
                ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _selected == null ? null : _next,
                child: Text(_index == widget.quiz.questions.length - 1 ? 'Finish' : 'Next question'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
