// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:quizz/models/answer_submission.dart';
import 'package:quizz/models/phase.dart';
import 'package:quizz/models/phase_points.dart';
import 'package:quizz/models/question.dart';
import 'package:quizz/models/theme.dart';
import 'package:quizz/models/user.dart';


class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api'; // Pour émulateur Android
  // static const String baseUrl = 'http://127.0.0.1:8000/api'; // Pour iOS ou web
  
  // Headers par défaut
  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Authentication
  Future<Map<String, dynamic>> login(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: headers,
        body: jsonEncode({'email': email}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'exists': data['exists'],
          'user': data['exists'] ? User.fromJson(data['user']) : null,
          'phase_points': data['exists'] 
              ? (data['phase_points'] as List)
                  .map((pp) => PhasePoints.fromJson(pp))
                  .toList()
              : <PhasePoints>[],
        };
      } else {
        return {'success': false, 'error': 'Erreur de connexion'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Erreur réseau: $e'};
    }
  }

  Future<Map<String, dynamic>> register(String email, String name) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: headers,
        body: jsonEncode({'email': email, 'name': name}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'user': User.fromJson(data['user']),
          'phase_points': <PhasePoints>[],
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {'success': false, 'error': errorData['errors']};
      }
    } catch (e) {
      return {'success': false, 'error': 'Erreur réseau: $e'};
    }
  }

  Future<Map<String, dynamic>> updateProfile(int userId, String email, String name) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/auth/profile/$userId'),
        headers: headers,
        body: jsonEncode({'email': email, 'name': name}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'user': User.fromJson(data['user']),
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {'success': false, 'error': errorData['errors']};
      }
    } catch (e) {
      return {'success': false, 'error': 'Erreur réseau: $e'};
    }
  }

  // Phases
  Future<List<Phase>> getPhases() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/phases'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (data['phases'] as List)
            .map((phase) => Phase.fromJson(phase))
            .toList();
      } else {
        throw Exception('Erreur lors du chargement des phases');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  Future<Map<String, dynamic>> createPhase(Map<String, dynamic> phaseData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/phases'),
        headers: headers,
        body: jsonEncode(phaseData),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'phase': Phase.fromJson(data['phase']),
        };
      } else {
        return {'success': false, 'error': 'Erreur lors de la création'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Erreur réseau: $e'};
    }
  }

  Future<bool> deletePhase(int phaseId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/phases/$phaseId'),
        headers: headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Themes
  Future<List<THeme>> getThemesByPhase(int phaseId, {int? userId}) async {
    try {
      String url = '$baseUrl/themes/phase/$phaseId';
      if (userId != null) {
        url += '?user_id=$userId';
      }
      
      final response = await http.get(Uri.parse(url), headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (data['themes'] as List)
            .map((theme) => THeme.fromJson(theme))
            .toList();
      } else {
        throw Exception('Erreur lors du chargement des thèmes');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  Future<Map<String, dynamic>> createTheme(Map<String, dynamic> themeData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/themes'),
        headers: headers,
        body: jsonEncode(themeData),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'theme': THeme.fromJson(data['theme']),
        };
      } else {
        return {'success': false, 'error': 'Erreur lors de la création'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Erreur réseau: $e'};
    }
  }

  Future<bool> deleteTheme(int themeId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/themes/$themeId'),
        headers: headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Questions
  Future<List<Question>> getQuestionsByTheme(int themeId, {int? userId}) async {
    try {
      String url = '$baseUrl/questions/theme/$themeId';
      if (userId != null) {
        url += '?user_id=$userId';
      }
      
      final response = await http.get(Uri.parse(url), headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (data['questions'] as List)
            .map((question) => Question.fromJson(question))
            .toList();
      } else {
        throw Exception('Erreur lors du chargement des questions');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  Future<Map<String, dynamic>> createQuestion(Map<String, dynamic> questionData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/questions'),
        headers: headers,
        body: jsonEncode(questionData),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'question': Question.fromJson(data['question']),
        };
      } else {
        return {'success': false, 'error': 'Erreur lors de la création'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Erreur réseau: $e'};
    }
  }

  Future<bool> deleteQuestion(int questionId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/questions/$questionId'),
        headers: headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Answers
  Future<Map<String, dynamic>> submitAnswers(int userId, List<AnswerSubmission> answers) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/answers/submit'),
        headers: headers,
        body: jsonEncode({
          'user_id': userId,
          'answers': answers.map((a) => a.toJson()).toList(),
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'points_earned': data['points_earned'],
          'total_points': data['total_points'],
          'phase_points': (data['phase_points'] as List)
              .map((pp) => PhasePoints.fromJson(pp))
              .toList(),
          'message': data['message'],
        };
      } else {
        return {'success': false, 'error': 'Erreur lors de la soumission'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Erreur réseau: $e'};
    }
  }

  Future<Map<String, dynamic>> getUserStats(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/answers/stats/$userId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'user': User.fromJson(data['user']),
          'phase_points': (data['phase_points'] as List)
              .map((pp) => PhasePoints.fromJson(pp))
              .toList(),
        };
      } else {
        return {'success': false, 'error': 'Erreur lors du chargement des stats'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Erreur réseau: $e'};
    }
  }

  Future<bool> resetUserProgress(int userId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/answers/reset'),
        headers: headers,
        body: jsonEncode({'user_id': userId}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}