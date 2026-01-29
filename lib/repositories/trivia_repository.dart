import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/question.dart';

class TriviaRepository {
  static const String baseUrl = 'https://opentdb.com/api.php';

  Future<List<Question>> fetchQuestions({
    int amount = 10,
    int? category,
    String? difficulty,
    String type = 'multiple',
  }) async {
    final queryParameters = {
      'amount': amount.toString(),
      'type': type,
      if (category != null) 'category': category.toString(),
      if (difficulty != null) 'difficulty': difficulty,
    };

    final uri = Uri.parse(baseUrl).replace(queryParameters: queryParameters);
    
    try {
      print('Fetching questions: $uri');
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      print('Response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Response body: ${response.body}');
        
        if (data['response_code'] == 0) {
          final List results = data['results'];
          return results.map((q) => Question.fromOTDB(q)).toList();
        } else if (data['response_code'] == 5) {
          throw Exception('Open Trivia DB: Rate limited. Please wait a few seconds.');
        } else if (data['response_code'] == 1) {
          throw Exception('Open Trivia DB: No results for this category/difficulty.');
        } else {
          throw Exception('Open Trivia DB error code: ${data['response_code']}');
        }
      } else {
        throw Exception('Failed to load questions: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in fetchQuestions: $e');
      rethrow;
    }
  }
}
