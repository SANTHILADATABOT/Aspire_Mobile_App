// lib/controller/dashboard_controller.dart

import 'dart:convert';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/dashboard_model.dart';
import '../root/root.dart';

class DashboardController {




  Future<Map<String, dynamic>?> fetchDashboardload(String userId) async {
    final String url = "$root/dashboard";
    print('URL: $url');
    final timezoneInfo = await FlutterTimezone.getLocalTimezone();
    final String timezone = timezoneInfo.identifier;

    print('User Timezone: $timezone');
    final Map<String, dynamic> userData = {
      'user_id': userId,
      'timezone': timezone,
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        body: userData,
      );
      print('userId: $userId');
      print('dashboard_api: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        print('JsonResponse: $jsonResponse');
        print('userId1: $userId');

        if (jsonResponse['status'] == "SUCCESS") {
          print('userId2: $userId');
          return jsonResponse;
        } else {
          throw Exception('Failed to load dashboard data');
        }
      } else {
        throw Exception('HTTP Error: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching dashboard details: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> submitNudge() async {
     String url =
        "$root/submit_nudge";

     final SharedPreferences prefs = await SharedPreferences.getInstance();
     var user_id = prefs.getString('user_id') ?? "";
     print("user_id:$user_id");

    final Map<String, dynamic> body = {
      "agent_id":user_id,
      "direct_nudge": false,
      "k": 3,
      "version": "agentic",
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode(body),
      );

      print("Submit Nudge Response: ${response.body}");
      //return jsonDecode(response.body);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception("HTTP Error: ${response.statusCode}");
      }

    } catch (e) {
      print("Error submitting nudge: $e");
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchRecentRecords(String userId) async {
    final String url = "$root/recent_records?user_id=$userId";
    print('Recent Records GET URL: $url');

    try {
      final response = await http.get(
        Uri.parse(url),
      );

      print('recent_records response: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == "SUCCESS" && jsonResponse['data'] != null) {
          return jsonResponse['data'];
        }
      }
      return null;
    } catch (e) {
      print('Error fetching recent records: $e');
      return null;
    }
  }




}
