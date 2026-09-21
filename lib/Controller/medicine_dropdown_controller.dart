import 'dart:convert';
import 'package:azpire_new/root/root.dart';
import 'package:http/http.dart' as http;

import '../Model/medicine_dropdown.dart';

class MedicationDropdownController {

  Future<MedicationDropdownModel?> getMedicationDropdown(
      String userId) async {

    try {

      final response = await http.get(
        Uri.parse(
          "$root/get_medication_dropdown?user_id=$userId",
        ),
      );

      print("drop_field:${response.body}");
print("$root/get_medication_dropdown?user_id=$userId");
      if (response.statusCode == 200) {

        final jsonData = jsonDecode(response.body);

        if (jsonData["status"] == "Success") {

          return MedicationDropdownModel.fromJson(jsonData);

        }

      }

    } catch (e) {

      print(e);

    }

    return null;
  }
}