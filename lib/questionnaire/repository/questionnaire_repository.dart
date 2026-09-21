import '../api/questionnaire_api_service.dart';
import '../models/questionnaire_master_model.dart';
import '../models/questionnaire_view_model.dart';

class QuestionnaireRepository {
  final QuestionnaireApiService _apiService = QuestionnaireApiService();

  /// Checks if questionnaire list has completed entries for user.
  /// If data array contains elements, it exists. Otherwise, it doesn't.
  Future<bool> checkIfQuestionnaireExists(String userId) async {
    try {
      final jsonResponse = await _apiService.checkQuestionnaireList(userId);
      if (jsonResponse['status'] == 'FAILED' || jsonResponse['success'] == false) {
        if (jsonResponse['message'] != null &&
            jsonResponse['message'].toString().trim().isNotEmpty) {
          throw Exception(jsonResponse['message'].toString().trim());
        }
      }
      final list = jsonResponse['data'] as List?;
      return list != null && list.isNotEmpty;
    } catch (e) {
      print("Repository checking error: $e");
      rethrow;
    }
  }

  /// Get master questions structure.
  Future<QuestionnaireMaster> getMasterQuestions() async {
    try {
      final jsonResponse = await _apiService.fetchMasterQuestions();
      if (jsonResponse['status'] == 'FAILED' || jsonResponse['success'] == false) {
        if (jsonResponse['message'] != null &&
            jsonResponse['message'].toString().trim().isNotEmpty) {
          throw Exception(jsonResponse['message'].toString().trim());
        }
      }
      return QuestionnaireMaster.fromJson(jsonResponse);
    } catch (e) {
      print("Repository master load error: $e");
      rethrow;
    }
  }

  /// Fetch already completed questionnaire response to populate.
  Future<QuestionnaireViewModel?> getUserQuestionnaire(String userId) async {
    try {
      final exists = await checkIfQuestionnaireExists(userId);
      if (!exists) return null;

      final jsonResponse = await _apiService.fetchUserQuestionnaire(userId);
      if (jsonResponse['status'] == 'FAILED' || jsonResponse['success'] == false) {
        if (jsonResponse['message'] != null &&
            jsonResponse['message'].toString().trim().isNotEmpty) {
          throw Exception(jsonResponse['message'].toString().trim());
        }
      }
      return QuestionnaireViewModel.fromJson(jsonResponse);
    } catch (e) {
      print("Repository payload loading error: $e");
      rethrow;
    }
  }

  /// Saves the questionnaire.
  Future<bool> saveResponse(Map<String, dynamic> body) async {
    try {
      final jsonResponse = await _apiService.saveQuestionnaire(body);
      if (jsonResponse['success'] == true ||
          jsonResponse['status'] == "SUCCESS") {
        return true;
      }
      if (jsonResponse['message'] != null &&
          jsonResponse['message'].toString().trim().isNotEmpty) {
        throw Exception(jsonResponse['message'].toString().trim());
      }
      return false;
    } catch (e) {
      print("Repository save error: $e");
      rethrow;
    }
  }

  /// Updates the questionnaire response.
  Future<bool> updateResponse(
      int questionnaireId, Map<String, dynamic> body) async {
    try {
      final jsonResponse =
          await _apiService.updateQuestionnaire(questionnaireId, body);
      if (jsonResponse['success'] == true ||
          jsonResponse['status'] == "SUCCESS") {
        return true;
      }
      if (jsonResponse['message'] != null &&
          jsonResponse['message'].toString().trim().isNotEmpty) {
        throw Exception(jsonResponse['message'].toString().trim());
      }
      return false;
    } catch (e) {
      print("Repository update error: $e");
      rethrow;
    }
  }
}
