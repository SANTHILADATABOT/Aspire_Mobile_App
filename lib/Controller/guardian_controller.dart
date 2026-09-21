import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:azpire_new/Model/meds_models.dart';

import '../root/root.dart';

class GuardianController {



  Future<Map<String, dynamic>?> saveGuardianInfo(
      String userId,
      GuardianModel guardian, {
        String? guardianImage, required bool isUpdate,
      }) async {
    final String url =
        "$root/save_guardian_info";

    final Map<String, dynamic> payload = guardian.toJson(userId,isUpdate: isUpdate);

    print("=================================================");
    print("Guardian API Request Started");
    print("HTTP METHOD : POST");
    print("ACTION      : SAVE Guardian");
    print("URL         : $url");
    print("User ID     : $userId");
    print("Payload     : ${json.encode(payload)}");
    print("=================================================");

    try {
      final request = http.MultipartRequest(
        "POST",
        Uri.parse(url),
      );

      // Add form fields
      payload.forEach((key, value) {
        request.fields[key] = value.toString();
      });

      print("------------ Multipart Fields ------------");
      request.fields.forEach((key, value) {
        print("$key : $value");
      });

      // Add image
      if (guardianImage != null && guardianImage.isNotEmpty) {
        final imageFile = File(guardianImage);

        print("------------ Guardian Image ------------");
        print("Image Path   : ${imageFile.path}");
        print("Image Exists : ${imageFile.existsSync()}");

        if (imageFile.existsSync()) {
          print("Image Size   : ${await imageFile.length()} bytes");

          request.files.add(
            await http.MultipartFile.fromPath(
              "guardian_image",
              imageFile.path,
              filename: imageFile.path.split('/').last,
            ),
          );

          print("guardian_image attached successfully.");
        }
      } else {
        print("No guardian image selected.");
      }

      print("=========================================");
      print("Sending HTTP POST Multipart Request...");
      print("=========================================");

      final streamedResponse = await request.send();

      print("Request completed.");
      print("Actual HTTP Method Used : ${request.method}");

      final response = await http.Response.fromStream(streamedResponse);

      print("Status Code : ${response.statusCode}");
      print("guardian_Response Body : ${response.body}");

      if (response.body.isNotEmpty) {
        final Map<String, dynamic> jsonResponse =
        json.decode(response.body);

        print("------------ API Response ------------");
        print("Status  : ${jsonResponse['status']}");
        print("Message : ${jsonResponse['message']}");
        print("--------------------------------------");

        return jsonResponse;
      }

      return null;
    } catch (e) {
      print("=========================================");
      print("Guardian API Exception");
      print("Method : POST");
      print("Error  : $e");
      print("=========================================");

      return null;
    }
  }


  Future<List<GuardianModel>> getGuardianInfo(String userId) async {
    final String url =
        "$root/get_guardian_info?user_id=$userId";

    print("------ Guardian GET Request ------");
    print("URL: $url");

    try {
      final response = await http.get(Uri.parse(url));

      print("Status Code: ${response.statusCode}");
      print("get_guardian Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

        print("guardianAPI Status: ${jsonResponse['status']}");
        print("guardianAPI Message: ${jsonResponse['message']}");

        if (jsonResponse['status'] == "Success") {
          final List data = jsonResponse['guardian_information'];

          return data
              .map((e) => GuardianModel.fromJson(e))
              .toList();
        } else {
          print("guardian_get_API_Error: ${jsonResponse['message']}");
          return [];
        }
      } else {
        print("guardian_HTTP Error: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("guardian_get_Exception: $e");
      return [];
    }
  }
  Future<Map<String, dynamic>?> deleteGuardian(int guardianId) async {
     String url =
        "$root/delete_guardian_info";

    print("=========================================");
    print("Guardian DELETE API Request Started");
    print("HTTP METHOD : POST");
    print("URL         : $url");
    print("Guardian ID : $guardianId");
    print("=========================================");

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "guardian_id": guardianId,
        }),
      );

      print("Status Code : ${response.statusCode}");
      print("Response Body : ${response.body}");

      if (response.body.isNotEmpty) {
        final Map<String, dynamic> jsonResponse =
        jsonDecode(response.body);

        print("------------ API Response ------------");
        print("Status  : ${jsonResponse['status']}");
        print("Message : ${jsonResponse['message']}");
        print("--------------------------------------");

        return jsonResponse;
      }

      return null;
    } catch (e) {
      print("=========================================");
      print("Guardian DELETE API Exception");
      print("Method : POST");
      print("Error  : $e");
      print("=========================================");

      return null;
    }
  }
}
