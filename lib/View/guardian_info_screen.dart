import 'dart:io';
import 'package:azpire_new/View/guardian_screen.dart';
import 'package:azpire_new/utils/apptext.dart';
import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:azpire_new/widgets/appheader.dart';
import 'package:azpire_new/widgets/dash_circle.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:azpire_new/Model/meds_models.dart';
import 'package:azpire_new/widgets/meds_form_field.dart';
import 'package:azpire_new/widgets/meds_alert_toggle.dart';
import 'package:azpire_new/widgets/meds_save_button.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:azpire_new/Controller/guardian_controller.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../utils/appimages.dart';



class GuardianInfoScreen extends StatefulWidget {
  final GuardianModel? guardian;
  final bool isUpdate;

  const GuardianInfoScreen({Key? key, this.guardian, this.isUpdate = false}) : super(key: key);

  @override
  State<GuardianInfoScreen> createState() => _GuardianInfoScreenState();
}

class _GuardianInfoScreenState extends State<GuardianInfoScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  //late TextEditingController _faxController; // Local controller for visual UI fax field
  late TextEditingController _alertEmailController;
  late TextEditingController _emailController;
  late TextEditingController _countryController;
  late TextEditingController _stateController;
  late TextEditingController _cityController;
  late TextEditingController _addressController;
  late TextEditingController _postcodeController;

  bool _refillAlert = false;
  bool _noncomplianceAlert = false;
  String? _pickedImagePath;
  bool isLoading = false;
  int? guardian_id;
  String ?guardianurl;
  bool isLoadingdelete =false;
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.guardian?.name ?? '');
    _phoneController = TextEditingController(text: widget.guardian?.phone ?? '');
   // _faxController = TextEditingController(text: ''); // UI Fax initialized empty
    _alertEmailController = TextEditingController(text: widget.guardian?.alertEmail ?? '');
    _emailController = TextEditingController(text: widget.guardian?.email ?? '');
    _countryController = TextEditingController(text: widget.guardian?.country ?? '');
    _stateController = TextEditingController(text: widget.guardian?.state ?? '');
    _cityController = TextEditingController(text: widget.guardian?.city ?? '');
    _addressController = TextEditingController(text: widget.guardian?.address ?? '');
    _postcodeController = TextEditingController(text: widget.guardian?.postcode ?? '');

    _refillAlert = widget.guardian?.refillAlert ?? false;
    _noncomplianceAlert = widget.guardian?.noncomplianceAlert ?? false;
    guardian_id= widget.guardian?.guardian_id;
    guardianurl=widget.guardian?.guardianImage;
    print("guardian");
    print(widget.isUpdate);
    print(guardianurl);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    //_faxController.dispose();
    _alertEmailController.dispose();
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
  Future<void> _deleteGuardian() async {


    setState(() {
      isLoadingdelete = true;
    });

    try {
      final result = await GuardianController().deleteGuardian(guardian_id!);

      if (result != null && result["status"] == "Success") {
        print("Guardian deleted successfully");
        Fluttertoast.showToast(
          msg:result["message"],
          backgroundColor: Colors.black,
          textColor: Colors.white,
        );

        Get.to(() => GuardianScreen());
      } else {
        Fluttertoast.showToast(
          msg:result?["message"],
          backgroundColor: Colors.black,
          textColor: Colors.white,
        );
        print(result?["message"] ?? "Delete failed");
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



  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });

      final data = GuardianModel(
        guardian_id:guardian_id,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        refillAlert: _refillAlert,
        alertEmail: _alertEmailController.text.trim(),
        noncomplianceAlert: _noncomplianceAlert,
        email: _emailController.text.trim(),
        country: _countryController.text.trim(),
        state: _stateController.text.trim(),
        city: _cityController.text.trim(),
        address: _addressController.text.trim(),
        postcode: _postcodeController.text.trim(),
      );

      try {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        var userId = prefs.getString('user_id') ?? "";

        print("user_id:$userId");

        final Map<String, dynamic>? response =
        await GuardianController().saveGuardianInfo(
          userId,
          data,
          guardianImage: _pickedImagePath,
          isUpdate: widget.isUpdate,
          //isUpdate: widget.guardian != null || widget.isUpdate,
          //isUpdate: widget.guardian != null || widget.isUpdate,
        );

        if (response != null &&response['status'] == "Success"
           ) {
          final String message =
              response['message']?.toString() ?? "Guardian saved successfully";

          Fluttertoast.showToast(
            msg: message,
            backgroundColor: Colors.black,
            textColor: Colors.white,
          );

          Get.to(() => GuardianScreen());
        } else {
          final String message = response != null &&
              response['message'] != null
              ? response['message'].toString()
              : "Guardian is not saved";

          Fluttertoast.showToast(
            msg: message,
            backgroundColor: Colors.red,
            textColor: Colors.white,
          );
        }
      } catch (e) {
        print("Error saving guardian info: $e");

        Fluttertoast.showToast(
          msg: "Guardian",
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

  Future<bool> _onWillPop() async {
    //Get.to(()=>GuardianScreen());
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
        //backgroundColor: const Color(0xFFEEF2F6),
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(
            AppText.guardian_info,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: (){
              //Get.to(()=>GuardianScreen());
              Get.back();
            }
          ),
          backgroundColor: Colors.white,
          foregroundColor: themeColor,
          elevation: 0.5,
        ),
        //backgroundColor: const Color(0xFFEEF2F6), // Soft light bluish-grey
        body: SafeArea(
          child: Column(
            children: [
              // Container(
              //   color: Colors.white,
              //   child:  AppHeader(
              //     title: AppText.guardian_info,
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
                                              color:  AppColors.d_appbar,
                                              strokeWidth: 2,
                                              dashes: 30,
                                            ),
                                          ),
                                          Container(
                                            width: 76,
                                            height: 76,
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              //color: Colors.white,
                                            ),
                                            child: _pickedImagePath != null
                                                ? ClipOval(
                                              child: Image.file(
                                                File(_pickedImagePath!),
                                                width: 76,
                                                height: 76,
                                                fit: BoxFit.cover,
                                              ),
                                            )
                                                : (widget.guardian?.guardianImage != null &&
                                                widget.guardian!.guardianImage!.isNotEmpty)
                                                ? ClipOval(
                                              child: CachedNetworkImage(
                                                imageUrl: widget.guardian!.guardianImage!,
                                                width: 76,
                                                height: 76,
                                                fit: BoxFit.cover,
                                                placeholder: (context, url) => const Center(
                                                  child: SizedBox(
                                                    width: 20,
                                                    height: 20,
                                                    child: CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: AppColors.d_appbar,
                                                    ),
                                                  ),
                                                ),
                                                errorWidget: (context, url, error) => Icon(
                                                  Icons.error,
                                                  color: AppColors.d_appbar,
                                                  size: 32,
                                                ),
                                              ),
                                            )
                                                : Icon(
                                              Icons.person_add_sharp,
                                              color: AppColors.d_appbar,
                                              size: 32,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                     SizedBox(height: 8),
                                     Text(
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
                                       Text(
                                        "Contact Information",
                                        style: Apptextstyle.s14wbcothers1,
                                        // style: TextStyle(
                                        //   fontSize: 14,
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
                                      // MedsFormField(
                                      //   label: 'Fax',
                                      //   hintText: 'Eg: (021) 111-1111',
                                      //   controller: _faxController,
                                      //   keyboardType: TextInputType.phone,
                                      //   isRequired: false, // Optional UI-only field
                                      // ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              // 3. ALERT SETTINGS CARD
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
                                        "Alert Settings",
                                        style: Apptextstyle.s14wbcothers1,
                                        // style: TextStyle(
                                        //   fontSize: 16,
                                        //   fontWeight: FontWeight.bold,
                                        //   color: AppColors.d_appbar,
                                        // ),
                                      ),
                                      const SizedBox(height: 12),
                                      MedsAlertToggle(
                                        title: 'Medication Refill alert',
                                        initialValue: _refillAlert,
                                        onChanged: (value) {
                                          setState(() {
                                            _refillAlert = value;
                                          });
                                        },
                                      ),
                                      if (_refillAlert)
                                        MedsFormField(
                                          label: '',
                                          hintText: 'Eg: guardian@email.com',
                                          controller: _alertEmailController,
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
                                      const Divider(color: Color(0xFFE2E8F0), thickness: 1),
                                      MedsAlertToggle(
                                        title: 'Medication noncompliance alert',
                                        initialValue: _noncomplianceAlert,
                                        onChanged: (value) {
                                          setState(() {
                                            _noncomplianceAlert = value;
                                          });
                                        },
                                      ),
                                      if (_noncomplianceAlert)
                                        MedsFormField(
                                          label: '',
                                          hintText: 'Eg: guardian@email.com',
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
                                      // Info Warning text
                                      Container(
                                        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                                        padding: const EdgeInsets.all(12.0),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEAEFF5),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Text(
                                          "When the wearer is out of medication compliance for more than 24 hours, the system will send an alert email to the guardian. Additionally, when the remaining medicine inventory is less than the required number of doses, the system will also send an alert email.",
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF505970),
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // 4. ADDRESS CARD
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
                                        "Location Details",
                                        style: Apptextstyle.s14wbcothers1,
                                        // style: TextStyle(
                                        //   fontSize: 16,
                                        //   fontWeight: FontWeight.bold,
                                        //   color: AppColors.d_appbar,
                                        // ),
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: MedsFormField(
                                              label: 'Country',
                                              hintText: 'Eg: Canada',
                                              controller: _countryController,
                                              padding: const EdgeInsets.only(left: 16.0, right: 8.0, top: 8.0, bottom: 8.0),
                                            ),
                                          ),
                                          Expanded(
                                            child: MedsFormField(
                                              label: 'State/Province',
                                              hintText: 'Eg: BC',
                                              controller: _stateController,
                                              padding: const EdgeInsets.only(left: 8.0, right: 16.0, top: 8.0, bottom: 8.0),
                                            ),
                                          ),
                                        ],
                                      ),
                                      MedsFormField(
                                        label: 'City',
                                        hintText: 'Eg: Vancouver',
                                        controller: _cityController,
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
                               SizedBox(height: 24),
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
                                  : MedsSaveButton(
                                text: "Save",
                                onPressed: _save,
                              ),
                               //SizedBox(height: 24),
                              SizedBox(height: 24),
                              widget.isUpdate == true
                                  ? isLoadingdelete
                                  ? Center(child: Image.asset(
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
                                  onPressed:   _deleteGuardian,
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  label: const Text(
                                    "Delete Guardian",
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
                              // widget.isUpdate ==true?
                              // SizedBox(
                              //   width: double.infinity,
                              //
                              //   child: OutlinedButton.icon(
                              //     onPressed:() async {
                              //       _deleteGuardian();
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
                              //       "Delete Guardian",
                              //       style: TextStyle(color: Colors.red),
                              //     ),
                              //     style: OutlinedButton.styleFrom(
                              //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              //       side: const BorderSide(color: Colors.red),
                              //       padding: const EdgeInsets.symmetric(vertical: 14),
                              //     ),
                              //   ),
                              // ):SizedBox(),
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
