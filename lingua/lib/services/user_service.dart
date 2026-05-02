import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class UserService {
  static const String baseUrl = 'https://delia-widowly-architecturally.ngrok-free.dev/api/v1';

  static Future<Map<String, dynamic>> getCloudinarySignature(String token) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/profile-image-signature'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {'success': false, 'message': data['detail'] ?? 'Erreur signature'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur réseau : $e'};
    }
  }

  static Future<Map<String, dynamic>> uploadToCloudinary({
    required File imageFile,
    required String signature,
    required int timestamp,
    required String apiKey,
    required String cloudName,
    required String publicId,
  }) async {
    try {
      final uri = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
      
      var request = http.MultipartRequest('POST', uri);
      
      request.fields['api_key'] = apiKey;
      request.fields['timestamp'] = timestamp.toString();
      request.fields['signature'] = signature;
      request.fields['folder'] = 'lingua/profiles';
      request.fields['public_id'] = publicId;
      
      // Note: On peut aussi passer le public_id si on l'a reçu du backend
      
      var multipartFile = await http.MultipartFile.fromPath(
        'file',
        imageFile.path,
        contentType: MediaType('image', 'jpeg'),
      );
      
      request.files.add(multipartFile);
      
      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var data = json.decode(responseData);
      
      if (response.statusCode == 200) {
        return {'success': true, 'url': data['secure_url']};
      } else {
        return {'success': false, 'message': data['error']?['message'] ?? 'Erreur upload'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur réseau Cloudinary : $e'};
    }
  }

  static Future<Map<String, dynamic>> updateProfileImage(String token, String imageUrl) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/users/me/profile-image'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({'image_url': imageUrl}),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        return {'success': false, 'message': 'Erreur lors de la mise à jour'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur réseau : $e'};
    }
  }

  static Future<Map<String, dynamic>> getCurrentUser(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users/me'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else if (response.statusCode == 401) {
        return {'success': false, 'message': 'Session expirée'};
      } else {
        return {'success': false, 'message': 'Erreur serveur'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur réseau : $e'};
    }
  }

  static Future<Map<String, dynamic>> updateMe(String token, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/users/me'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(data),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        return {'success': false, 'message': 'Erreur lors de la mise à jour du profil'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur réseau : $e'};
    }
  }
}
