


import 'dart:io';
import 'dart:ui';
import 'package:azpire_new/Controller/editprofile_controller.dart';
import 'package:azpire_new/View/edit_emai.dart';
import 'package:azpire_new/View/profile.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/utils/appimages.dart';
import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:easy_radio/easy_radio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:image_picker/image_picker.dart';
import '../../utils/apptext.dart';
import 'edit phone number.dart';
import 'package:oktoast/oktoast.dart';
import 'package:flutter/foundation.dart'; // for kIsWeb


class EditProfile extends StatefulWidget {
  @override
  State<EditProfile> createState() => _EditProfileState();
}
class _EditProfileState extends State<EditProfile> {
  var fname;
  var lname;
  var dob;
  var age;
  var sex;
  var height;
  var weight;
  var mobile_no;
  var email;
  var profile_image;
  bool isLoading = true;
  bool isLoading_1 = false;
  String selectedDate = "Select Date";
  TextEditingController fnamecontroller = TextEditingController();
  TextEditingController lnamecontroller = TextEditingController();
  TextEditingController monthController = TextEditingController();
  TextEditingController dayController = TextEditingController();
  TextEditingController yearController = TextEditingController();
  TextEditingController heightController = TextEditingController();
  TextEditingController weightController = TextEditingController();
  TextEditingController mobnumController = TextEditingController();
  TextEditingController mailController = TextEditingController();
  int? _groupValue = 0;
  File? shopImage;

  final EditProfileController _profilecontroller = EditProfileController();

  @override
  void initState() {
    super.initState();
    Profile_Details();
  }

  Future<void> Profile_Details() async {
    await _profilecontroller.Profile_Details(
      setState: setState,
      updateFname: (val) => fname = val,
      updateLname: (val) => lname = val,
      updateDob: (val) => dob = val,
      updateAge: (val) => age = val,
      updateSex: (val) => sex = val,
      updateHeight: (val) => height = val,
      updateWeight: (val) => weight = val,
      updateMobile: (val) => mobile_no = val,
      updateEmail: (val) => email = val,
      updateProfileImage: (val) => profile_image = val,
      setLoading: (val) => isLoading = val,
      fnamecontroller: fnamecontroller,
      lnamecontroller: lnamecontroller,
      monthController: monthController,
      dayController: dayController,
      yearController: yearController,
      heightController: heightController,
      weightController: weightController,
      mobnumController: mobnumController,
      mailController: mailController,
      updateGroupValue: (val) => _groupValue = val,
    );
  }


  @override
  void dispose() {
    fnamecontroller.dispose();
    lnamecontroller.dispose();
    monthController.dispose();
    dayController.dispose();
    yearController.dispose();
    heightController.dispose();
    weightController.dispose();
    mobnumController.dispose();
    mailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery
        .of(context)
        .size;
    return WillPopScope(
      onWillPop: () async {
        //Get.to(() => Profile());
        Get.back();
        return true;
      },
      child: Scaffold(
        backgroundColor: AppColors.updatedcolor,
        appBar: AppBar(
          centerTitle: true,
          title: Text(
              AppText.editprofile,
              style: Apptextstyle.s18wbap.copyWith(color: Colors.white)
          ),
          backgroundColor: AppColors.updatedcolor,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              Get.back();
            },
          ),
        ),
        body: isLoading ? buildShimmer() : buildProfileDetails(context),
      ),
    );
  }

  Widget buildShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        children: [
          Center(
            child: CircleAvatar(
              radius: 65,
              backgroundColor: Colors.white,
            ),
          ),
          Container(
            height: 450,
            width: double.infinity,
            child: ListView.builder(
              itemCount: 5,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      Container(
                        height: 20,
                        color: Colors.white,
                      ),
                      SizedBox(height: 8),
                      Container(
                        height: 20,
                        color: Colors.white,
                      ),
                      Divider(),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showRoundedDatePicker() async {
    DateTime? newDateTime = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData(
            // colorScheme: ColorScheme.light(
            //   primary: Colors.pink, // header background color
            //   onPrimary: Colors.white, // header text color
            //   onSurface: Colors.black, // body text color
            // ),
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF365C7F),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
            dialogBackgroundColor: Colors.white,
            // background color of the dialog
            textTheme: TextTheme(
              bodyMedium: TextStyle(color: Colors.black),
            ),
          ),
          child: child!,
        );
      },
    );
    if (newDateTime != null) {
      setState(() {
        monthController.text = DateFormat('MMM').format(newDateTime);
        dayController.text = DateFormat('dd').format(newDateTime);
        yearController.text = DateFormat('yyyy').format(newDateTime);
      });
    }
  }

  Future<void> show_dialogue() async {
    // Check camera permission only
    var cameraStatus = await Permission.camera.status;

    // Request permission if denied
    if (cameraStatus.isDenied) {
      await Permission.camera.request();
    }

    // Check if permanently denied
    if (cameraStatus.isPermanentlyDenied) {
      openAppSettings();
      return;
    }

    // No need to check READ_MEDIA_IMAGES or Permission.photos anymore
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          AppText.choosewith,
          style: Apptextstyle.s16wbcB,
        ),
        content: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () async {
                  await _handleImageSelectiongallery();
                  Navigator.of(context, rootNavigator: true).pop();
                },
                child: Container(
                  width: 200,
                  decoration: const BoxDecoration(
                    color: Color(0xff275176),
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  padding: const EdgeInsets.all(14),
                  child: Center(
                    child: Text(
                      AppText.gallery,
                      style: Apptextstyle.s16wbcW,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: () async {
                  await _handleImageSelectioncamera();
                  Navigator.of(context, rootNavigator: true).pop();
                },
                child: Container(
                  width: 200,
                  decoration: const BoxDecoration(
                    color: Color(0xff275176),
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  padding: const EdgeInsets.all(14),
                  child: Center(
                    child: Text(
                      AppText.camera,
                      style: Apptextstyle.s16wbcW,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }







  _handleImageSelectiongallery() async {
    var result;
    print('photo-------');
    result = await ImagePicker().pickImage(
      imageQuality: 70,
      maxWidth: 1440,
      source: ImageSource.gallery,
    );
    setState(() {
      shopImage = result != null ? File(result.path) : null;
    });
  }

  _handleImageSelectioncamera() async {
    var result = await ImagePicker().pickImage(
      imageQuality: 70,
      maxWidth: 1440,
      source: ImageSource.camera, // Make sure this is set to camera
    );
    setState(() {
      shopImage = result != null ? File(result.path) : null;
    });
  }

  Widget buildProfileDetails(BuildContext context) {
    Size size = MediaQuery
        .of(context)
        .size;
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.white,
        ),
        // color: AppColors.White,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Center(
                  child: InkWell(
                    onTap: () {
                      show_dialogue();
                    },
                    child: Stack(
                      children: [
                        profile_image == null || profile_image == " " ||
                            profile_image == "None"
                            ? CircleAvatar(
                          backgroundImage: shopImage == null ? AssetImage(
                              Appimages.profilelogo) : FileImage(
                              shopImage!) as ImageProvider,
                          radius: 60,
                        )
                            :
                        CircleAvatar(
                          backgroundImage: shopImage == null ? NetworkImage(
                              profile_image) : FileImage(
                              shopImage!) as ImageProvider,
                          radius: 60,
                        ),
                        Positioned(
                          top: 90,
                          left: 85,
                          child: Icon(Icons.linked_camera_sharp, size: 18,
                              //color: Color(0xFF5F6368)),
                              color: Platform.isIOS ? Color(0xFF5F6368) : AppColors.others_L),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(15, 20, 15, 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: fnamecontroller,
                        keyboardType: TextInputType.text,
                        decoration: InputDecoration(
                          hintText: AppText.edit_Fname,
                          focusColor: Color(0xFF275176),
                          hintStyle: TextStyle(
                              color: Colors.grey.shade500, fontSize: 14),
                        ),
                      ),
                      SizedBox(height: 15),
                      TextFormField(
                        controller: lnamecontroller,
                        keyboardType: TextInputType.text,
                        decoration: InputDecoration(
                          hintText: AppText.edit_Lname,
                          focusColor: Color(0xFF275176),
                          hintStyle: TextStyle(
                              color: Colors.grey.shade500, fontSize: 14),
                        ),
                      ),
                      SizedBox(height: 15),
                      Text(AppText.E_bday),
                      SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              onTap: () {
                                _showRoundedDatePicker();
                              },
                              controller: monthController,
                              readOnly: true,
                              decoration: InputDecoration(
                                hintText: AppText.edit_month,
                                focusColor: Color(0xFF275176),
                                hintStyle: TextStyle(
                                    color: Colors.grey.shade500, fontSize: 14),
                              ),
                            ),
                          ),
                          SizedBox(width: 5),
                          Expanded(
                            child: TextFormField(
                              onTap: () {
                                _showRoundedDatePicker();
                              },
                              controller: dayController,
                              readOnly: true,
                              decoration: InputDecoration(
                                hintText: AppText.edit_day,
                                focusColor: Color(0xFF275176),
                                hintStyle: TextStyle(
                                    color: Colors.grey.shade500, fontSize: 14),
                              ),
                            ),
                          ),
                          SizedBox(width: 5),
                          Expanded(
                            child: TextFormField(
                              onTap: () {
                                _showRoundedDatePicker();
                              },
                              controller: yearController,
                              readOnly: true,
                              decoration: InputDecoration(
                                hintText: AppText.edit_year,
                                focusColor: Color(0xFF275176),
                                hintStyle: TextStyle(
                                    color: Colors.grey.shade500, fontSize: 14),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 15),
                      Text(AppText.E_sex),
                      SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              EasyRadio<int>(
                                value: 1,
                                groupValue: _groupValue,
                                onChanged: (value) {
                                  setState(() {
                                    _groupValue = value;
                                  });
                                },
                              ),
                              SizedBox(width: 10,),
                              Text(AppText.E_male, style: TextStyle(fontSize: 16,
                                  color: _groupValue == 1
                                      ? Color(0xFF365c7f)
                                      : Colors.grey.shade400),)
                            ],
                          ),
                          Row(
                            children: [
                              EasyRadio<int>(
                                value: 2,
                                groupValue: _groupValue,
                                onChanged: (value) {
                                  setState(() {
                                    _groupValue = value;
                                  });
                                },
                              ),
                              SizedBox(width: 10,),
                              Text(AppText.E_female, style: TextStyle(fontSize: 16,
                                  color: _groupValue == 2
                                      ? Color(0xFF365c7f)
                                      : Colors.grey.shade400))
                            ],
                          ),
                          Row(
                            children: [
                              EasyRadio<int>(
                                value: 3,
                                groupValue: _groupValue,
                                onChanged: (value) {
                                  setState(() {
                                    _groupValue = value;
                                  });
                                },
                              ),
                              SizedBox(width: 10,),
                              Text(AppText.E_others, style: TextStyle(fontSize: 16,
                                  color: _groupValue == 3
                                      ? Color(0xFF365c7f)
                                      : Colors.grey.shade400))
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 15),
                      Row(
                        children: [
                          // Container(
                          //   width: size.width * 0.3,
                          //   child: TextFormField(
                          //     keyboardType: TextInputType.number,
                          //     controller: heightController,
                          //     decoration: InputDecoration(
                          //       hintText: AppText.edit_height,
                          //       focusColor: Color(0xFF275176),
                          //       hintStyle: TextStyle(
                          //           color: Colors.grey.shade500, fontSize: 14),
                          //     ),
                          //   ),
                          // ),
                          // SizedBox(width: 30),
                          // Container(
                          //   width: size.width * 0.3,
                          //   child: TextFormField(
                          //     controller: weightController,
                          //     keyboardType: TextInputType.number,
                          //     decoration: InputDecoration(
                          //       hintText:AppText.edit_weight,
                          //       focusColor: Color(0xFF275176),
                          //       hintStyle: TextStyle(
                          //           color: Colors.grey.shade500, fontSize: 14),
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                      SizedBox(height: 15),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: TextFormField(
                              readOnly: true,
                              controller: mobnumController,
                              keyboardType: TextInputType.phone,

                              decoration: InputDecoration(

                                  hintText: AppText.edit_mobileno,
                                  // focusColor: Color(0xFF275176),
                                  hintStyle: TextStyle(
                                      color: Colors.grey.shade500, fontSize: 14),
                                  suffixIcon: IconButton(onPressed: () async{
                                    final SharedPreferences prefs = await SharedPreferences.getInstance();
                                    var user_id = prefs.getString('user_id') ?? "";
                                    Get.to(() =>
                                        edit_phone_number(
                                            mobnum: mobnumController.text,
                                            user_id: user_id));
                                  },
                                    icon: Icon(Icons.edit),
                                    color: Colors.grey.shade400,)
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            // height: 50,
                            // width: size.width*0.6,
                            child: TextFormField(
                              readOnly: true,
                              controller: mailController,
                              keyboardType: TextInputType.emailAddress,
                              maxLines: 2,
                              minLines: 1,
                              decoration: InputDecoration(
                                  hintText:AppText.edit_emailid,
                                  focusColor: Color(0xFF275176),
                                  hintStyle: TextStyle(
                                      color: Colors.grey.shade500, fontSize: 14),
                                  suffixIcon: IconButton(onPressed: () async{
                                    final SharedPreferences prefs = await SharedPreferences.getInstance();
                                    var user_id = prefs.getString('user_id') ?? "";
                                    Get.to(() =>
                                        edit_email(email_id: mailController.text,
                                            user_id: user_id));
                                  },
                                    icon: Icon(Icons.edit),
                                    color: Colors.grey.shade400,)
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 30),
                      // Center(
                      //   child: InkWell(
                      //     onTap: () {
                      //       validate();
                      //     },
                      //     child: Container(
                      //       decoration: BoxDecoration(
                      //           borderRadius: BorderRadius.circular(8),
                      //           gradient: AppColors.button
                      //       ),
                      //       child: Padding(
                      //         padding: const EdgeInsets.fromLTRB(30, 8, 30, 8),
                      //         child: Text(
                      //             AppText.E_btn,
                      //             style: Apptextstyle.s20wbcW
                      //         ),
                      //       ),
                      //     ),
                      //   ),
                      // ),
                      Center(
                        child: isLoading_1
                            ?  CircularProgressIndicator(
                          color: AppColors.updatedbuttoncolor,
                          strokeWidth: 3,
                        )
                            : InkWell(
                          onTap: () {
                            validate();
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              gradient: AppColors.button,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(30, 8, 30, 8),
                              child: Text(
                                AppText.E_btn,
                                style: Apptextstyle.s20wbcW,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // validate() {
  //   if (monthController.text.isEmpty)
  //     showToast("Kindly Select Date");
  //   else
  //     editTheData(context);
  // }

  Future<void> validate() async {
    if (monthController.text.isEmpty) {
      showToast("Kindly Select Date");
      return;
    }

    setState(() {
      isLoading_1 = true;
    });

    await editTheData(context);
  }



  Future<void> editTheData(BuildContext context) async {
    _profilecontroller.editTheData(
      context,
      fnamecontroller: fnamecontroller,
      lnamecontroller: lnamecontroller,
      monthController: monthController,
      dayController: dayController,
      yearController: yearController,
      groupValue: _groupValue,
      heightController: heightController,
      weightController: weightController,
      mobnumController: mobnumController,
      mailController: mailController,
      shopImage: shopImage,
      showToast: showToast,
    );
  }

}
