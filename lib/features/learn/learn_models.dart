class LearnArticle {
  final String id;
  final String title;
  final String summary;
  final List<String> points;

  const LearnArticle({required this.id, required this.title, required this.summary, required this.points});

  factory LearnArticle.fromJson(Map<String, dynamic> json) => LearnArticle(
        id: json['id'] as String,
        title: json['title'] as String,
        summary: json['summary'] as String,
        points: (json['points'] as List).map((e) => e as String).toList(),
      );
}

class QuizQuestion {
  final String id;
  final String prompt;
  final List<String> options;
  final int correctIndex;

  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
        id: json['id'] as String,
        prompt: json['prompt'] as String,
        options: (json['options'] as List).map((e) => e as String).toList(),
        correctIndex: json['correctIndex'] as int,
      );
}

class Quiz {
  final String id;
  final String title;
  final String scenario;
  final List<QuizQuestion> questions;

  const Quiz({required this.id, required this.title, required this.scenario, required this.questions});

  factory Quiz.fromJson(Map<String, dynamic> json) => Quiz(
        id: json['id'] as String,
        title: json['title'] as String,
        scenario: json['scenario'] as String,
        questions: (json['questions'] as List)
            .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
