import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class LearningService {
  static const String baseUrl = 'https://delia-widowly-architecturally.ngrok-free.dev/api/v1/learning';

  static Future<List<dynamic>> getSections() async {
    final response = await http.get(
      Uri.parse('$baseUrl/sections'),
      headers: {
        'Authorization': 'Bearer ${AuthService.token}',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Erreur lors de la récupération des sections');
    }
  }

  static Future<List<dynamic>> getLessonsWithProgress(int sectionId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/sections/$sectionId/lessons'),
      headers: {
        'Authorization': 'Bearer ${AuthService.token}',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Erreur lors de la récupération des leçons');
    }
  }

  static Future<List<dynamic>> getExercises(int lessonId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/lessons/$lessonId/exercises'),
      headers: {
        'Authorization': 'Bearer ${AuthService.token}',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Erreur lors de la récupération des exercices');
    }
  }

  static Future<Map<String, dynamic>> completeLesson(int lessonId, double score) async {
    final response = await http.post(
      Uri.parse('$baseUrl/lessons/$lessonId/complete?score=$score'),
      headers: {
        'Authorization': 'Bearer ${AuthService.token}',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Erreur lors de la validation de la leçon');
    }
  }

  static Future<List<dynamic>> getLanguages() async {
    final response = await http.get(
      Uri.parse('$baseUrl/languages'),
      headers: {
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Erreur lors de la récupération des langues');
    }
  }

  static Future<List<dynamic>> getLevels() async {
    final response = await http.get(
      Uri.parse('$baseUrl/levels'),
      headers: {
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Erreur lors de la récupération des niveaux');
    }
  }

  static Future<Map<String, dynamic>> updateStats({int heartsDelta = 0, int gemsDelta = 0, int xpDelta = 0}) async {
    final response = await http.post(
      Uri.parse('https://delia-widowly-architecturally.ngrok-free.dev/api/v1/users/me/update-stats'),
      headers: {
        'Authorization': 'Bearer ${AuthService.token}',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'hearts_delta': heartsDelta,
        'gems_delta': gemsDelta,
        'xp_delta': xpDelta,
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Erreur lors de la mise à jour des statistiques');
    }
  }

  static Future<Map<String, dynamic>> checkStreak() async {
    final response = await http.post(
      Uri.parse('https://delia-widowly-architecturally.ngrok-free.dev/api/v1/users/me/check-streak'),
      headers: {
        'Authorization': 'Bearer ${AuthService.token}',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Erreur lors de la vérification de la série');
    }
  }

  static Future<List<dynamic>> getFlashcards() async {
    final response = await http.get(
      Uri.parse('$baseUrl/practice/flashcards'),
      headers: {
        'Authorization': 'Bearer ${AuthService.token}',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Erreur lors de la récupération des flashcards');
    }
  }

  static Future<List<dynamic>> getListeningExercises({String? difficulty}) async {
    String url = '$baseUrl/practice/listening';
    if (difficulty != null) url += '?difficulty=$difficulty';
    
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer ${AuthService.token}',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Erreur lors de la récupération des exercices d\'écoute');
    }
  }

  static Future<List<dynamic>> getSpeakingExercises({String? difficulty}) async {
    String url = '$baseUrl/practice/speaking';
    if (difficulty != null) url += '?difficulty=$difficulty';

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer ${AuthService.token}',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Erreur lors de la récupération des exercices d\'expression');
    }
  }

  static Future<Map<String, dynamic>> getPlacementTest(int languageId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/placement-tests/$languageId'),
      headers: {
        'Authorization': 'Bearer ${AuthService.token}',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Aucun test de placement disponible pour cette langue');
    }
  }

  static Future<Map<String, dynamic>> submitPlacementTest(int testId, double scorePercent) async {
    final response = await http.post(
      Uri.parse('$baseUrl/placement-tests/$testId/submit?score_percent=$scorePercent'),
      headers: {
        'Authorization': 'Bearer ${AuthService.token}',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Erreur lors de la soumission du test');
    }
  }

  static Future<Map<String, dynamic>> verifySpeakingPractice(int exerciseId, String filePath) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/practice/speaking/$exerciseId/verify'),
    );
    request.headers['Authorization'] = 'Bearer ${AuthService.token}';
    request.files.add(await http.MultipartFile.fromPath('file', filePath));

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Erreur lors de la vérification de la prononciation');
    }
  }

  static Future<Map<String, dynamic>> verifySpeakingLesson(int exerciseId, String filePath) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/exercises/$exerciseId/verify-speaking'),
    );
    request.headers['Authorization'] = 'Bearer ${AuthService.token}';
    request.files.add(await http.MultipartFile.fromPath('file', filePath));

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Erreur lors de la vérification de la prononciation de leçon');
    }
  }
}
