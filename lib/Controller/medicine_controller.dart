import 'dart:convert';
import 'dart:io';
import 'package:azpire_new/Model/medicine_model.dart';
import 'package:http/http.dart' as http;

import '../root/root.dart';




class MedicineController {

  Future<Map<String, dynamic>?> createMedicine(
      MedicineModel medicine, {
        String? medicineImage,
        String? existingurl,
      }) async {
     String url =
        "$root/create_medicine";

    final Map<String, dynamic> payload = medicine.toJson();

    print("=================================================");
    print("Medicine API Request Started");
    print("HTTP METHOD : POST");
    print("ACTION      : CREATE MEDICINE");
    print("URL         : $url");
    print("Payload     : ${jsonEncode(payload)}");
    print("=================================================");
print("exi url:$existingurl");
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

      // Add Medicine Image
      if (medicineImage != null && medicineImage.isNotEmpty) {
        final imageFile = File(medicineImage);

        print("------------ Medicine Image ------------");
        print("Image Path   : ${imageFile.path}");
        print("Image Exists : ${imageFile.existsSync()}");

        if (imageFile.existsSync()) {
          print("Image Size   : ${await imageFile.length()} bytes");

          request.files.add(
            await http.MultipartFile.fromPath(
              "medicine_image", // Change if your API expects another field name
              imageFile.path,
              filename: imageFile.path.split('/').last,
            ),
          );

          print("medicine_image attached successfully.");
        }
      }
      else if (existingurl != null && existingurl.isNotEmpty) {
        request.fields["medicine_image_url"] = existingurl;
      }
      else {
        print("No medicine image selected.");
      }

      print("=========================================");
      print("Sending HTTP POST Multipart Request...");
      print("=========================================");

      final streamedResponse = await request.send();

      print("Request completed.");
      print("Actual HTTP Method Used : ${request.method}");

      final response = await http.Response.fromStream(streamedResponse);

      print("Status Code : ${response.statusCode}");
      print("Medicine Response Body : ${response.body}");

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
      print("Medicine API Exception");
      print("Method : POST");
      print("Error  : $e");
      print("=========================================");

      return null;
    }
  }
  Future<Map<String, dynamic>?> updateMedicine(
      MedicineModel medicine, {
        String? medicineImage,
      }) async {
     String url =
        "$root/update_medicine";

    final Map<String, dynamic> payload = medicine.toJson();

    print("=================================================");
    print("Medicine API Request Started");
    print("HTTP METHOD : POST");
    print("ACTION      : UPDATE MEDICINE");
    print("URL         : $url");
    print("Payload     : ${jsonEncode(payload)}");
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

      // Add Medicine Image
      if (medicineImage != null && medicineImage.isNotEmpty) {
        final imageFile = File(medicineImage);

        print("------------ Medicine Image ------------");
        print("Image Path   : ${imageFile.path}");
        print("Image Exists : ${imageFile.existsSync()}");

        if (imageFile.existsSync()) {
          print("Image Size   : ${await imageFile.length()} bytes");

          request.files.add(
            await http.MultipartFile.fromPath(
              "medicine_image",
              imageFile.path,
              filename: imageFile.path.split('/').last,
            ),
          );

          print("medicine_image attached successfully.");
        }
      } else {
        print("No medicine image selected.");
      }

      print("=========================================");
      print("Sending HTTP POST Multipart Request...");
      print("=========================================");

      final streamedResponse = await request.send();

      print("Request completed.");
      print("Actual HTTP Method Used : ${request.method}");

      final response = await http.Response.fromStream(streamedResponse);

      print("Status Code : ${response.statusCode}");
      print("Medicine Response Body : ${response.body}");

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
      print("Medicine API Exception");
      print("Method : POST");
      print("Error  : $e");
      print("=========================================");

      return null;
    }
  }
  Future<List<MedicinelistModel>> getAllMedicines(String userId) async {
    final String url =
        "$root/get_all_medicines?user_id=$userId";

    print("------ Medicine GET Request ------");
    print("URL: $url");

    try {
      final response = await http.get(Uri.parse(url));

      print("Status Code: ${response.statusCode}");
      print("Medicine Response: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse =
        jsonDecode(response.body);

        print("Medicine API Status: ${jsonResponse['status']}");

        if (jsonResponse['status'] == true) {
          final List data = jsonResponse['data'];

          return data
              .map((e) => MedicinelistModel.fromJson(e))
              .toList();
        } else {
          print("Medicine API Error");
          return [];
        }
      } else {
        print("HTTP Error: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("Medicine Exception: $e");
      return [];
    }
  }
  Future<MedicineModel?> getMedicine(int id) async {
    final url = "$root/get_medicine";

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "id": id,
        }),
      );

      print(response.body);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        if (json["status"] == true) {
          return MedicineModel.fromJson(json["data"]);
        }
      }
    } catch (e) {
      print(e);
    }

    return null;
  }
  Future<Map<String, dynamic>?> deleteMedicine(int medicineId) async {
    final String url = "$root/delete_medicine";

    print("=========================================");
    print("Medicine DELETE API Request Started");
    print("HTTP METHOD : POST");
    print("URL         : $url");
    print("Medicine ID : $medicineId");
    print("=========================================");

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "id": medicineId,
        }),
      );

      print("Status Code   : ${response.statusCode}");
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
      print("Medicine DELETE API Exception");
      print("Method : POST");
      print("Error  : $e");
      print("=========================================");

      return null;
    }
  }
}