import 'dart:convert';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:azpire_new/Controller/login_controller.dart';
import 'package:azpire_new/FCM_Token/fcm_token.dart';
import 'package:azpire_new/root/root.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/utils/appimages.dart';
import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:azpire_new/web_app/platform_utils_io.dart';
import 'package:azpire_new/widgets/custom_button/My_Button.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:azpire_new/widgets/custom_textfield.dart';
import 'package:azpire_new/widgets/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:azpire_new/email_screen/email_screen.dart';
import 'package:azpire_new/View/Signup_screen.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/apptext.dart';
import '../widgets/customphone_field.dart';
import 'login_otp_screen.dart';
import 'package:get/get.dart';



class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController phone = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final FCMToken _fcmToken = FCMToken();
  //final ApiService _apiService = ApiService();
  final LoginController _controller = LoginController();
  String? MobileOTP;
  String? mobileno;
  String? user;
  String? completePhoneNumber = '';
  bool isLoading = false;
  String? token;
  bool _isPhoneValid = true;
  bool isweb = false;
  late SharedPreferences prefs; // Declare SharedPreferences instance


  @override
  void initState() {
    super.initState();
    initializePreferences();
    requestNotificationPermissions();
    
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!kIsWeb && Theme.of(context).platform == TargetPlatform.iOS) {
        final status = await AppTrackingTransparency.trackingAuthorizationStatus;
        if (status == TrackingStatus.notDetermined) {
          await AppTrackingTransparency.requestTrackingAuthorization();
        }
      }
    });
  }






  Future<void> initializePreferences() async {
    prefs = await SharedPreferences.getInstance();

    //token = prefs.getString('token');
   token =  prefs.getString('token') ?? 'No FCM Token';
    getToken();
  }

  Future<void> requestNotificationPermissions() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

  }

  Future<void> getToken() async{
    await _fcmToken.getToken(
      prefs: prefs,
      setState: setState,
      token: token,
    );

  }


  // Future<void> login() async {
  //
  //   if (!_isPhoneValid || completePhoneNumber == null || completePhoneNumber!.isEmpty) {
  //     setState(() {
  //       _isPhoneValid = false; // ✅ Force error display
  //     });
  //     return;
  //   }
  //
  //   if(mounted)
  //   setState(() {
  //     isLoading = true;
  //   });
  //
  //   try {
  //     await _controller.login(
  //       completePhoneNumber: completePhoneNumber ?? '',
  //       token: token ?? '',
  //       onOtpReceived: MobileOTP.toString(),
  //       onUserReceived: user.toString(),
  //       onMobileNoReceived: mobileno.toString(),
  //     );
  //
  //   } catch (e) {
  //     print('Login error: $e');
  //   } finally {
  //     setState(() {
  //       isLoading = false;
  //     });
  //   }
  // }

  Future<void> login() async {

    // final prefs = await SharedPreferences.getInstance();
    // final userType = prefs.getString('user_type') ?? 'Unknown';
    // print("Retrieved user_type from SharedPreferences: $userType");

    if (!_isPhoneValid || completePhoneNumber == null || completePhoneNumber!.isEmpty) {
      setState(() {
        _isPhoneValid = false; // ✅ Force error display
      });
      return;
    }

    if(mounted)
      setState(() {
        isLoading = true;
      });

    try {
      await _controller.login(
        completePhoneNumber: completePhoneNumber ?? '',
        token: token ?? '',
        onOtpReceived: MobileOTP.toString(),
        onUserReceived: user.toString(),
        onMobileNoReceived: mobileno.toString(),
        //userType: userType,
      );

    } catch (e) {
      print('Login error: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }





  @override
  Widget build(BuildContext context) {
    precacheImage(const AssetImage("assets/gif/logo.gif"), context);
    Size size = MediaQuery.of(context).size;
    return WillPopScope(
        onWillPop: () async {
      bool shouldExit = await showExitConfirmationDialog(context);
      return shouldExit;
    },
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Scaffold(
          backgroundColor: AppColors.updatedcolor,
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.0),
            child: Center(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SizedBox(height: 180),
                      // kIsWeb==true?Image.asset(
                      //   "assets/gif/logo.webp",
                      //   height: size.height * 0.15,
                      //   fit: BoxFit.cover,
                      // ):
                      Container(
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10),color: AppColors.White),

                        child: Padding(

                          padding: const EdgeInsets.all(8.0),
                          child: Image.asset(
                            "assets/gif/logo.gif",
                            height: size.height * 0.15,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(AppText.aspireTitle,
                          style: Apptextstyle.s20wbcothers.copyWith(color: AppColors.White)),
                      SizedBox(height: 30),
                      Container(
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10),color: AppColors.White),

                        child: Column(
                          children: [

                            SizedBox(height: 20),
                            Text(
                             AppText.login,
                              style: Apptextstyle.s20wbcothers
                            ),
                            SizedBox(height: 20),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 30.0),
                                child: Text(
                                 AppText.mobileno,
                                  style: Apptextstyle.s13wbcgery,
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 30),
                              child: Column(
                                children: [
                                CustomPhoneField(
                                initialCountryCode: AppText.country,
                                isPhoneValid: _isPhoneValid,
                                onChanged: (number, isValid) {
                                  setState(() {
                                    completePhoneNumber = number;
                                    _isPhoneValid = isValid;
                                  });
                                }, onEnterPressed: () {
                                  login();
                                },
                              ),
                                  SizedBox(height: 25),
                                  isLoading == false
                                      ? MyButton(
                                    press: () {
                                      login();
                                    },
                                    text: AppText.generateotp,
                                  )
                                      : Center(child: Image.asset(
                                    Appimages.applogo,
                                    height: size.height*0.07,
                                    fit: BoxFit.contain,
                                  ),),
                                  SizedBox(height: 20),
                                  Text(AppText.OR, style: Apptextstyle.s16wncothers),
                                  SizedBox(height: 20),
                                  GestureDetector(
                                    onTap: () {
                                      Get.to(() => EmailScreen());
                                    },
                                    child: TextTitle(
                                        title: AppText.emailsignup,
                                        color: AppColors.others),
                                  ),
                                  SizedBox(height: 100),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(AppText.dontHaveAccount,
                                          style: Apptextstyle.s13wbcgrey),
                                      TextButton(
                                          onPressed: () {
                                            Get.to(() => SignupScreen());
                                          },
                                          child: Text(AppText.SIGNUP,
                                              style: Apptextstyle.s13wncblue))
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a confirmation dialog when the user presses the back button.
Future<bool> showExitConfirmationDialog(BuildContext context) async {
  bool exit = false;
  await showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        backgroundColor: Colors.white,
        title: Text(AppText.exitapp, style: Apptextstyle.s15wbcothers,),
        content: Text(AppText.sure_exit, style: Apptextstyle.s13wbcgrey,),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () {
                  Navigator.of(context).pop(); // Dismiss dialog
                },
                child: Container(
                  decoration: BoxDecoration(
                   color: Colors.red,
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                    child: Row(
                      children: [
                        Text(
                            AppText.cancel,
                            style: Apptextstyle.s15wbcW
                        ),
                        SizedBox(width: 5,),
                        Icon(Icons.logout,color: Colors.white,)
                      ],
                    ),
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  exit = true;
                  SystemNavigator.pop();
                  //Navigator.of(context).pop(); // Dismiss dialog
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.fromLTRB(25, 4, 20, 4),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,// 👈 THIS is required
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Center(
                            child: Text(
                              AppText.exit,
                              style: Apptextstyle.s15wbcW,
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.arrow_right_alt_sharp,
                            color: Colors.white,
                          ),
                        ],
                      ),

                    ),
                  ),
                ),
              ),
            ],
          )
        ],
      );
    },
  );
  return exit;
}

