
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:azpire_new/connection_checker/checking_connection.dart';
import 'package:azpire_new/root/root.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../Model/register_screen_model.dart';
import '../View/signup_Mobile_otp.dart';
import 'package:oktoast/oktoast.dart';
import 'package:flutter/foundation.dart';

class RegisterController{



  Future<void> registerUser({
    required String completePhoneNumber,
    required String username,
    required String email,
    required String userType,
  }) async
  {
    final bool hasInternet = await checkInternetConnection();

    if (!hasInternet) {
      showCustomToast("Please check your Wi-Fi or mobile data connection");
      return;
    }

    final String url = '$root/signin';

    final Map<String, String> userData = {
      'username': username,
      'mobile_no': completePhoneNumber,
      'email': email,
      'user_type': userType,
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        body: userData,)
          .timeout(Duration(seconds: 10),
        onTimeout: () {
          // Just show toast, no need to throw
          //showCustomToast("Time Out");
          // Return a dummy response so code continues
          throw TimeoutException("Request Timeout");
        },
      );

      print("Register Status Code: ${response.statusCode}");
      print("Register Response: ${response.body}");

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse["status"] == "SUCCESS") {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('user_type', userType);

          String mobileOtp = jsonResponse['data']['mobile_otp'].toString();
          showToast("OTP Sent Successfully");

          Get.to(() =>
              MobileOtpScreen(
                MobileOTP: mobileOtp,
                user: username,
                mobileno: completePhoneNumber,
                userType: userType,
              ));
        } else {
          showToast(jsonResponse["message"] ?? "Registration failed");
        }
      } else {
        showToast("Server error: ${response.statusCode}");
      }
    } catch (e) {
      if (e is TimeoutException) {
        showCustomToast("Timed Out");
      }
      else if (e is SocketException) {
        showCustomToast("No Internet Connection");
      }
      else {
        showCustomToast("Something went wrong. Please try again.");
      }
      print("Register Exception: $e");
      //showToast("Something went wrong. Please try again.");
    }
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

  Widget _slideFromRight(
      BuildContext context,
      Widget child,
      AnimationController controller,
      double percent,
      ) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: Offset(1.2, 0.0), // far right
        end: Offset(-1.2, 0.0),  // f // Slide to original position
      ).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.easeInOut,
      )),
      child: child,
    );
  }


// showToast(String msg) {
  //   Fluttertoast.showToast(
  //     msg: msg,
  //     toastLength: Toast.LENGTH_SHORT,
  //     gravity: ToastGravity.BOTTOM,
  //     timeInSecForIosWeb: 1,
  //     backgroundColor: Colors.black,
  //     textColor: Colors.white,
  //     fontSize: 16.0,
  //   );
  // }



