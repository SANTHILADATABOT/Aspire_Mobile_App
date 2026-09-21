

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:azpire_new/Model/pairdevice_model.dart';
import 'package:azpire_new/connection_checker/checking_connection.dart';
import 'package:azpire_new/root/root.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:oktoast/oktoast.dart';
import '../root/root.dart';



// Future<Map<String, dynamic>?> pairDevice(String userId, String deviceId) async {
//   final String url = "$root/pair_device";
//
//   try {
//     final response = await http.post(
//       Uri.parse(url),
//       body: {
//         'user_id': userId,
//         'device_id': deviceId,
//       },
//     );
//
//     print('pair_device_api: ${response.body}');
//
//     final jsonResponse = json.decode(response.body);
//
//     // ✅ attach statusCode also
//     jsonResponse['statusCode'] = response.statusCode;
//
//     return jsonResponse;
//
//   } catch (e) {
//     print('Error pairing device: $e');
//     return null;
//   }
// }


Future<Map<String, dynamic>?> pairDevice(
    String userId, String deviceId) async {

  final bool hasInternet = await checkInternetConnection();

  // if (!hasInternet) {
  //   showCustomToast("Please check your Wi-Fi or mobile data connection");
  //   return null;
  // }

  final String url = "$root/pair_device";

  try {
    print("========== PAIR DEVICE API ==========");
    print("URL: $url");
    print("user_id: $userId");
    print("device_id: $deviceId");

    final requestBody = {
      "user_id": userId,
      "device_id": deviceId,
    };

    print("Request Body: ${jsonEncode(requestBody)}");

    final response = await http
        .post(
      Uri.parse(url),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode(requestBody),
    )
        .timeout(const Duration(seconds: 30));

    print("========== PAIR DEVICE RESPONSE ==========");
    print("Status Code: ${response.statusCode}");
    print("Response Headers: ${response.headers}");
    print("Response Body: ${response.body}");

    if (response.body.isEmpty) {
      print("❌ API returned an empty response");
      return null;
    }

    final jsonResponse = jsonDecode(response.body);

    if (jsonResponse is Map<String, dynamic>) {
      jsonResponse["statusCode"] = response.statusCode;
      return jsonResponse;
    }

    print("❌ Unexpected response format");
    return null;
  } on TimeoutException catch (e) {
    print("❌ Pair Device API Timeout: $e");
    return null;
  } on SocketException catch (e) {
    print("❌ Pair Device Socket Error: $e");
    return null;
  } on FormatException catch (e) {
    print("❌ Pair Device JSON Error: $e");
    return null;
  } catch (e, stackTrace) {
    print("❌ Pair Device API Error: $e");
    print("StackTrace: $stackTrace");
    return null;
  }
}

Future<Map<String, dynamic>?> deregisterDevice(
    String userId, String deviceId) async {

  final bool hasInternet = await checkInternetConnection();

  // if (!hasInternet) {
  //   showCustomToast("Please check your Wi-Fi or mobile data connection");
  //   return null;
  // }

  final String url = "$root/deregister_device";

  print('dergister_URL: $url');

  try {
    final response = await http.post(
      Uri.parse(url),
      headers: {
        "Content-Type": "application/json", // ✅ IMPORTANT
      },
      body: json.encode({
        'user_id': userId,
        'device_id': deviceId,
      }),
    );

    print('deviceId: $deviceId');
    print('userId: $userId');
    print('deregister_device_api: ${response.body}');

    final jsonResponse = json.decode(response.body);

    // ✅ attach statusCode
    jsonResponse['statusCode'] = response.statusCode;

    return jsonResponse;

  } catch (e) {
    print('Error deregistering device: $e');
    return null;
  }
}

void showCustomToast(String msg) {
  showToast(
    msg,
    duration: Duration(seconds: 2),
    position: kIsWeb ? ToastPosition.top : ToastPosition.bottom,
    backgroundColor: Colors.black,
    radius: 8.0,
    textPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
    textStyle: TextStyle(
      fontSize: 16.0,
      color: Colors.white,
    ),
    textAlign: TextAlign.center,
    animationCurve: kIsWeb ? Curves.easeInOut : Curves.easeIn,
    animationDuration: const Duration(milliseconds: 400),
    animationBuilder: kIsWeb ? _slideFromRight : null,
  );
}

Widget _slideFromRight(BuildContext context,
    Widget child,
    AnimationController controller,
    double percent,) {
  return SlideTransition(
    position: Tween<Offset>(
      begin: Offset(1.2, 0.0), // far right
      end: Offset(-1.2, 0.0), // f // Slide to original position
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Curves.easeInOut,
    )),
    child: child,
  );
}




// Future<PairDeviceResponse?> pairDevice(String userId, String deviceId) async {
//   const String url = "http://192.168.1.48:8000/aspire_api/pair_device";
//
//   try {
//     final response = await http.post(
//       Uri.parse(url),
//       body: {
//         'user_id': userId,
//         'device_id': deviceId,
//       },
//     );
//
//     print('pair_device_api: ${response.body}');
//
//     if (response.statusCode == 200) {
//       print("Paired_device:${response.body}");
//       final jsonResponse = json.decode(response.body);
//       return PairDeviceResponse.fromJson(jsonResponse);
//     } else {
//       throw Exception('HTTP Error: ${response.statusCode} ${response.body}');
//     }
//   } catch (e) {
//     print('Error pairing device: $e');
//     return null;
//   }
// }