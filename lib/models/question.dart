import 'dart:convert';
import 'package:html_character_entities/html_character_entities.dart';

class Question {
  final String category;
  final String type;
  final String difficulty;
  final String question;
  final String correctAnswer;
  final List<String> allAnswers;

  Question({
    required this.category,
    required this.type,
    required this.difficulty,
    required this.question,
    required this.correctAnswer,
    required this.allAnswers,
  });

  factory Question.fromOTDB(Map<String, dynamic> json) {
    final String questionText = HtmlCharacterEntities.decode(json['question']);
    final String correctAns = HtmlCharacterEntities.decode(json['correct_answer']);
    final List<String> incorrectAns = (json['incorrect_answers'] as List)
        .map((e) => HtmlCharacterEntities.decode(e.toString()))
        .toList();

    final List<String> all = [...incorrectAns, correctAns]..shuffle();

    return Question(
      category: json['category'],
      type: json['type'],
      difficulty: json['difficulty'],
      question: questionText,
      correctAnswer: correctAns,
      allAnswers: all,
    );
  }
}
