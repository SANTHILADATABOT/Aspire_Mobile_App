
import 'dart:convert';
import 'dart:io';

import 'package:azpire_new/Model/meds_models.dart';
import 'package:http/http.dart' as http;

import '../root/root.dart';

class DoctorController {


  Future<Map<String, dynamic>?> saveDoctorInfo(
      String userId,
      DoctorModel doctor, {

        String? doctorImage,required bool isUpdate,
      }) async {
    final String url =
        "$root/save_doctor";

    final Map<String, dynamic> payload = doctor.toJson(userId,isUpdate: isUpdate);
print("doctor in api");
print(isUpdate);
    print("=================================================");
    print("Doctor API Request Started");
    print("HTTP METHOD : POST");
    print("ACTION      : SAVE Doctor");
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

      // Add doctor image
      if (doctorImage != null && doctorImage.isNotEmpty) {
        final imageFile = File(doctorImage);

        print("------------ Doctor Image ------------");
        print("Image Path   : ${imageFile.path}");
        print("Image Exists : ${imageFile.existsSync()}");

        if (imageFile.existsSync()) {
          print("Image Size   : ${await imageFile.length()} bytes");

          request.files.add(
            await http.MultipartFile.fromPath(
              "doctor_image", // Change this if your API expects another field name
              imageFile.path,
              filename: imageFile.path.split('/').last,
            ),
          );

          print("doctor_image attached successfully.");
        }
      } else {
        print("No doctor image selected.");
      }

      print("=========================================");
      print("Sending HTTP POST Multipart Request...");
      print("=========================================");

      final streamedResponse = await request.send();

      print("Request completed.");
      print("Actual HTTP Method Used : ${request.method}");

      final response = await http.Response.fromStream(streamedResponse);

      print("Status Code : ${response.statusCode}");
      print("Doctor Response Body : ${response.body}");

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
      print("Doctor API Exception");
      print("Method : POST");
      print("Error  : $e");
      print("=========================================");

      return null;
    }
  }

Future<List<DoctorModel>> getDoctorInfo(String userId) async {
  final String url =
      "$root/get_doctor?user_id=$userId";

  print("------ Doctor GET Request ------");
  print("URL: $url");

  try {
    final response = await http.get(Uri.parse(url));

    print("Status Code: ${response.statusCode}");
    print("get_doctor Response Body: ${response.body}");

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      print("doctorAPI Status: ${jsonResponse['status']}");
      print("doctorAPI Message: ${jsonResponse['message']}");

      if (jsonResponse['status'] == "Success") {
        final List data = jsonResponse['data'];

        return data
            .map((e) => DoctorModel.fromJson(e))
            .toList();
      } else {
        print("doctor_get_API_Error: ${jsonResponse['message']}");
        return [];
      }
    } else {
      print("doctor_HTTP Error: ${response.statusCode}");
      return [];
    }
  } catch (e) {
    print("doctor_get_Exception: $e");
    return [];
  }
}
  Future<Map<String, dynamic>?> deleteDoctor(int doctorId) async {
    final String url =
        "$root/delete_doctor?doctor_id=$doctorId";

    print("=========================================");
    print("Doctor DELETE API Request Started");
    print("HTTP METHOD : DELETE");
    print("URL         : $url");
    print("Doctor ID   : $doctorId");
    print("=========================================");

    try {
      final response = await http.delete(Uri.parse(url));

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
      print("Doctor DELETE API Exception");
      print("Method : DELETE");
      print("Error  : $e");
      print("=========================================");

      return null;
    }
  }

}