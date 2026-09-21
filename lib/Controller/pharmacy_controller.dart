import 'dart:convert';

import 'package:azpire_new/Model/meds_models.dart';
import 'package:http/http.dart' as http;

import '../root/root.dart';

class PharmacyController {
  Future<Map<String, dynamic>?> savePharmacyInfo(
    String userId,
    PharmacyModel pharmacy, {
    String? imagePath,
    List<PharmacistModel>? pharmacistList,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse("$root/save_pharmacy"),
      );
      print("$root/save_pharmacy");
      if (pharmacy.pharmacy_id.isNotEmpty) {
        request.fields['pharmacy_id'] = pharmacy.pharmacy_id;
      }
      // request.fields['pharmacy_id'] = ''; // Empty for Create
      request.fields['user_id'] = userId;
      request.fields['pharmacy_name'] = pharmacy.pharmacyName;
      request.fields['phone_number'] = pharmacy.phone;
      request.fields['fax'] = pharmacy.fax ?? '';
      request.fields['medication_refill_alert'] =
          pharmacy.refillAlert ? "1" : "0";
      request.fields['alert_email'] = pharmacy.alertEmail ?? '';
      request.fields['medication_noncompliance_alert'] =
          pharmacy.noncomplianceAlert ? "1" : "0";
      request.fields['email'] = pharmacy.email;
      request.fields['country'] = pharmacy.country;
      request.fields['state'] = pharmacy.state;
      request.fields['city'] = pharmacy.city;
      request.fields['address'] = pharmacy.address;
      request.fields['postcode'] = pharmacy.postcode;

      if (pharmacistList != null && pharmacistList.isNotEmpty) {
        final listJson = pharmacistList
            .map((p) => {
                  "pharmacist_name": p.pharmacistName,
                  "pharmacist_id_no": p.pharmacistIdNo,
                })
            .toList();
        request.fields['pharmacist_list'] = jsonEncode(listJson);
      }

      if (imagePath != null && imagePath.isNotEmpty) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'pharmacy_image',
            imagePath,
          ),
        );
      }

      final response = await request.send();
      final body = await response.stream.bytesToString();
      print(response);
      return jsonDecode(body);
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<bool> deletePharmacy(String pharmacyId) async {
    try {
      final response = await http.delete(
        Uri.parse(
          "$root/delete_pharmacy?pharmacy_id=$pharmacyId",
        ),
      );
      print("deletePharmacy $root/delete_pharmacy?pharmacy_id=$pharmacyId");
      print(response);
      if (response.statusCode == 200) {
        return true;
      }

      return false;
    } catch (e) {
      print(e);
      return false;
    }
  }
  // Future<Map<String, dynamic>?> savePharmacyInfo(String userId, PharmacyModel pharmacy) async {
  //   final String url = "http://192.168.1.21:8000/aspire_api/save_pharmacy";
  //
  //   final Map<String, dynamic> payload = pharmacy.toJson(userId);
  //
  //   print('------ Pharmacy Save POST Request ------');
  //   print('Pharmacy_URL: $url');
  //   print('Payload: ${json.encode(payload)}');
  //
  //   try {
  //     final response = await http.post(
  //       Uri.parse(url),
  //       headers: {
  //         "Content-Type": "application/json",
  //       },
  //       body: json.encode(payload),
  //     );
  //
  //     print('Pharmacy Response Status Code: ${response.statusCode}');
  //     print('Pharmacy Response Body: ${response.body}');
  //
  //     if (response.statusCode == 200) {
  //       final Map<String, dynamic> jsonResponse = json.decode(response.body);
  //
  //       // Print status checking as requested
  //       // "if it is alert -> status -1
  //       // if it is not alert -> status -0
  //       // from API"
  //       final status = jsonResponse['status'];
  //       print('Pharmacy API Response status field value: $status');
  //
  //       return jsonResponse;
  //     }
  //     else {
  //       print('Pharmacy Failed to save Pharmacy info. Status code: ${response.statusCode}');
  //
  //       final Map<String, dynamic> jsonResponse = json.decode(response.body);
  //
  //       print('Pharmacy API Response status field value: ${jsonResponse['status']}');
  //       print('Pharmacy API Response message: ${jsonResponse['message']}');
  //
  //       return jsonResponse;
  //     }
  //     // else {
  //     //   print('Pharmacy Failed to save Pharmacy info. Status code: ${response.statusCode}');
  //     //   return null;
  //     // }
  //   } catch (e) {
  //     print('Pharmacy Error saving Pharmacy info: $e');
  //     return null;
  //   }
  // }

  Future<List<PharmacyModel>> getPharmacy(String userId) async {
    final String url = "$root/get_pharmacy?user_id=$userId";

    print("------ Pharmacy GET Request ------");
    print("URL: $url");

    try {
      final response = await http.get(Uri.parse(url));

      print("Status Code: ${response.statusCode}");
      print("get_Pharmacy Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

        print("PharmacyAPI Status: ${jsonResponse['status']}");
        print("PharmacyAPI Message: ${jsonResponse['message']}");

        if (jsonResponse['status'] == "Success") {
          final List data = jsonResponse['pharmacy_information'];

          return data.map((e) => PharmacyModel.fromJson(e)).toList();
        } else {
          print("Pharmacy_get_API_Error: ${jsonResponse['message']}");
          return [];
        }
      } else {
        print("Pharmacy_HTTP Error: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("Pharmacy_get_Exception: $e");
      return [];
    }
  }

  Future<Map<String, dynamic>?> savePharmacist(
      PharmacistModel pharmacist) async {
    try {
      final response = await http.post(
        Uri.parse("$root/save_pharmacist"),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode(pharmacist.toJson()),
      );
      print("$root/save_pharmacist");

      return jsonDecode(response.body);
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<List<PharmacistModel>> getPharmacists(String pharmacyId) async {
    try {
      final response = await http.get(
        Uri.parse("$root/get_pharmacist?pharmacy_id=$pharmacyId"),
      );
      print("$root/get_pharmacist?pharmacy_id=$pharmacyId");
      final body = jsonDecode(response.body);


      print("Pharmacist_response:${response.body}");

      if (body["status"] == true) {
        return (body["data"] as List)
            .map((e) => PharmacistModel.fromJson(e))
            .toList();
      }

      return [];
    } catch (e) {
      print(e.toString());
      return [];
    }
  }

  Future<bool> deletePharmacist(String pharmacistId) async {
    try {
      final response = await http.post(
        Uri.parse("$root/delete_pharmacist"),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "pharmacist_id": pharmacistId,
        }),
      );

      final body = jsonDecode(response.body);

      return body["status"] == true;
    } catch (e) {
      print(e.toString());
      return false;
    }
  }
}
