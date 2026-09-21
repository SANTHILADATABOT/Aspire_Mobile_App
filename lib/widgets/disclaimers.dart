import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MedicalDisclaimerDialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      title: Row(
        children: [
          Icon(Icons.info_outline, color: AppColors.d_appbar),
          SizedBox(width: 10),
          Text("Health Disclaimer", style: Apptextstyle.s18wbcB),
        ],
      ),
      content: Text(
        "This application is designed for fitness and wellness monitoring only. "
        "It is NOT intended for medical diagnosis, treatment, or prevention of any disease. "
        "This app integrates with Apple Health to securely read and sync your fitness and wellness data. "
        "Always seek the advice of a physician or other qualified health provider with any questions "
        "regarding a medical condition. Results are for trend monitoring and should not be used as clinical data.",
        style: Apptextstyle.s13wbcgrey,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("I Understand", style: TextStyle(color: AppColors.others, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}


class DisclaimerFooter extends StatefulWidget {
  //final user_id;

  const DisclaimerFooter({super.key, });

  @override
  State<DisclaimerFooter> createState() => _DisclaimerFooterState();
}

class _DisclaimerFooterState extends State<DisclaimerFooter> {

  var user_id;

  @override
  void initState() {
    // TODO: implement initState
    userdata();
    super.initState();
  }

  Future<void>userdata() async {

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    user_id = prefs.getString('user_id');
    print("userid:$user_id");
  }


  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
       // mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if(user_id=="102")
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.favorite, color: Colors.redAccent, size: 16),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  "Data synced with Apple Health",
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.White,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Center(
            child: Text(
              "Disclaimer: For fitness and wellness use only. Not for medical diagnosis.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.White,
                //fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class DisclaimerFooter2 extends StatefulWidget {
  //final user_id;

  const DisclaimerFooter2({super.key, });

  @override
  State<DisclaimerFooter2> createState() => _DisclaimerFooter2State();
}

class _DisclaimerFooter2State extends State<DisclaimerFooter2> {

  var user_id;

  @override
  void initState() {
    // TODO: implement initState
    userdata();
    super.initState();
  }

  Future<void>userdata() async {

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    user_id = prefs.getString('user_id');
    print("all_userid:$user_id");
  }


  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if(user_id == "102")
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.favorite, color: Colors.redAccent, size: 16),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  "Data synced with Apple Health",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            "Disclaimer: For fitness and wellness use only. Not for medical diagnosis.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: Colors.black,
              //fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
