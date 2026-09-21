// import 'dart:convert';
// import 'package:azpire_new/Model/medicine_model.dart';
// import 'package:http/http.dart' as http;
//
// import '../View/meds_alarm_screen.dart';
// import '../root/root.dart';
//
// class AlarmController {
//
//
//   Future<Map<String, dynamic>> addAlarm({
//     required String userId,
//     required List<int> medicineIds,
//     required List<int> weekdays,
//     required String alarmTime,
//     required String startDate,
//   }) async {
//     try {
//       var request = http.MultipartRequest(
//         "POST",
//         Uri.parse("$root/add_alerm"),
//       );
//
//       request.fields["user_id"] = userId;
//       request.fields["medicine_id"] = medicineIds.toString();
//       request.fields["weekdays"] = weekdays.toString();
//       request.fields["alerm_time"] = alarmTime;
//       request.fields["start_date"] = startDate;
//
//       final streamedResponse = await request.send();
//       final response = await http.Response.fromStream(streamedResponse);
//
//       print("Status Code: ${response.statusCode}");
//       print("Response: ${response.body}");
//
//       if (response.statusCode == 200 || response.statusCode == 201) {
//         if (response.body.isNotEmpty) {
//           final Map<String, dynamic> jsonResponse =
//           jsonDecode(response.body);
//
//           print("------------ API Response ------------");
//           print("Status  : ${jsonResponse['status']}");
//           print("Message : ${jsonResponse['message']}");
//           print("--------------------------------------");
//
//           return jsonResponse;
//         } else {
//           return {
//             "status": false,
//             "message": "Empty response from server",
//           };
//         }
//       } else {
//         return {
//           "status": false,
//           "message": "Server Error (${response.statusCode})",
//         };
//       }
//     } catch (e) {
//       print("Add Alarm Error: $e");
//
//       return {
//         "status": false,
//         "message": e.toString(),
//       };
//     }
//   }
//
//   Future<List<MedicationReminder>> getAlarmList(int userId) async {
//     print("Step 1: getAlarmList called");
//     print("URL: $root/alerm_list?user_id=$userId");
//
//     try {
//       print("Step 2: Sending request...");
//
//       final response = await http.get(
//         Uri.parse("$root/alerm_list?user_id=$userId"),
//         headers: {
//           "Accept": "application/json",
//         },
//       );
//
//       print("Step 3: Response received");
//       print("Status Code: ${response.statusCode}");
//       print("Response Body: ${response.body}");
//
//       if (response.statusCode == 200) {
//         print("Step 4: Status code is 200");
//
//         final Map<String, dynamic> jsonData = jsonDecode(response.body);
//
//         print("Step 5: JSON Decoded");
//         print(jsonData);
//
//         if (jsonData["status"] == true) {
//           print("Step 6: API status is true");
//
//           final list = (jsonData["data"] as List)
//               .map((e) => MedicationReminder.fromJson(e))
//               .toList();
//
//           print("Step 7: Parsed ${list.length} reminders");
//
//           return list;
//         } else {
//           print("Step 6 Failed: status=false");
//         }
//       } else {
//         print("HTTP Error: ${response.statusCode}");
//       }
//
//       print("Returning empty list");
//       return [];
//     } catch (e, stackTrace) {
//       print("Exception: $e");
//       print(stackTrace);
//       return [];
//     }
//   }
//   Future<Map<String, dynamic>?> deleteAlarm(int id) async {
//      String url = "$root/delete_alerm";
//
//     try {
//       var request = http.MultipartRequest('POST', Uri.parse(url));
//
//       // Add form-data field
//       request.fields['id'] = id.toString();
//
//       // Send request
//       var streamedResponse = await request.send();
//
//       // Convert streamed response to normal response
//       var response = await http.Response.fromStream(streamedResponse);
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//
//         return {
//           "success": data["status"] == true,
//           "message": data["message"] ?? "",
//           "data": data,
//         };
//       } else {
//         return {
//           "success": false,
//           "message": "Server error: ${response.statusCode}",
//         };
//       }
//     } catch (e) {
//       return {
//         "success": false,
//         "message": e.toString(),
//       };
//     }
//   }
// }
//
//
import 'dart:convert';
import 'package:azpire_new/Model/medicine_model.dart';
import 'package:http/http.dart' as http;

import '../View/meds_alarm_screen.dart';
import '../root/root.dart';

class AlarmController {


  Future<Map<String, dynamic>> addAlarm({
    required String userId,
    required List<int> medicineIds,
    required List<int> weekdays,
    required String alarmTime,
    required String startDate,
  }) async {
    try {
      var request = http.MultipartRequest(
        "POST",
        Uri.parse("$root/add_alerm"),
      );

      request.fields["user_id"] = userId;
      request.fields["medicine_id"] = medicineIds.toString();
      request.fields["weekdays"] = weekdays.toString();
      request.fields["alerm_time"] = alarmTime;
      request.fields["start_date"] = startDate;

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print("Status Code: ${response.statusCode}");
      print("Alarm_Response: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.body.isNotEmpty) {
          final Map<String, dynamic> jsonResponse =
          jsonDecode(response.body);

          print("------------ API Response ------------");
          print("Status  : ${jsonResponse['status']}");
          print("Message : ${jsonResponse['message']}");
          print("--------------------------------------");

          return jsonResponse;
        } else {
          return {
            "status": false,
            "message": "Empty response from server",
          };
        }
      } else {
        return {
          "status": false,
          "message": "Server Error (${response.statusCode})",
        };
      }
    } catch (e) {
      print("Add Alarm Error: $e");

      return {
        "status": false,
        "message": e.toString(),
      };
    }
  }

  Future<List<AlarmGroup>> getAlarmList(int userId) async {
    print("Step 1: getAlarmList called");
    print("URL: $root/alerm_list?user_id=$userId");

    try {
      final response = await http.get(
        Uri.parse("$root/alerm_list?user_id=$userId"),
        headers: {
          "Accept": "application/json",
        },
      );

      print("Step 3: Response received");
      print("Status Code: ${response.statusCode}");
      print("Alarm_Response Body: ${response.body}");

      if (response.statusCode != 200) {
        print("HTTP Error: ${response.statusCode}");
        return [];
      }

      final Map<String, dynamic> jsonData = jsonDecode(response.body);

      if (jsonData["status"] != true) {
        print("Step Failed: status=false");
        return [];
      }

      final Map<String, dynamic> data =
          (jsonData["data"] as Map?)?.cast<String, dynamic>() ?? {};

      // Flatten every device/group bucket into one ordered list of raw entries.
      final List<Map<String, dynamic>> rawEntries = [];
      data.forEach((_, value) {
        if (value is List) {
          for (final item in value) {
            if (item is Map) {
              rawEntries.add(item.cast<String, dynamic>());
            }
          }
        }
      });

      // Re-group by (alarm_time, weekdays), preserving first-seen order.
      final Map<String, AlarmGroup> groupedByKey = {};
      final List<String> keyOrder = [];

      for (final entry in rawEntries) {
        final time = entry["alarm_time"]?.toString() ?? "";
        final weekdays = List<int>.from(entry["weekdays"] ?? []);
        final key = "$time|${weekdays.join(',')}";

        final medicine = AlarmMedicineItem.fromJson(entry);

        if (groupedByKey.containsKey(key)) {
          groupedByKey[key]!.medicines.add(medicine);
        } else {
          groupedByKey[key] = AlarmGroup(
            time: time,
            weekdays: weekdays,
            medicines: [medicine],
          );
          keyOrder.add(key);
        }
      }

      final groups = keyOrder.map((k) => groupedByKey[k]!).toList();
      print("Step Final: Parsed ${groups.length} alarm groups"
          " (${rawEntries.length} total medicines)");

      return groups;
    } catch (e, stackTrace) {
      print("Exception: $e");
      print(stackTrace);
      return [];
    }
  }
  Future<Map<String, dynamic>?> deleteAlarm(String id) async {
    String url = "$root/delete_alerm";

    try {
      var request = http.MultipartRequest('POST', Uri.parse(url));

      // Add form-data field
      request.fields['alarm_group_id'] = id.toString();

      // Send request
      var streamedResponse = await request.send();

      // Convert streamed response to normal response
      var response = await http.Response.fromStream(streamedResponse);


      if (response.statusCode == 200) {
        print("Delete_alarm:${response.body}");
        final data = jsonDecode(response.body);
        print("Delete_alarm1:$data");
        return {
          "success": data["status"] == true,
          "message": data["message"] ?? "",
          "data": data,
        };
      } else {
        return {
          "success": false,
          "message": "Server error: ${response.statusCode}",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }
  Future<Map<String, dynamic>?> getAlarmDetails(String alarmGroupId) async {
    print("Step 1: getAlarmDetails called");
    print("URL: $root/get_alerm?alarm_group_id=$alarmGroupId");

    try {
      final response = await http.get(
        Uri.parse("$root/get_alerm?alarm_group_id=$alarmGroupId"),
        headers: {
          "Accept": "application/json",
        },
      );

      print("Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode != 200) {
        return {
          "status": false,
          "message": "Server Error (${response.statusCode})",
        };
      }

      if (response.body.isEmpty) {
        return {
          "status": false,
          "message": "Empty response from server",
        };
      }

      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
      return jsonResponse;
    } catch (e, stackTrace) {
      print("Get Alarm Details Error: $e");
      print(stackTrace);
      return {
        "status": false,
        "message": e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> updateAlarm({
    required String userId,
    required List<int> medicineIds,
    required List<int> weekdays,
    required String alarmTime,
    required String startDate,
    required String alarmgroupid,
  }) async {
    try {
      var request = http.MultipartRequest(
        "POST",
        Uri.parse("$root/update_alerm"),
      );

      request.fields["user_id"] = userId;
      request.fields["medicine_id"] = medicineIds.toString();
      request.fields["weekdays"] = weekdays.toString();
      request.fields["alerm_time"] = alarmTime;
      request.fields["start_date"] = startDate;
      request.fields["alarm_group_id"] = alarmgroupid;

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print("Status Code: ${response.statusCode}");
      print("Response: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.body.isNotEmpty) {
          final Map<String, dynamic> jsonResponse =
          jsonDecode(response.body);

          print("------------ API Response ------------");
          print("Status  : ${jsonResponse['status']}");
          print("Message : ${jsonResponse['message']}");
          print("--------------------------------------");

          return jsonResponse;
        } else {
          return {
            "status": false,
            "message": "Empty response from server",
          };
        }
      } else {
        return {
          "status": false,
          "message": "Server Error (${response.statusCode})",
        };
      }
    } catch (e) {
      print("Update Alarm Error: $e");

      return {
        "status": false,
        "message": e.toString(),
      };
    }
  }
}


