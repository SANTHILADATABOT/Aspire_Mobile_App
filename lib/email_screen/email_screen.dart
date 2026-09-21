
import 'dart:convert';

import 'package:azpire_new/email_screen/verification_otp.dart';
import 'package:azpire_new/root/root.dart';
import 'package:azpire_new/Controller/email_controller.dart';
import 'package:azpire_new/utils/app_color.dart' show AppColors;
import 'package:azpire_new/utils/appimages.dart';
import 'package:azpire_new/utils/apptext.dart';
import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:azpire_new/widgets/custom_button/My_Button.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:azpire_new/widgets/custom_textfield.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:oktoast/oktoast.dart';
import '../root/root.dart';


class EmailScreen extends StatefulWidget {
  EmailScreen({super.key});

  @override
  State<EmailScreen> createState() => _EmailScreenState();
}

class _EmailScreenState extends State<EmailScreen> {
  late final String emailOtp;
  late final String email;
  late final String user;
  bool isLoading = false;

  final TextEditingController emailcontroller = TextEditingController();
  final EmailLoginController _controller = EmailLoginController();
  final _formKey = GlobalKey<FormState>();

  Future<void> emaillogin() async {
   try{
     setState(() {
       isLoading = true;
     });

     final result = await _controller.emailLogin(emailcontroller.text);

     if (result['success']) {
       final emailOtp = result['data']['email_otp'].toString();
       final email = result['data']["email"];
       final Usertype = result['data']["user_type"];
       print("Usertype:$Usertype");
       showCustomToast(result['message']);
       Get.to(() => VerificationOtpScreen(
         email: email!,
         emailOtp: emailOtp,
         userType: Usertype,
       ));
     } else {
       showCustomToast(result['message']);
       setState(() {
         isLoading = false;
       });
     }
   }
   catch(e){
     print("error:$e");
   }
   finally{
     setState(() {
       isLoading = false;
     });
   }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColors.updatedcolor,
      appBar: AppBar(
        backgroundColor: AppColors.updatedcolor,
        elevation: 1,
        leading: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: IconButton(
            icon: Icon(Icons.arrow_back_ios,size: 20,color: AppColors.White,),
            onPressed: (){
              Get.back();
            },
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Center(
          child: Form(
            key: _formKey,
            child: Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10),color: AppColors.White),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 80,),
                    Text(AppText.emailadddress,style: Apptextstyle.s13wbcgrey),
                    CustomTextfield(
                      inputType: TextInputType.emailAddress,
                      hinttext: '',
                      icon: null,
                      controller: emailcontroller,
                      validator:  (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter an email address';
                        } else if (!RegExp(r'^[\w-]+(\.[\w-]+)*@([\w-]+\.)+[a-zA-Z]{2,7}$').hasMatch(value)) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },),
                    SizedBox(height: 60,),
                    Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child:  isLoading == false? MyButton(press: (){

                          if (_formKey.currentState!.validate()) {
                            emaillogin();
                          }
                        }, text: AppText.emailsendotp,
                        ):
                        Center(
                          child: Image.asset(
                            Appimages.applogo,
                            height: size.height*0.07,
                            fit: BoxFit.contain,
                          ),
                        )
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void showCustomToast(String msg) {
  showToastWidget(
    _buildToastWidget(msg),
    duration: Duration(seconds: 2),
    position: kIsWeb ? ToastPosition.top : ToastPosition.bottom,
    animationCurve: kIsWeb ? Curves.easeInOut : Curves.easeIn,
    animationDuration: const Duration(milliseconds: 400),
    animationBuilder: kIsWeb ? _slideFromRight : null,
  );
}

Widget _buildToastWidget(String msg) {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 20),
    padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
    decoration: BoxDecoration(
      color: Colors.black,
      borderRadius: BorderRadius.circular(8.0),
    ),
    child: Text(
      msg,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 16.0,
        color: Colors.white,
      ),
    ),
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
      begin: Offset(1.2, 0.0), // start from right off-screen
      end: Offset(0.0, 0.0),   // slide to original position
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Curves.easeInOut,
    )),
    child: child,
  );
}










//
// showToast(String msg) {
//   Fluttertoast.showToast(
//       msg: msg,
//       toastLength: Toast.LENGTH_SHORT,
//       gravity: ToastGravity.BOTTOM,
//       timeInSecForIosWeb: 1,
//       backgroundColor: Colors.black,
//       textColor: Colors.white,
//       fontSize: 16.0
//   );
//
// }
