import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'learn_models.dart';

class LearnRepository {
  static Future<List<LearnArticle>> loadArticles() async {
    final raw = await rootBundle.loadString('assets/content/learn.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return (json['articles'] as List)
        .map((e) => LearnArticle.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<List<Quiz>> loadQuizzes() async {
    final raw = await rootBundle.loadString('assets/content/quiz.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return (json['quizzes'] as List).map((e) => Quiz.fromJson(e as Map<String, dynamic>)).toList();
  }
}

final learnArticlesProvider = FutureProvider<List<LearnArticle>>((ref) => LearnRepository.loadArticles());
final quizzesProvider = FutureProvider<List<Quiz>>((ref) => LearnRepository.loadQuizzes());
