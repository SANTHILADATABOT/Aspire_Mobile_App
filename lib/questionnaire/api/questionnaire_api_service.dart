import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../root/root.dart';

class QuestionnaireApiService {
  String _extractErrorMessage(String responseBody, int statusCode) {
    try {
      if (responseBody.isNotEmpty) {
        final decoded = json.decode(responseBody);
        if (decoded is Map<String, dynamic>) {
          if (decoded['message'] != null &&
              decoded['message'].toString().trim().isNotEmpty) {
            return decoded['message'].toString().trim();
          }
          if (decoded['error'] != null &&
              decoded['error'].toString().trim().isNotEmpty) {
            return decoded['error'].toString().trim();
          }
          if (decoded['detail'] != null &&
              decoded['detail'].toString().trim().isNotEmpty) {
            return decoded['detail'].toString().trim();
          }
        }
      }
    } catch (_) {}
    return "Server returns status code: $statusCode";
  }

  /// GET questionnaire/list/{user_id}
  Future<Map<String, dynamic>> checkQuestionnaireList(String userId) async {
    final String url = "$root/questionnaire/list/$userId";
    print("GET Questionnaire List: $url");
    try {
      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(_extractErrorMessage(response.body, response.statusCode));
      }
    } on SocketException {
      throw Exception("No internet connection. Please check your network.");
    } on TimeoutException {
      throw Exception("Connection timed out. Please try again.");
    } catch (e) {
      print("Error fetching Questionnaire List: $e");
      rethrow;
    }
  }

  /// GET questionnaire/master
  Future<Map<String, dynamic>> fetchMasterQuestions() async {
    final String url = "$root/questionnaire/master";
    print("GET Questionnaire Master: $url");
    try {
      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(_extractErrorMessage(response.body, response.statusCode));
      }
    } on SocketException {
      throw Exception("No internet connection. Please check your network.");
    } on TimeoutException {
      throw Exception("Connection timed out. Please try again.");
    } catch (e) {
      print("Error fetching Questionnaire Master: $e");
      rethrow;
    }
  }

  /// GET questionnaire/{user_id}
  Future<Map<String, dynamic>> fetchUserQuestionnaire(String userId) async {
    final String url = "$root/questionnaire/$userId";
    print("GET User Questionnaire data: $url");
    try {
      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(_extractErrorMessage(response.body, response.statusCode));
      }
    } on SocketException {
      throw Exception("No internet connection. Please check your network.");
    } on TimeoutException {
      throw Exception("Connection timed out. Please try again.");
    } catch (e) {
      print("Error fetching User Questionnaire: $e");
      rethrow;
    }
  }

  /// POST questionnaire/save
  Future<Map<String, dynamic>> saveQuestionnaire(
      Map<String, dynamic> body) async {
    final String url = "$root/questionnaire/save";
    print("POST Save Questionnaire: $url");
    print("Payload: ${json.encode(body)}");
    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: {"Content-Type": "application/json"},
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception(_extractErrorMessage(response.body, response.statusCode));
      }
    } on SocketException {
      throw Exception("No internet connection. Please check your network.");
    } on TimeoutException {
      throw Exception("Connection timed out. Please try again.");
    } catch (e) {
      print("Error saving Questionnaire: $e");
      rethrow;
    }
  }

  /// PUT questionnaire/update/{questionnaire_id}
  Future<Map<String, dynamic>> updateQuestionnaire(
      int questionnaireId, Map<String, dynamic> body) async {
    final String url = "$root/questionnaire/update/$questionnaireId";
    print("PUT Update Questionnaire: $url");
    print("Payload: ${json.encode(body)}");
    try {
      final response = await http
          .put(
            Uri.parse(url),
            headers: {"Content-Type": "application/json"},
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception(_extractErrorMessage(response.body, response.statusCode));
      }
    } on SocketException {
      throw Exception("No internet connection. Please check your network.");
    } on TimeoutException {
      throw Exception("Connection timed out. Please try again.");
    } catch (e) {
      print("Error updating Questionnaire: $e");
      rethrow;
    }
  }
}
