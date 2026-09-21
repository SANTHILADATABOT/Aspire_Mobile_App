import 'dart:io';
import 'package:azpire_new/Controller/doctor_controller.dart';
import 'package:azpire_new/utils/apptext.dart';
import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:azpire_new/widgets/appheader.dart';
import 'package:azpire_new/widgets/dash_circle.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:azpire_new/Model/meds_models.dart';
import 'package:azpire_new/widgets/meds_form_field.dart';
import 'package:azpire_new/widgets/meds_alert_toggle.dart';
import 'package:azpire_new/widgets/meds_save_button.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:azpire_new/utils/apptext.dart';
import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/appimages.dart';
import 'doctor_screen.dart';



class DoctorInfoScreen extends StatefulWidget {
  final DoctorModel? doctor;
  final bool isUpdate;

  const DoctorInfoScreen({Key? key, this.doctor, required this.isUpdate}) : super(key: key);

  @override
  State<DoctorInfoScreen> createState() => _DoctorInfoScreenState();
}

class _DoctorInfoScreenState extends State<DoctorInfoScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _faxController; // Local controller for visual UI fax field
  late TextEditingController _emailController;
  late TextEditingController _countryController;
  late TextEditingController _stateController;
  late TextEditingController _cityController;
  late TextEditingController _addressController;
  late TextEditingController _postcodeController;
  bool isLoading = false;
  bool isLoadingdelete = false;
  String? _pickedImagePath;
int? doctor_id;
String ?doctorurl;
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.doctor?.name ?? '');
    _phoneController = TextEditingController(text: widget.doctor?.phone ?? '');
    _faxController = TextEditingController(text: widget.doctor?.fax ?? ''); // UI Fax initialized empty
    _emailController = TextEditingController(text: widget.doctor?.email ?? '');
    _emailController = TextEditingController(text: widget.doctor?.email ?? '');
    _countryController = TextEditingController(text: widget.doctor?.country ?? '');
    _stateController = TextEditingController(text: widget.doctor?.state ?? '');
    _cityController = TextEditingController(text: widget.doctor?.city ?? '');
    _addressController = TextEditingController(text: widget.doctor?.address ?? '');
    _postcodeController = TextEditingController(text: widget.doctor?.postcode ?? '');
     doctor_id= widget.doctor?.doctor_id;
    doctorurl=widget.doctor?.doctorImage;
     print("doctor");
     print(widget.isUpdate);
     print(doctorurl);
    // _refillAlert = widget.doctor?.refillAlert ?? false;
    // _noncomplianceAlert = widget.doctor?.noncomplianceAlert ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _faxController.dispose();
    _emailController.dispose();
    _emailController.dispose();
    _countryController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _postcodeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: source);
      if (image != null) {
        setState(() {
          _pickedImagePath = image.path;
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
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
                  await _pickImage(ImageSource.gallery);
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
                  await _pickImage(ImageSource.camera);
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

  // void _save() {
  //   if (_formKey.currentState!.validate()) {
  //     final data = GuardianModel(
  //       name: _nameController.text.trim(),
  //       phone: _phoneController.text.trim(),
  //       refillAlert: _refillAlert,
  //       alertEmail: _alertEmailController.text.trim(),
  //       noncomplianceAlert: _noncomplianceAlert,
  //       email: _emailController.text.trim(),
  //       country: _countryController.text.trim(),
  //       state: _stateController.text.trim(),
  //       city: _cityController.text.trim(),
  //       address: _addressController.text.trim(),
  //       postcode: _postcodeController.text.trim(),
  //     );
  //     Navigator.pop(context, data);
  //   }
  // }

  // Future<void> _save() async {
  //
  //   if (_formKey.currentState!.validate()) {
  //     // showDialog(
  //     //   context: context,
  //     //   barrierDismissible: false,
  //     //   builder: (context) => const Center(
  //     //     child: CircularProgressIndicator(),
  //     //   ),
  //     // );
  //
  //     final data = DoctorModel(
  //       name: _nameController.text.trim(),
  //       phone: _phoneController.text.trim(),
  //       email: _emailController.text.trim(),
  //       country: _countryController.text.trim(),
  //       state: _stateController.text.trim(),
  //       city: _cityController.text.trim(),
  //       address: _addressController.text.trim(),
  //       postcode: _postcodeController.text.trim(),
  //       fax: _faxController.text.trim(),
  //     );
  //
  //     try {
  //       final SharedPreferences prefs = await SharedPreferences.getInstance();
  //       var userId = prefs.getString('user_id') ?? "";
  //       print("user_id:$userId");
  //       final Map<String, dynamic>? response = await DoctorController().saveDoctorInfo(
  //         userId,
  //         data,
  //         //isUpdate: widget.guardian != null || widget.isUpdate,
  //       );
  //       // Close progress indicator
  //       Navigator.pop(context);
  //
  //       if (response != null && (response['status'] == true || response['status'] == "true" || response['status'] == 1 || response['status'] == "1")) {
  //         final String message = response['message']?.toString() ?? "Doctor saved successfully";
  //         Fluttertoast.showToast(
  //           msg: message,
  //           backgroundColor: Colors.black,
  //           textColor: Colors.white,
  //         );
  //         Get.to(()=>DoctorScreen());
  //
  //       } else {
  //         final String message = response != null && response['message'] != null
  //             ? response['message'].toString()
  //             : "doctor is not saved";
  //         Fluttertoast.showToast(
  //           msg: message,
  //           backgroundColor: Colors.red,
  //           textColor: Colors.white,
  //         );
  //       }
  //     } catch (e) {
  //       // Close progress indicator
  //       //Navigator.pop(context);
  //       print("Error saving guardian info: $e");
  //       Fluttertoast.showToast(
  //         msg: "guardian",
  //         backgroundColor: Colors.blueGrey,
  //         textColor: Colors.white,
  //       );
  //     }
  //   }
  // }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });

      final data = DoctorModel(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        fax: _faxController.text.trim(),
        email: _emailController.text.trim(),
        country: _countryController.text.trim(),
        state: _stateController.text.trim(),
        city: _cityController.text.trim(),
        address: _addressController.text.trim(),
        postcode: _postcodeController.text.trim(),
        doctor_id: doctor_id,
      );


        // final Map<String, dynamic>? response =
        // await GuardianController().saveGuardianInfo(
        //   userId,
        //   data,
        //   guardianImage: _pickedImagePath,
        //   //isUpdate: widget.guardian != null || widget.isUpdate,
        //   //isUpdate: widget.guardian != null || widget.isUpdate,
        // );

       // final response = await  DoctorController().saveDoctorInfo(
      //     userId,
      //     data,
      //     doctorimage:_pickedImagePath,
      //   );
      //
      //   if (response["success"] == true) {
      //     final body = response["data"];
      //
      //     if (body["status"] == true ||
      //         body["status"] == 1 ||
      //         body["status"] == "1" ||
      //         body["status"] == "true") {
      //       Fluttertoast.showToast(
      //         msg: body["message"] ?? "Doctor saved successfully",
      //         backgroundColor: Colors.green,
      //         textColor: Colors.white,
      //       );
      //
      //       Get.to(() => DoctorScreen());
      //     } else {
      //       Fluttertoast.showToast(
      //         msg: body["message"] ?? "Doctor not saved",
      //         backgroundColor: Colors.red,
      //         textColor: Colors.white,
      //       );
      //     }
      //   } else {
      //     Fluttertoast.showToast(
      //       msg: response["message"] ?? "Something went wrong",
      //       backgroundColor: Colors.orange,
      //       textColor: Colors.white,
      //     );
      //
      //     print("Status Code : ${response["statusCode"]}");
      //   }
      // }
      try {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        var userId = prefs.getString('user_id') ?? "";

        print("user_id:$userId");

        final Map<String, dynamic>? response =
        await DoctorController().saveDoctorInfo(
          userId,
          data,
          doctorImage:_pickedImagePath,
          isUpdate: widget.isUpdate,
          //isUpdate: widget.guardian != null || widget.isUpdate,
        );
print("respomse of doctor:$response");
        if (response != null && response['status'] == "Success"
             ) {
          final String message =
              response['message']?.toString() ?? "Doctor saved successfully";

          Fluttertoast.showToast(
            msg: message,
            backgroundColor: Colors.black,
            textColor: Colors.white,
          );

          Get.to(() => DoctorScreen());
        } else {
          final String message = response != null &&
              response['message'] != null
              ? response['message'].toString()
              : "Doctor is not saved";

          Fluttertoast.showToast(
            msg: message,
            backgroundColor: Colors.red,
            textColor: Colors.white,
          );
        }
      }
      catch (e) {
        print("Error saving guardian info: $e");

        Fluttertoast.showToast(
          msg: "Doctor",
          backgroundColor: Colors.blueGrey,
          textColor: Colors.white,
        );
      } finally {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
      }
    }
  }
  Future<void> _deleteDoctor() async {
    if (doctor_id == null) {
      Fluttertoast.showToast(
        msg: "Doctor ID not found",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    setState(() {
      isLoadingdelete = true;
    });

    try {
      final result = await DoctorController().deleteDoctor(doctor_id!);

      if (result != null && result["status"] == "Success") {
        Fluttertoast.showToast(
          msg: result["message"] ?? "Doctor deleted successfully",
          backgroundColor: Colors.black,
          textColor: Colors.white,
        );

        Get.off(() => DoctorScreen());
      } else {
        Fluttertoast.showToast(
          msg: result?["message"] ?? "Delete failed",
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Something went wrong",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoadingdelete = false;
        });
      }
    }
  }

  Future<bool> _onWillPop() async {
    //Get.to(()=>DoctorScreen());
    Get.back();
    return true;
  }


  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth > 600;
    final themeColor = const Color(0xff275176);
    Size size = MediaQuery
        .of(context)
        .size;
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(
            AppText.doctor_info,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () {
              //Get.to(()=>DoctorScreen());
              Get.back();
            }

          ),
          backgroundColor: Colors.white,
          foregroundColor: themeColor,
          elevation: 0.5,
        ),
        // backgroundColor: const Color(0xFFEEF2F6), // Soft light bluish-grey
        // backgroundColor:Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              // Container(
              //   color: Colors.white,
              //   child:  AppHeader(
              //     title: AppText.doctor_info,
              //     onBackPressed: _onWillPop,
              //   ),
              // ),
              // Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
              // Form Content Area
              Expanded(
                child: SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isTablet ? 850 : double.infinity,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Column(
                            children: [
                              // 1. Dash Circle Profile Avatar Picker
                              const SizedBox(height: 16),
                              GestureDetector(
                                onTap: () => show_dialogue(),
                                child: Column(
                                  children: [
                                    SizedBox(
                                      width: 90,
                                      height: 90,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          CustomPaint(
                                            size: const Size(90, 90),
                                            painter: DashedCirclePainter(
                                              //color: const Color(0xFF8A99AD),
                                              color:  AppColors.d_appbar,
                                              strokeWidth: 2,
                                              dashes: 30,
                                            ),
                                          ),
                                          // Container(
                                          //   width: 76,
                                          //   height: 76,
                                          //   decoration: const BoxDecoration(
                                          //     shape: BoxShape.circle,
                                          //     //color: Colors.white,
                                          //   ),
                                          //   child: _pickedImagePath != null
                                          //       ? ClipOval(
                                          //     child: Image.file(
                                          //       File(_pickedImagePath!),
                                          //       width: 76,
                                          //       height: 76,
                                          //       fit: BoxFit.cover,
                                          //     ),
                                          //   )
                                          //       : Icon(
                                          //     Icons.person,
                                          //     color: AppColors.d_appbar,
                                          //     size: 32,
                                          //   ),
                                          // ),
                                          Container(
                                            width: 76,
                                            height: 76,
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                            ),
                                            child: ClipOval(
                                              child: _pickedImagePath != null
                                                  ? Image.file(
                                                File(_pickedImagePath!),
                                                width: 76,
                                                height: 76,
                                                fit: BoxFit.cover,
                                              )
                                                  : (doctorurl != null && doctorurl!.trim().isNotEmpty)
                                                  ? CachedNetworkImage(
                                                imageUrl: doctorurl!,
                                                width: 76,
                                                height: 76,
                                                fit: BoxFit.cover,
                                                placeholder: (context, url) => const Center(
                                                  child: SizedBox(
                                                    width: 20,
                                                    height: 20,
                                                    child: CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                                  ),
                                                ),
                                                errorWidget: (context, url, error) => Icon(
                                                  Icons.person,
                                                  color: AppColors.d_appbar,
                                                  size: 32,
                                                ),
                                              )
                                                  : Icon(
                                                Icons.person,
                                                color: AppColors.d_appbar,
                                                size: 32,
                                              ),
                                            ),
                                          ),
                                          // Container(
                                          //   width: 76,
                                          //   height: 76,
                                          //   decoration: const BoxDecoration(
                                          //     shape: BoxShape.circle,
                                          //   ),
                                          //   child: ClipOval(
                                          //     child: _pickedImagePath != null
                                          //         ? Image.file(
                                          //       File(_pickedImagePath!),
                                          //       width: 76,
                                          //       height: 76,
                                          //       fit: BoxFit.cover,
                                          //     )
                                          //         : (doctorurl != null && doctorurl!.trim().isNotEmpty)
                                          //         ? Image.network(
                                          //       doctorurl!,
                                          //       width: 76,
                                          //       height: 76,
                                          //       fit: BoxFit.cover,
                                          //       errorBuilder: (context, error, stackTrace) {
                                          //         return Icon(
                                          //           Icons.person,
                                          //           color: AppColors.d_appbar,
                                          //           size: 32,
                                          //         );
                                          //       },
                                          //       loadingBuilder: (context, child, progress) {
                                          //         if (progress == null) return child;
                                          //         return const Center(
                                          //           child: CircularProgressIndicator(strokeWidth: 2),
                                          //         );
                                          //       },
                                          //     )
                                          //         : Icon(
                                          //       Icons.person,
                                          //       color: AppColors.d_appbar,
                                          //       size: 32,
                                          //     ),
                                          //   ),
                                          // ),
                                          Positioned(
                                            bottom: 2,
                                            right: 2,
                                            child: Container(
                                              width: 22,
                                              height: 22,
                                              decoration: const BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.white
                                              ),
                                              child:  Icon(
                                                Icons.add,
                                                color: AppColors.d_appbar,
                                                size: 14,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      AppText.add_photo,
                                      style: Apptextstyle.s14w500cothers,
                                      // style: TextStyle(
                                      //   fontSize: 13,
                                      //   color: Color(0xFF8A99AD),
                                      //   fontWeight: FontWeight.w500,
                                      // ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                              Card(
                                color: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "General Information",
                                          style: Apptextstyle.s14wbcothers1
                                        // style: TextStyle(
                                        //   fontSize: 16,
                                        //   fontWeight: FontWeight.bold,
                                        //   color: AppColors.d_appbar,
                                        // ),
                                      ),
                                      const SizedBox(height: 12),
                                      MedsFormField(
                                        label: 'Name',
                                        hintText: 'John Doe',
                                        controller: _nameController,
                                      ),
                                      MedsFormField(
                                        label: 'Phone Number',
                                        hintText: 'Eg: (021) 111-1111',
                                        controller: _phoneController,
                                        keyboardType: TextInputType.phone,
                                      ),
                                      MedsFormField(
                                        label: 'Fax',
                                        hintText: 'Eg: (021) 111-1111',
                                        controller: _faxController,
                                        keyboardType: TextInputType.phone,
                                        isRequired: false, // Optional UI-only field
                                        validator: (value) {
                                          if (value == null || value
                                              .trim()
                                              .isEmpty) {
                                            return 'Fax number is required';
                                          }
                                        }
                                      ),
                                      MedsFormField(
                                        label: 'Email',
                                        hintText: 'Eg: doctor@clinic.com',
                                        controller: _emailController,
                                        keyboardType: TextInputType.emailAddress,
                                        validator: (value) {
                                          if (value == null || value.trim().isEmpty) {
                                            return 'Please enter an email address';
                                          }

                                          if (!RegExp(
                                            r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
                                          ).hasMatch(value.trim())) {
                                            return 'Please enter a valid email address';
                                          }

                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 16),
                              // 4. ADDRESS CARD
                              Card(
                                color: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side:  BorderSide(color: Color(0xFFE2E8F0)),
                                ),
                                child: Padding(
                                  padding:  EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                       Text(
                                        "Location Details",
                                           style: Apptextstyle.s14wbcothers1
                                        // style: TextStyle(
                                        //   fontSize: 16,
                                        //   fontWeight: FontWeight.bold,
                                        //   color: AppColors.d_appbar,
                                        // ),
                                      ),
                                       SizedBox(height: 12),
                                      MedsFormField(
                                        label: 'Country',
                                        hintText: 'Eg: Canada',
                                        controller: _cityController,
                                      ),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: MedsFormField(
                                              label: 'State/Province',
                                              hintText: 'Eg: BC',
                                              controller: _countryController,
                                              padding: const EdgeInsets.only(left: 16.0, right: 8.0, top: 8.0, bottom: 8.0),
                                            ),
                                          ),
                                          Expanded(
                                            child: MedsFormField(
                                              label: 'City',
                                              hintText: 'Eg: Vancouver',
                                              controller: _stateController,
                                              padding: const EdgeInsets.only(left: 8.0, right: 16.0, top: 8.0, bottom: 8.0),
                                            ),
                                          ),
                                        ],
                                      ),
                                      MedsFormField(
                                        label: 'Address',
                                        hintText: 'Eg: 453 W 12th Ave',
                                        controller: _addressController,
                                      ),
                                      MedsFormField(
                                        label: 'Postcode',
                                        hintText: '200030',
                                        controller: _postcodeController,
                                        keyboardType: TextInputType.number,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),

                              // 5. Reusable save button
                              isLoading == true ?
                              Center(child: Image.asset(
                                Appimages.applogo,
                                height: size.height * 0.07,
                                fit: BoxFit.contain,
                              ),)
                              // Center(
                              //   child: CircularProgressIndicator(color: AppColors.d_appbar,),
                              // )
                                  :MedsSaveButton(

                                text: "Save",
                                onPressed: _save,
                              ),
                               SizedBox(height: 24),

                              // widget.isUpdate ==true?
                              // SizedBox(
                              //   width: double.infinity,
                              //
                              //   child: OutlinedButton.icon(
                              //     onPressed:() async {
                              //       _deleteDoctor();
                              //       // final result = await DoctorController()
                              //       //     .deleteDoctor(doctor_id!);
                              //       // // int.parse(doctor.doctor_id as String)
                              //       // if (result != null && result["status"] == "Success") {
                              //       //   Fluttertoast.showToast(
                              //       //     msg:result["message"],
                              //       //     backgroundColor: Colors.black,
                              //       //     textColor: Colors.white,
                              //       //   );
                              //       //
                              //       //   Get.to(() => DoctorScreen());
                              //       // } else {
                              //       //   Fluttertoast.showToast(
                              //       //     msg:result?["message"] ?? "Delete failed",
                              //       //     backgroundColor: Colors.red,
                              //       //     textColor: Colors.white,
                              //       //   );
                              //       //
                              //       // }
                              //     },
                              //     icon: const Icon(
                              //       Icons.delete_outline,
                              //       color: Colors.red,
                              //     ),
                              //     label: const Text(
                              //       "Delete Doctor",
                              //       style: TextStyle(color: Colors.red),
                              //     ),
                              //     style: OutlinedButton.styleFrom(
                              //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              //       side: const BorderSide(color: Colors.red),
                              //       padding: const EdgeInsets.symmetric(vertical: 14),
                              //     ),
                              //   ),
                              // ):SizedBox(),

                              widget.isUpdate == true
                                  ? isLoadingdelete
                                  ?Center(child: Image.asset(
                                Appimages.applogo,
                                height: size.height * 0.07,
                                fit: BoxFit.contain,
                              ),)
                              // Center(
                              //   child: CircularProgressIndicator(
                              //     color: AppColors.d_appbar,
                              //   ),
                              // )
                                  : SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: _deleteDoctor,
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  label: const Text(
                                    "Delete Doctor",
                                    style: TextStyle(color: Colors.red),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    side: const BorderSide(color: Colors.red),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                  ),
                                ),
                              )
                                  : const SizedBox(),
                              widget.isUpdate ==true?SizedBox(height: 24):SizedBox(),
                            ],
                          ),
                        ),
                      ),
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
}
