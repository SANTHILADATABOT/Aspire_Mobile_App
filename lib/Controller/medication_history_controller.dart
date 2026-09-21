import 'dart:convert';
import 'package:http/http.dart' as http;
import '../root/root.dart';
import '../Model/medication_history_model.dart';

class MedicationHistoryController {

  Future<bool> syncMedicationHistory({
    required String userId,
    required String currentDate,
    required String currentTime,
  }) async {
    final String url = "$root/sync_medication_history";

    print("=================================================");
    print("Sync Medication History API Request Started");
    print("HTTP METHOD : POST");
    print("URL         : $url");
    print("=================================================");

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(url),
      );

      // Form-data fields
      request.fields['user_id'] = userId;
      request.fields['current_date'] = currentDate;
      request.fields['current_time'] = currentTime;

      print("Form Data : ${request.fields}");

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 15),
      );

      final response = await http.Response.fromStream(streamedResponse);

      print("Status Code : ${response.statusCode}");
      print("Response Body : ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.body.isNotEmpty) {
          final Map<String, dynamic> jsonResponse = json.decode(response.body);

          final status = jsonResponse['status'];

          if (status == true ||
              status == "Success" ||
              status == "SUCCESS" ||
              jsonResponse['message'] != null) {
            return true;
          }
        }
      }

      return false;
    } catch (e) {
      print("Sync Medication History Exception: $e");
      return false;
    }
  }
  /// Fetches medication history for the given user.
  /// GET /medication_history?user_id=<user_id>
  Future<List<MedicationHistoryModel>> getMedicationHistory(
      String userId) async {
    final String url = "$root/medication_history?user_id=$userId";

    print("=================================================");
    print("Get Medication History API Request Started");
    print("HTTP METHOD : GET");
    print("URL         : $url");
    print("=================================================");

    try {
      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 15));

      print("Status Code : ${response.statusCode}");
      print("Response Body : ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        final status = jsonResponse['status'];
        if (status == true || status == "Success" || status == "SUCCESS") {
          final List data = jsonResponse['data'] ?? [];
          return data
              .map((item) => MedicationHistoryModel.fromJson(item))
              .toList();
        } else {
          print("Medication History API Error: ${jsonResponse['message']}");
          return [];
        }
      } else {
        print("HTTP Error: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("Get Medication History Exception: $e");
      return [];
    }
  }
  Future<Map<String, dynamic>?> updateMedicationTakenStatus({
    required String historyId,
    required int takenStatus,
  }) async {
    final String url = "$root/update_medication_taken_status";

    print("=================================================");
    print("Update Medication Taken Status API Request Started");
    print("HTTP METHOD : POST");
    print("URL         : $url");
    print("=================================================");

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(url),
      );

      // Form-data fields
      request.fields['history_id'] = historyId;
      request.fields['taken_status'] = takenStatus.toString();

      print("Form Data : ${request.fields}");

      final streamedResponse =
      await request.send().timeout(const Duration(seconds: 15));

      final response = await http.Response.fromStream(streamedResponse);

      print("Status Code : ${response.statusCode}");
      print("Response Body : ${response.body}");

      if (response.body.isNotEmpty) {
        final Map<String, dynamic> jsonResponse =
        json.decode(response.body);

        return jsonResponse;
      }

      return null;
    } catch (e) {
      print("Update Medication Taken Status Exception: $e");
      return null;
    }
  }
}

