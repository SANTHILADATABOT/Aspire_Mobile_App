import 'dart:io';
import 'package:azpire_new/Controller/pharmacy_controller.dart';
import 'package:azpire_new/View/pharmacy_screen.dart';
import 'package:azpire_new/utils/appimages.dart';
import 'package:azpire_new/utils/apptext.dart';
import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:azpire_new/widgets/add_guardian_button.dart';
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

class PharmacyInfoScreen extends StatefulWidget {
  final PharmacyModel? pharmacy;
  final bool isUpdate;
  const PharmacyInfoScreen({Key? key, this.pharmacy, required this.isUpdate})
      : super(key: key);

  @override
  State<PharmacyInfoScreen> createState() => _PharmacyInfoScreenState();
}

class _PharmacyInfoScreenState extends State<PharmacyInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  List<PharmacistModel> pharmacists = [];
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController
      _faxController; // Local controller for visual UI fax field
  late TextEditingController _alertEmailController;
  late TextEditingController _emailController;
  late TextEditingController _countryController;
  late TextEditingController _stateController;
  late TextEditingController _cityController;
  late TextEditingController _addressController;
  late TextEditingController _postcodeController;

  late TextEditingController _pharmacistNameController;
  late TextEditingController _pharmacistIdController;

  bool _refillAlert = false;
  bool _noncomplianceAlert = false;
  String? _pickedImagePath;
  bool isLoading = false;
  var pharmacy_id;
  bool isSavingPharmacist = false;
  bool isdeletepharmacy = false;

  bool isLoadingPharmacists = false;
  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.pharmacy?.pharmacyName ?? '');
    _phoneController =
        TextEditingController(text: widget.pharmacy?.phone ?? '');
    _faxController = TextEditingController(
        text: widget.pharmacy?.fax ?? ""); // UI Fax initialized empty
    _alertEmailController =
        TextEditingController(text: widget.pharmacy?.alertEmail ?? '');
    _emailController =
        TextEditingController(text: widget.pharmacy?.email ?? '');
    _countryController =
        TextEditingController(text: widget.pharmacy?.country ?? '');
    _stateController =
        TextEditingController(text: widget.pharmacy?.state ?? '');
    _cityController = TextEditingController(text: widget.pharmacy?.city ?? '');
    _addressController =
        TextEditingController(text: widget.pharmacy?.address ?? '');
    _postcodeController =
        TextEditingController(text: widget.pharmacy?.postcode ?? '');
    pharmacy_id = widget.pharmacy?.pharmacy_id ?? "";
    _pharmacistNameController = TextEditingController();
    _pharmacistIdController = TextEditingController();

    _refillAlert = widget.pharmacy?.refillAlert ?? false;
    _noncomplianceAlert = widget.pharmacy?.noncomplianceAlert ?? false;
    if (widget.isUpdate) {
      loadPharmacists();
    }
  }



  Future<void> loadPharmacists() async {
    if (pharmacy_id.toString().isEmpty) return;

    setState(() {
      isLoadingPharmacists = true;
    });

    try {
      pharmacists = await PharmacyController().getPharmacists(
        pharmacy_id.toString(),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoadingPharmacists = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _faxController.dispose();
    _alertEmailController.dispose();
    _emailController.dispose();
    _countryController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _postcodeController.dispose();
    _pharmacistNameController.dispose();
    _pharmacistIdController.dispose();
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



  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });

      final data = PharmacyModel(
        pharmacyName: _nameController.text.trim(),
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
        fax: _faxController.text.trim(),
        pharmacy_image: '',
        pharmacy_id: widget.isUpdate ? pharmacy_id.toString() : "",
      );

      try {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        var userId = prefs.getString('user_id') ?? "";

        print("user_id:$userId");

        // final Map<String, dynamic>? response =
        // await PharmacyController().savePharmacyInfo(
        //   userId,
        //   data,
        //   // guardianImage: _pickedImagePath,
        //   // isUpdate: widget.guardian != null || widget.isUpdate,
        //   //isUpdate: widget.guardian != null || widget.isUpdate,
        // );
        final response = await PharmacyController().savePharmacyInfo(
          userId,
          data,
          imagePath: _pickedImagePath,
          pharmacistList: widget.isUpdate ? null : pharmacists,
        );
        if (response != null && (response['status'] == "Success")) {
          // final String message =
          //     response['message'].toString();
          print("save_pharmacy$response");
          final String message =
              response['message']?.toString() ?? "Pharmacy saved successfully";

          Fluttertoast.showToast(
            msg: message,
            backgroundColor: Colors.black,
            textColor: Colors.white,
          );

          Get.to(() => PharmacyScreen());
        } else {
          final String message = response != null && response['message'] != null
              ? response['message'].toString()
              : "Pharmacy is not saved";
          //final String message = response?['message']?.toString() ?? "";

          Fluttertoast.showToast(
            msg: message,
            backgroundColor: Colors.red,
            textColor: Colors.white,
          );
        }
      } catch (e) {
        print("Error saving pharmacy info: $e");

        Fluttertoast.showToast(
          msg: "Pharmacy",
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
    //Get.to(() => PharmacyScreen());
    Get.back();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = const Color(0xff275176);
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth > 600;
    Size size = MediaQuery
        .of(context)
        .size;
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(
            AppText.pharmacy_info,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () => Get.back(),
          ),
          backgroundColor: Colors.white,
          foregroundColor: themeColor,
          elevation: 0.5,
        ),
        body: SafeArea(
          child: isdeletepharmacy ? Center(child: CircularProgressIndicator()): Column(
            children: [
              // Container(
              //   color: Colors.white,
              //   child:  AppHeader(
              //     title: AppText.pharmacy_info,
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
                                              color: AppColors.d_appbar,
                                              strokeWidth: 2,
                                              dashes: 30,
                                            ),
                                          ),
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
                                                  : widget.pharmacy != null &&
                                                          widget
                                                              .pharmacy!
                                                              .pharmacy_image
                                                              .isNotEmpty
                                                      ? CachedNetworkImage(
                                                          imageUrl: widget
                                                              .pharmacy!
                                                              .pharmacy_image,
                                                          width: 76,
                                                          height: 76,
                                                          fit: BoxFit.cover,
                                                          placeholder:
                                                              (context, url) =>
                                                                  const Center(
                                                            child:
                                                                CircularProgressIndicator(),
                                                          ),
                                                          errorWidget: (context,
                                                                  url, error) =>
                                                              const Icon(
                                                            Icons
                                                                .local_pharmacy,
                                                            color: AppColors
                                                                .d_appbar,
                                                            size: 32,
                                                          ),
                                                        )
                                                      : const Icon(
                                                          Icons.local_pharmacy,
                                                          color: AppColors
                                                              .d_appbar,
                                                          size: 32,
                                                        ),
                                            ),
                                          ),
                                          Positioned(
                                            bottom: 2,
                                            right: 2,
                                            child: Container(
                                              width: 22,
                                              height: 22,
                                              decoration: const BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.white,
                                              ),
                                              child: const Icon(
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
                                  side: BorderSide(color: Color(0xFFE2E8F0)),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text("General Details",
                                          style: Apptextstyle.s14wbcothers1),
                                      SizedBox(height: 12),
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
                                        isRequired:
                                            false, // Optional UI-only field
                                          validator: (value) {
                                            if (value == null || value
                                                .trim()
                                                .isEmpty) {
                                              return 'Fax number is required';
                                            }
                                          }
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 16),
                              // 3. ALERT SETTINGS CARD
                              Card(
                                color: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(color: Color(0xFFE2E8F0)),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text("Alert Settings",
                                          style: Apptextstyle.s14wbcothers1),
                                      SizedBox(height: 12),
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
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          validator: (value) {
                                            if (value == null ||
                                                value.trim().isEmpty) {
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
                                      const Divider(
                                          color: Color(0xFFE2E8F0),
                                          thickness: 1),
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
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          validator: (value) {
                                            if (value == null ||
                                                value.trim().isEmpty) {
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
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 16.0, vertical: 8.0),
                                        padding: const EdgeInsets.all(12.0),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEAEFF5),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: const Text(
                                          "When the wearer is out of medication compliance for more than 24 hours, the system will send an alert email to the pharmacy. Additionally, when the remaining medicine inventory is less than the required number of doses, the system will also send an alert pharmacy.",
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
                              SizedBox(height: 16),
                              // 4. ADDRESS CARD
                              Card(
                                color: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(color: Color(0xFFE2E8F0)),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text("Location Details",
                                          style: Apptextstyle.s14wbcothers1),
                                      SizedBox(height: 12),
                                      MedsFormField(
                                        label: 'Country',
                                        hintText: 'Eg: Canada',
                                        controller: _countryController,
                                      ),
                                      MedsFormField(
                                        label: 'State/Province',
                                        hintText: 'Eg: BC',
                                        controller: _stateController,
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
                              SizedBox(height: 12),
                              isLoadingPharmacists
                                  ? const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 20),
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          color: AppColors.d_appbar,
                                        ),
                                      ),
                                    )
                                  : Card(
                                color: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(color: Color(0xFFE2E8F0)),
                                ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text("Pharmacist",
                                              style: Apptextstyle.s14wbcothers1),
                                          SizedBox(height: 12),
                                          ListView.builder(
                                              shrinkWrap: true,
                                              physics: NeverScrollableScrollPhysics(),
                                              itemCount: pharmacists.length,
                                              itemBuilder: (context, index) {
                                                final pharmacist = pharmacists[index];

                                                return Card(
                                                  color: Colors.white,
                                                  elevation: 0,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(16),
                                                    side: BorderSide(color: Color(0xFFE2E8F0)),
                                                  ),
                                                  child: ListTile(
                                                    title: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          "Pharmacist Name",style: Apptextstyle.s14wbcothers,
                                                        ),Text(
                                                          pharmacist.pharmacistName, style: Apptextstyle.s14wncBlack,
                                                        ),
                                                      ],
                                                    ),
                                                    subtitle: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          "ID No.",style: Apptextstyle.s14wbcothers,
                                                        ),Text(
                                                          pharmacist.pharmacistIdNo, style: Apptextstyle.s14wncBlack
                                                        ),
                                                      ],
                                                    ),
                                                    trailing: IconButton(
                                                      icon: Image(image: AssetImage("assets/gif/bin_icon.png"),color: Colors.red,
                                                        height: 15,width: 15,),
                                                      onPressed: () async {
                                                        if (!widget.isUpdate) {
                                                          setState(() {
                                                            pharmacists.removeAt(index);
                                                          });
                                                        } else {
                                                          bool success =
                                                              await PharmacyController()
                                                                  .deletePharmacist(
                                                            pharmacist.pharmacistId,
                                                          );

                                                          if (success) {
                                                            loadPharmacists();
                                                          }
                                                        }
                                                      },
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                              const SizedBox(height: 12),
                              AddGuardianButton(
                                onPressed: () {
                                  _pharmacistNameController.clear();
                                  _pharmacistIdController.clear();
                                  _showPharmacistDialog(context);
                                },
                                icon: Icons.person_add_alt_1_outlined,
                                color: AppColors.d_appbar,
                                text: AppText.addnew_pharmacist,
                                isPharmacist: true,
                              ),
                              // SizedBox(height: 12),

                              // 5. Reusable save button
                              isLoading == true
                                  ? Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Center(child: Image.asset(
                                      Appimages.applogo,
                                      height: size.height * 0.07,
                                      fit: BoxFit.contain,
                                    ),)
                                  )
                                  : MedsSaveButton(
                                      text: widget.isUpdate ? "Update" : "Save",
                                      onPressed: _save,
                                    ),
                              // SizedBox(height: 12),
                              if (widget.isUpdate) ...[
                                // const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    onPressed: _deletePharmacy,
                                    icon: Image(image: AssetImage("assets/gif/bin_icon.png"),color: Colors.red,
                                    height: 15,width: 15,),
                                    label: const Text(
                                      "Delete Pharmacy",
                                      style: TextStyle(color: Colors.red),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                      side: const BorderSide(color: Colors.red),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 14),
                                    ),
                                  ),
                                ),
                              ],
                              SizedBox(height: 24),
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

  void _showPharmacistDialog(BuildContext context) {
    Size size = MediaQuery
        .of(context)
        .size;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.0),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Pharmacist Details",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.d_appbar,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Pharmacist Name",
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF505970),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _pharmacistNameController,
                    decoration: InputDecoration(
                      hintText: 'Please fill in Name',
                      hintStyle: const TextStyle(
                          color: Color(0xFFCCCCCC), fontSize: 14),
                      prefixIcon: const Icon(Icons.person_outline,
                          color: Color(0xFF8A99AD)),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0), width: 1),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0), width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: Color(0xFF0F3661), width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "ID No.",
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF505970),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _pharmacistIdController,
                    decoration: InputDecoration(
                      hintText: 'Please fill in ID No.',
                      hintStyle: const TextStyle(
                          color: Color(0xFFCCCCCC), fontSize: 14),
                      prefixIcon: const Icon(Icons.badge_outlined,
                          color: Color(0xFF8A99AD)),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0), width: 1),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0), width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: Color(0xFF0F3661), width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.d_appbar,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: isSavingPharmacist
                          ? null
                          : () async {
                        if (_pharmacistNameController.text
                            .trim()
                            .isEmpty ||
                            _pharmacistIdController.text.trim().isEmpty) {
                          Fluttertoast.showToast(
                            msg: "Please fill all fields",
                          );
                          return;
                        }

                        if (!widget.isUpdate) {
                          setState(() {
                            pharmacists.add(
                              PharmacistModel(
                                pharmacistId: "",
                                pharmacyId: "",
                                pharmacistName:
                                _pharmacistNameController.text.trim(),
                                pharmacistIdNo:
                                _pharmacistIdController.text.trim(),
                              ),
                            );
                          });
                          _pharmacistNameController.clear();
                          _pharmacistIdController.clear();
                          Navigator.pop(dialogContext);
                          return;
                        }

                        setState(() {
                          isSavingPharmacist = true;
                        });
                        print("pharmacy_id: ${pharmacy_id.toString()}");
                        print(
                            "pharmacy_id: ${_pharmacistNameController.text}");
                        print(
                            "pharmacy_id: ${_pharmacistIdController.text.trim()}");

                        try {
                          final response =
                          await PharmacyController().savePharmacist(
                            PharmacistModel(
                              pharmacistId: "",
                              pharmacyId: pharmacy_id.toString(),
                              pharmacistName:
                              _pharmacistNameController.text.trim(),
                              pharmacistIdNo:
                              _pharmacistIdController.text.trim(),
                            ),
                          );

                          print("response: $response");

                          if (response != null &&
                              response["status"] == true) {
                            Fluttertoast.showToast(
                              msg: response["message"] ??
                                  "Pharmacist added successfully",
                            );

                            Navigator.pop(dialogContext);

                            _pharmacistNameController.clear();
                            _pharmacistIdController.clear();

                            await loadPharmacists();
                          } else {
                            Fluttertoast.showToast(
                              msg: response?["message"] ??
                                  "Failed to add pharmacist",
                            );
                          }
                        } catch (e) {
                          Fluttertoast.showToast(
                            msg: e.toString(),
                          );
                        } finally {
                          if (mounted) {
                            setState(() {
                              isSavingPharmacist = false;
                            });
                          }
                        }
                      },
                      icon: const Icon(Icons.save_outlined, size: 20),
                      label: isSavingPharmacist == true
                          ?  Center(child: Image.asset(
                        Appimages.applogo,
                        height: size.height * 0.07,
                        fit: BoxFit.contain,
                      ),)
                      // ? const SizedBox(
                      //     width: 22,
                      //     height: 22,
                      //     child: CircularProgressIndicator(
                      //       strokeWidth: 2,
                      //       color: Colors.white,
                      //     ),
                      //   )
                          : const Text(
                        "Save Pharmacist",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      //backgroundColor: AppColors.d_appbar,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    //icon: const Icon(Icons.save_outlined, size: 20),
                    label: Text(
                      "Cancel",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  // TextButton(
                  //   onPressed: () {
                  //     Navigator.pop(dialogContext);
                  //   },
                  //   child: Text(
                  //     "Cancel",
                  //     style: TextStyle(
                  //       color: Colors.grey[600],
                  //       fontSize: 16,
                  //       fontWeight: FontWeight.w500,
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _deletePharmacy() async {
    try {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Delete Pharmacy"),
          content: const Text(
            "Are you sure you want to delete this pharmacy?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                "Delete",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      );

      if (confirm != true) return;

      setState(() {
        isdeletepharmacy = true;
      });

      final success =
      await PharmacyController().deletePharmacy(pharmacy_id.toString());

      setState(() {
        isdeletepharmacy = false;
      });

      if (success) {
        Fluttertoast.showToast(msg: "Pharmacy deleted successfully");

        Get.off(() => const PharmacyScreen());
      } else {
        Fluttertoast.showToast(msg: "Failed to delete pharmacy");
      }
    }catch (e){
      print("Error deleting pharmacy: $e");
    }finally{
      setState(() {
        isdeletepharmacy = false;
      });

    }

  }
}
