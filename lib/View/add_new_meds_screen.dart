import 'dart:convert';
import 'dart:io';
import 'package:azpire_new/Controller/doctor_controller.dart';
import 'package:azpire_new/Controller/pharmacy_controller.dart';
import 'package:azpire_new/Model/meds_models.dart';
import 'package:azpire_new/View/nudges_screen.dart';
import 'package:azpire_new/local_storage/local_storage.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/utils/appimages.dart';
import 'package:azpire_new/utils/apptext.dart';
import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:azpire_new/widgets/appheader.dart';
import 'package:azpire_new/widgets/dash_circle.dart';
import 'package:azpire_new/widgets/meds_dropdown_field.dart';
import 'package:azpire_new/widgets/meds_form_field.dart';
import 'package:azpire_new/widgets/meds_save_button.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Controller/medicine_controller.dart';
import '../Controller/medicine_dropdown_controller.dart';
import '../Model/medicine_dropdown.dart';
import '../Model/medicine_model.dart';

//import'package:azpire_new/View/meds_alarm_screen.dart';
import 'package:azpire_new/widgets/dash_circle.dart' as dash;
import 'package:azpire_new/View/meds_alarm_screen.dart' as alarm;

import 'Medicineview.dart';
class AddNewMedsScreen extends StatefulWidget {
  bool isUpdate;
  int ?id;
  String alarmgroupid;
  AddNewMedsScreen({Key? key, required this.isUpdate,  this.id, required this.alarmgroupid}) : super(key: key);

  @override
  State<AddNewMedsScreen> createState() => _AddNewMedsScreenState();
}

class _AddNewMedsScreenState extends State<AddNewMedsScreen> {
  final _formKey = GlobalKey<FormState>();

  // Text Controllers
  late TextEditingController _prescriptionController;
  late TextEditingController _medsIdController;
  late TextEditingController _medsNameController;
  late TextEditingController _brandNameController;
  late TextEditingController _dosageController;
  late TextEditingController _daysTakenController;
  late TextEditingController _inventoryController;
  late TextEditingController _refillController;
  late TextEditingController _lastFillController;
  late TextEditingController _alertThresholdController;
  late TextEditingController _approved_qtyController;
  late TextEditingController instructionController;
  final ScrollController _historyScrollController = ScrollController();

  // Selected values for dropdowns
  String? _selectedPharmacy;
  String? _selectedPharmacist;
  String? _selectedDoctor;
  String? _selectedPharmacyId;
  String? _selectedPharmacistId;
  String? _selectedDoctorId;
  List<DoctorData> doctorList = [];
  List<PharmacyData> pharmacyList = [];

  List<String> _pharmacies = [];
  List<String> _pharmacists = [];
  List<String> _doctors = [];
  String? _pickedImagePath;
  String? _pickedImagePath1;
  bool _isLoading = false;
  bool _isLoadingedit = false;
  String? imageUrl;
  final MedicineController _medicineController = MedicineController();
  bool isLoadingdelete=false;
  bool isLoadinghistory=false;
  List<MedicinelistModel> _medicines = [];
  int? _selectedMedicineId;
  String ?_selectedimage;
  @override
  void initState() {
    super.initState();
    _isLoadingedit = widget.isUpdate;
    print("id in initstae");
    print(widget.id);
    _initializeControllers();
    if(widget.alarmgroupid==""||widget.isUpdate==false){
      _fetchMedicineData();
    }
   // _fetchMedicineData();
    _init();
  }
  Future<void> _fetchMedicineData() async {
    setState(() {
      isLoadinghistory = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      String userId = prefs.getString("user_id") ?? "";

      final medicines =
      await MedicineController().getAllMedicines(userId);

      setState(() {
        _medicines = medicines;

        if (_medicines.isNotEmpty&&widget.isUpdate==true) {
          _selectedMedicineId = _medicines.first.id;
          _selectedimage=_medicines.first.medicineImage;
          print("inside fetchmedicine data:$_selectedMedicineId");
        }
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoadinghistory = false;
        });
      }
    }
  }
  Future<void> _init() async {
    await _loadDropdownData();

    if (widget.isUpdate==true) {
      _selectedMedicineId = widget.id;
      print("selectedmedicineid:${_selectedMedicineId}");
      print("widget.id:${widget.id}");
      await _fetchMedicine(widget.id!);
    }
  }
  void _initializeControllers() {
    _prescriptionController = TextEditingController();
    _medsIdController = TextEditingController();
    _medsNameController = TextEditingController();
    _brandNameController = TextEditingController();
    _dosageController = TextEditingController();
    _daysTakenController = TextEditingController();
    _inventoryController = TextEditingController();
    _refillController = TextEditingController();
    _lastFillController = TextEditingController();
    _alertThresholdController = TextEditingController(text: '3');
    _approved_qtyController = TextEditingController();
    instructionController = TextEditingController();
  }
  Future<void> _fetchMedicine(int id) async {
    setState(() {
      _isLoadingedit = true;
    });
    try {
      final medicine = await _medicineController.getMedicine(id);
      print("editmedicine:$medicine");
      if (medicine != null) {
        _fillData(medicine);
      }
    } catch (e) {
      print(e);
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingedit = false;
        });
      }
    }
  }
  void _fillData(MedicineModel medicine) {
    print("mid: ${medicine.id}");
    print("Dosage: ${medicine.dosage}");
    print("Inventory: ${medicine.currentInventory}");
    print("Approved Qty: ${medicine.approvedQty}");
    print("Pharmacist: ${medicine.pharmacist}");
    print("PharmacistId: ${medicine.pharmacistId}");
    print("Pharmacy: ${medicine.pharmacy}");
    print("PharmacyId: ${medicine.pharmacyId}");
    _prescriptionController.text = medicine.prescriptionNo ?? "";
    _medsIdController.text = medicine.medsId?.toString() ?? "";
    _medsNameController.text = medicine.medsName ?? "";
    _brandNameController.text = medicine.brandName ?? "";
    _dosageController.text = medicine.dosage?.toString() ?? "";
    _daysTakenController.text = medicine.daysTaken?.toString() ?? "";
    _inventoryController.text = medicine.currentInventory?.toString() ?? "";
    _refillController.text = medicine.refillRepeats?.toString() ?? "";
    _approved_qtyController.text = medicine.approvedQty?.toString() ?? "";
    instructionController.text = medicine.instruction ?? "";
    _selectedimage=medicine.medicineimage?? "";
    print("editimage:$_selectedimage");
    _selectedMedicineId=medicine.id;
    print("medicineid3489:$_selectedMedicineId");
    // if (medicine.lastFill != null && medicine.lastFill!.isNotEmpty) {
    //   _lastFillController.text = DateFormat("dd/MM/yyyy").format(
    //     DateTime.parse(medicine.lastFill!),
    //   );
    // }
    if (medicine.lastFill != null && medicine.lastFill!.isNotEmpty) {
      _lastFillController.text = DateFormat("MMMM/dd/yyyy").format(
        DateTime.parse(medicine.lastFill!),
      );
    }else{
      _lastFillController.text ="";
    }
    _alertThresholdController.text =
        medicine.alertBefore?.toString() ?? "3";

    _selectedPharmacy = medicine.pharmacy;
    _selectedDoctor = medicine.doctor;
    _selectedPharmacist = medicine.pharmacist;

    _selectedPharmacyId = medicine.pharmacyId?.toString();
    _selectedDoctorId = medicine.doctorId?.toString();
    _selectedPharmacistId = medicine.pharmacistId?.toString();
    final pharmacy = pharmacyList.firstWhere(
          (e) => e.name == _selectedPharmacy,
    );

    setState(() {
      _pharmacists =
          pharmacy.pharmacist.map((e) => e.name).toList();

      _selectedPharmacist = medicine.pharmacist;
    });
    // final pharmacy = pharmacyList.firstWhere(
    //       (e) => e.name == _selectedPharmacy,
    //   // orElse: () => PharmacyData(...), // if needed
    // );
    //
    // _pharmacists =
    //     pharmacy.pharmacist.map((e) => e.name).toList();
    // imageUrl = medicine.medicineImage;
  }
  @override
  void dispose() {
    _prescriptionController.dispose();
    _medsIdController.dispose();
    _medsNameController.dispose();
    _brandNameController.dispose();
    _dosageController.dispose();
    _daysTakenController.dispose();
    _inventoryController.dispose();
    _refillController.dispose();
    _lastFillController.dispose();
    _alertThresholdController.dispose();
    _approved_qtyController.dispose();
    instructionController.dispose();
    super.dispose();
  }

  Future<void> _loadDropdownData() async {

    final prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString("user_id") ?? "";

    if (userId.isEmpty) return;

    final result =
    await MedicationDropdownController().getMedicationDropdown(userId);

    if (result == null) return;

    setState(() {

      pharmacyList = result.pharmacy;

      _pharmacies =
          result.pharmacy.map((e) => e.name).toList();

      // _doctors =
      //     result.doctor.map((e) => e.name).toList();
      doctorList = result.doctor;

      _doctors = doctorList
          .map((e) => e.name)
          .toList();
      //_pharmacists = [];

    });
  }
  Future<void> _deleteMedicine() async {
    if (widget.id == null) {
      Fluttertoast.showToast(
        msg: "Medicine not found",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    setState(() {
      isLoadingdelete = true;
    });
print("delectefunction_deleteMedicine:${_selectedMedicineId}");
    try {
      final result = await MedicineController().deleteMedicine(_selectedMedicineId!);
      print("result of delete:$result");
      if (result != null && result["status"] == true) {
        await LocalMedicineStorage.deleteMedicine(_selectedMedicineId!);
        Fluttertoast.showToast(
          msg: result["message"] ?? "Medicine deleted successfully",
          backgroundColor: Colors.black,
          textColor: Colors.white,
        );
        Get.off(() => NudgesScreen(alarmgroupid:widget.alarmgroupid,));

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


  void _showImagePickerDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          AppText.choosewith,
          style: Apptextstyle.s16wbcB,
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xff275176)),
              title: const Text('Gallery'),
              onTap: () {
                _pickImage(ImageSource.gallery);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xff275176)),
              title: const Text('Camera'),
              onTap: () {
                _pickImage(ImageSource.camera);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectLastFillDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF365C7F),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
       // _lastFillController.text = DateFormat('MM/dd/yyyy').format(picked);
        _lastFillController.text = DateFormat('MMMM/dd/yyyy').format(picked);
      });
      print("last refill date:$_lastFillController");
    }
  }


  Future<void> _onSave() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      final int userId =
          int.tryParse(prefs.getString("user_id") ?? "") ?? 0;

      // -------------------------
      // DATE
      // -------------------------
      String? formattedDate;

      final lastFill = _lastFillController.text.trim();

      if (lastFill.isNotEmpty) {
        try {
          formattedDate = DateFormat('yyyy-MM-dd').format(
            DateFormat('MMMM/dd/yyyy').parseStrict(lastFill),
          );
        } catch (e) {
          print("Invalid date: $lastFill");
          formattedDate = null;
        }
      }

      print("Formatted Date: $formattedDate");

      // -------------------------
      // DROPDOWN IDS
      // -------------------------
      final int? pharmacistId =
      (_selectedPharmacistId?.trim().isNotEmpty ?? false)
          ? int.tryParse(_selectedPharmacistId!.trim())
          : null;

      final int? pharmacyId =
      (_selectedPharmacyId?.trim().isNotEmpty ?? false)
          ? int.tryParse(_selectedPharmacyId!.trim())
          : null;

      final int? doctorId =
      (_selectedDoctorId?.trim().isNotEmpty ?? false)
          ? int.tryParse(_selectedDoctorId!.trim())
          : null;

      // -------------------------
      // MEDICINE
      // -------------------------
      final medicine = MedicineModel(
        medsId: int.tryParse(_medsIdController.text.trim()),

        userId: userId,

        prescriptionNo: _prescriptionController.text.trim(),

        medsName: _medsNameController.text.trim(),

        brandName: _brandNameController.text.trim(),

        dosage: double.tryParse(
          _dosageController.text.trim(),
        ),

        currentInventory: double.tryParse(
          _inventoryController.text.trim(),
        ),

        approvedQty: double.tryParse(
          _approved_qtyController.text.trim(),
        ),

        daysTaken: int.tryParse(
          _daysTakenController.text.trim(),
        ),

        refillRepeats: int.tryParse(
          _refillController.text.trim(),
        ),

        // null if date is not entered
        lastFill: formattedDate,

        instruction: instructionController.text.trim(),

        pharmacy: _selectedPharmacy ?? "",

        pharmacist: _selectedPharmacist ?? "",

        doctor: _selectedDoctor ?? "",

        alertBefore: int.tryParse(
          _alertThresholdController.text.trim(),
        ),

        // null if dropdown not selected
        pharmacistId: pharmacistId,

        pharmacyId: pharmacyId,

        doctorId: doctorId,
      );

      print("Medicine JSON:");
      print(jsonEncode(medicine.toJson()));

      final response = await _medicineController.createMedicine(
        medicine,
        medicineImage: _pickedImagePath,
        existingurl: _selectedimage,
      );

      print("response of createMedicine: $response");

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      if (response != null &&
          (response["status"] == "Success" ||
              response["status"] == true)) {

        Get.to(()=>alarm.MedsAlarmScreen());
//         int? medId;
//         String? medicineimage;
//
//         if (response["id"] != null) {
//           medId = int.tryParse(
//             response["id"].toString(),
//           );
//         }
//
//         if (response["medicine_image"] != null) {
//           medicineimage =
//               response["medicine_image"].toString();
//         }
//         else{
//           medicineimage="";
//         }
// print("medicineid:$medId");
//         medicine.id = medId;
//         print("id:${medicine.id}");
//         medicine.medicineimage = medicineimage;
//
//         print("imageurl: $medicineimage");
//         final medicine1 = MedicineModel(
//           id:medId,
//           medsId:medId,
//
//           userId: userId,
//
//           prescriptionNo: _prescriptionController.text.trim(),
//
//           medsName: _medsNameController.text.trim(),
//
//           brandName: _brandNameController.text.trim(),
//
//           dosage: double.tryParse(
//             _dosageController.text.trim(),
//           ),
//
//           currentInventory: double.tryParse(
//             _inventoryController.text.trim(),
//           ),
//
//           approvedQty: double.tryParse(
//             _approved_qtyController.text.trim(),
//           ),
//
//           daysTaken: int.tryParse(
//             _daysTakenController.text.trim(),
//           ),
//
//           refillRepeats: int.tryParse(
//             _refillController.text.trim(),
//           ),
//
//           // null if date is not entered
//           lastFill: formattedDate,
//
//           instruction: instructionController.text.trim(),
//
//           pharmacy: _selectedPharmacy ?? "",
//
//           pharmacist: _selectedPharmacist ?? "",
//
//           doctor: _selectedDoctor ?? "",
//
//           alertBefore: int.tryParse(
//             _alertThresholdController.text.trim(),
//           ),
//
//           // null if dropdown not selected
//           pharmacistId: pharmacistId,
//
//           pharmacyId: pharmacyId,
//
//           doctorId: doctorId,
//         );
//
//         await LocalMedicineStorage.saveMedicine(medicine1);
//
//         Get.to(
//               () =>
//
//                   NudgesScreen(
//             alarmgroupid: widget.alarmgroupid,
//           ),
//         );

        Fluttertoast.showToast(
          msg: response["message"] ??
              "Medication details saved successfully",
          backgroundColor: Colors.black,
          textColor: Colors.white,
        );
      } else {
        Fluttertoast.showToast(
          msg: response?["message"] ??
              "Failed to save medication",
          backgroundColor: Colors.black,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      print("Error while saving medicine: $e");

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      Fluttertoast.showToast(
        msg: "Something went wrong while saving medication",
        backgroundColor: Colors.black,
        textColor: Colors.white,
      );
    }
  }
  void _clearInformation() {
    setState(() {
      // Clear text controllers
      _prescriptionController.clear();
      _medsIdController.clear();
      _medsNameController.clear();
      _brandNameController.clear();
      _dosageController.clear();
      _daysTakenController.clear();
      _inventoryController.clear();
      _refillController.clear();
      _lastFillController.clear();
      _alertThresholdController.clear();
      _approved_qtyController.clear();
      instructionController.clear();

      // Clear dropdown values
      _selectedPharmacy = null;
      _selectedPharmacist = null;
      _selectedDoctor = null;

      // Clear dropdown IDs
      _selectedPharmacyId = null;
      _selectedPharmacistId = null;
      _selectedDoctorId = null;

      // Clear other selected values if required
      _selectedMedicineId = null;
      _selectedimage = null;
      _pickedImagePath = null;

      // Clear pharmacist dropdown list
      _pharmacists = [];
    });

    print("========== CLEAR CLICKED ==========");
    print("Controllers cleared");
    print("Pharmacy: $_selectedPharmacy");
    print("Pharmacist: $_selectedPharmacist");
    print("Doctor: $_selectedDoctor");
    print("Pharmacy ID: $_selectedPharmacyId");
    print("Pharmacist ID: $_selectedPharmacistId");
    print("Doctor ID: $_selectedDoctorId");
    print("====================================");
  }
  Future<bool> _onWillPop() async {
    //Get.to(()=>alarm.MedsAlarmScreen());
    Get.back();
   // Get.to(()=>NudgesScreen(alarmgroupid:widget.alarmgroupid,));
    return true;
  }
  Future<void> _onupdateSave() async {
    print("========== UPDATE MEDICINE START ==========");

    try {
      print("STEP 1: Entered _onupdateSave()");

      setState(() {
        _isLoading = true;
      });
      print("STEP 2: _isLoading = true");

      print("STEP 3: Getting SharedPreferences...");
      final prefs = await SharedPreferences.getInstance();
      print("STEP 4: SharedPreferences obtained");

      final String userIdString = prefs.getString("user_id") ?? "";
      print("STEP 5: user_id from prefs = '$userIdString'");

      final int userId = int.tryParse(userIdString) ?? 0;
      print("STEP 6: Parsed userId = $userId");

      // --------------------------------------------------
      // DATE
      // --------------------------------------------------

      print("STEP 7: Reading last fill date...");

      String? formattedDate;
      final lastFill = _lastFillController.text.trim();

      print("STEP 8: lastFill = '$lastFill'");

      if (lastFill.isNotEmpty) {
        print("STEP 9: lastFill is not empty, parsing date...");

        try {
          formattedDate = DateFormat('yyyy-MM-dd').format(
            DateFormat('MMMM/dd/yyyy').parseStrict(lastFill),
          );

          print("STEP 10: Date parsed successfully");
          print("STEP 11: formattedDate = $formattedDate");
        } catch (e, stackTrace) {
          print("STEP 10 ERROR: Date parsing failed");
          print("ERROR: $e");
          print("STACK TRACE:");
          print(stackTrace);

          formattedDate = null;
        }
      } else {
        print("STEP 9: lastFill is empty");
      }

      // --------------------------------------------------
      // DROPDOWN IDS
      // --------------------------------------------------

      print("STEP 12: Reading pharmacist ID...");
      print("_selectedPharmacistId = $_selectedPharmacistId");

      final int? pharmacistId =
      (_selectedPharmacistId?.trim().isNotEmpty ?? false)
          ? int.tryParse(_selectedPharmacistId!.trim())
          : null;

      print("STEP 13: pharmacistId = $pharmacistId");

      print("STEP 14: Reading pharmacy ID...");
      print("_selectedPharmacyId = $_selectedPharmacyId");

      final int? pharmacyId =
      (_selectedPharmacyId?.trim().isNotEmpty ?? false)
          ? int.tryParse(_selectedPharmacyId!.trim())
          : null;

      print("STEP 15: pharmacyId = $pharmacyId");

      print("STEP 16: Reading doctor ID...");
      print("_selectedDoctorId = $_selectedDoctorId");

      final int? doctorId =
      (_selectedDoctorId?.trim().isNotEmpty ?? false)
          ? int.tryParse(_selectedDoctorId!.trim())
          : null;

      print("STEP 17: doctorId = $doctorId");

      // --------------------------------------------------
      // PRINT ALL FORM DATA
      // --------------------------------------------------

      print("========== FORM DATA ==========");

      print("medsId text             = '${_medsIdController.text}'");
      print("prescriptionNo          = '${_prescriptionController.text}'");
      print("medsName                = '${_medsNameController.text}'");
      print("brandName               = '${_brandNameController.text}'");
      print("dosage                  = '${_dosageController.text}'");
      print("inventory               = '${_inventoryController.text}'");
      print("approvedQty             = '${_approved_qtyController.text}'");
      print("daysTaken               = '${_daysTakenController.text}'");
      print("refillRepeats           = '${_refillController.text}'");
      print("lastFill                = '$lastFill'");
      print("formattedDate           = '$formattedDate'");
      print("instruction             = '${instructionController.text}'");

      print("_selectedPharmacy       = $_selectedPharmacy");
      print("_selectedPharmacist     = $_selectedPharmacist");
      print("_selectedDoctor         = $_selectedDoctor");

      print("_selectedPharmacyId     = $_selectedPharmacyId");
      print("_selectedPharmacistId   = $_selectedPharmacistId");
      print("_selectedDoctorId       = $_selectedDoctorId");

      print("_selectedMedicineId     = $_selectedMedicineId");
      print("_pickedImagePath        = $_pickedImagePath");

      print("alertBefore             = '${_alertThresholdController.text}'");

      print("========== END FORM DATA ==========");

      // --------------------------------------------------
      // CREATE MEDICINE MODEL
      // --------------------------------------------------

      print("STEP 18: Creating MedicineModel...");

      final medicine = MedicineModel(
        id: _selectedMedicineId,

        medsId: int.tryParse(
          _medsIdController.text.trim(),
        ),

        userId: userId,

        prescriptionNo:
        _prescriptionController.text.trim(),

        medsName:
        _medsNameController.text.trim(),

        brandName:
        _brandNameController.text.trim(),

        dosage: double.tryParse(
          _dosageController.text.trim(),
        ),

        currentInventory: double.tryParse(
          _inventoryController.text.trim(),
        ),

        approvedQty: double.tryParse(
          _approved_qtyController.text.trim(),
        ),

        daysTaken: int.tryParse(
          _daysTakenController.text.trim(),
        ),

        refillRepeats: int.tryParse(
          _refillController.text.trim(),
        ),

        lastFill: formattedDate,

        instruction:
        instructionController.text.trim(),

        pharmacy:
        _selectedPharmacy ?? "",

        pharmacist:
        _selectedPharmacist ?? "",

        doctor:
        _selectedDoctor ?? "",

        alertBefore: int.tryParse(
          _alertThresholdController.text.trim(),
        ),

        pharmacistId: pharmacistId,

        pharmacyId: pharmacyId,

        doctorId: doctorId,
      );

      print("STEP 19: MedicineModel created successfully");

      // --------------------------------------------------
      // TO JSON
      // --------------------------------------------------

      print("STEP 20: Converting MedicineModel to JSON...");

      final medicineJson = medicine.toJson();

      print("STEP 21: Medicine JSON created");

      print("========== MEDICINE JSON ==========");
      medicineJson.forEach((key, value) {
        print("$key : $value");
      });
      print("========== END MEDICINE JSON ==========");

      // --------------------------------------------------
      // API CALL
      // --------------------------------------------------

      print("STEP 22: Calling updateMedicine()...");

      print("medicineImage = $_pickedImagePath");

      final response =
      await _medicineController.updateMedicine(
        medicine,
        medicineImage: _pickedImagePath,
      );

      print("STEP 23: updateMedicine() COMPLETED");

      print("========== API RESPONSE ==========");
      print("response = $response");
      print("response type = ${response.runtimeType}");

      if (response is Map) {
        response?.forEach((key, value) {
          print("RESPONSE [$key] = $value");
        });
      }

      print("========== END API RESPONSE ==========");

      if (!mounted) {
        print("STEP 24: Widget is NOT mounted. Returning.");
        return;
      }

      print("STEP 24: Widget is mounted");

      setState(() {
        _isLoading = false;
      });

      print("STEP 25: _isLoading = false");

      // --------------------------------------------------
      // SUCCESS
      // --------------------------------------------------

      final bool isSuccess =
          response != null &&
              (response["status"] == "Success" ||
                  response["status"] == true);

      print("STEP 26: isSuccess = $isSuccess");

      if (isSuccess) {
        print("STEP 27: SUCCESS BLOCK ENTERED");
        //
        // String? medicineimage;
        //
        // print("STEP 28: Reading medicine_image...");
        //
        // if (response["medicine_image"] != null) {
        //   medicineimage =
        //       response["medicine_image"].toString();
        //
        //   print(
        //     "STEP 29: medicine_image = $medicineimage",
        //   );
        // } else {
        //   medicineimage = "";
        //
        //   print(
        //     "STEP 29: medicine_image is NULL",
        //   );
        // }
        //
        // medicine.medicineimage = medicineimage;
        //
        // print(
        //   "STEP 30: medicine.medicineimage assigned",
        // );
        //
        // print(
        //   "widget.alarmgroupid = '${widget.alarmgroupid}'",
        // );
        //
        // if (widget.alarmgroupid.isEmpty) {
        //   print(
        //     "STEP 31: alarmgroupid is EMPTY",
        //   );
        //
        //   print(
        //     "STEP 32: Calling LocalMedicineStorage.updateMedicine()...",
        //   );
        //
        //   await LocalMedicineStorage.updateMedicine(
        //     medicine,
        //   );
        //
        //   print(
        //     "STEP 33: LocalMedicineStorage.updateMedicine() COMPLETED",
        //   );
        // } else {
        //   print(
        //     "STEP 31: alarmgroupid is NOT empty. Skipping local update.",
        //   );
        // }
        //
        // print("STEP 34: Navigating to NudgesScreen...");
        //
        // Get.to(
        //       () => NudgesScreen(
        //     alarmgroupid: widget.alarmgroupid,
        //   ),
        // );
        Get.to(()=>alarm.MedsAlarmScreen());
        print("STEP 35: Get.to() completed");

        print("STEP 36: Showing success toast");

        Fluttertoast.showToast(
          msg: response["message"] ??
              "Medication details updated successfully",
          backgroundColor: Colors.black,
          textColor: Colors.white,
        );

        print("STEP 37: Success toast completed");
      } else {
        // --------------------------------------------------
        // FAILURE
        // --------------------------------------------------

        print("STEP 27: FAILURE BLOCK ENTERED");

        print(
          "API status = ${response?["status"]}",
        );

        print(
          "API message = ${response?["message"]}",
        );

        Fluttertoast.showToast(
          msg: response?["message"] ??
              "Failed to update medication",
          backgroundColor: Colors.black,
          textColor: Colors.white,
        );

        print("STEP 28: Failure toast completed");
      }

      print("========== UPDATE MEDICINE END ==========");
    } catch (e, stackTrace) {
      print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!");
      print("ERROR INSIDE _onupdateSave()");
      print("ERROR: $e");
      print("ERROR TYPE: ${e.runtimeType}");
      print("STACK TRACE:");
      print(stackTrace);
      print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!");

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth > 600;
    Size size = MediaQuery
        .of(context)
        .size;
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: const Color(0xFFF9FBFD),
        body: SafeArea(
          child: Column(
            children: [
              AppHeader(
                title: AppText.edit_meds,
                onBackPressed: _onWillPop,
              ),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),
              _isLoadingedit==false?
              Expanded(
                child: SingleChildScrollView(
                  //controller: _historyScrollController,
                  physics: const BouncingScrollPhysics(),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isTablet ? 850 : double.infinity,
                      ),
                      // child: Form(
                      //   key: _formKey,
                        child:
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 1. Choose from the history Carousel
                              if(widget.alarmgroupid==""||widget.isUpdate==false)
                              _buildHistorySection(),
                              SizedBox(height: 24),
                              // 2. Information Section Card

                              _buildInformationSection(isTablet),
                              SizedBox(height: 24),
                              // 3. Approved Qty Section Card
                              _buildApprovedQtySection(),
                              SizedBox(height: 24),
                              // 4. Alert / Info Banner
                              _buildAlertBanner(),
                              SizedBox(height: 32),

                              // 5. Save Button
                              _isLoading
                              ?  Center(child: Image.asset(
                                Appimages.applogo,
                                height: size.height * 0.07,
                                fit: BoxFit.contain,
                              ),)
                                  : MedsSaveButton(
                                  text: "Save",
                                onPressed: () {
                                  if (_medsNameController.text.trim().isEmpty) {
                                    Fluttertoast.showToast(
                                      msg: "Meds name is required",
                                      backgroundColor: Colors.red,
                                      textColor: Colors.white,
                                    );
                                    return;
                                  }

                                  if (_dosageController.text.trim().isEmpty) {
                                    Fluttertoast.showToast(
                                      msg: "Dosage is required",
                                      backgroundColor: Colors.red,
                                      textColor: Colors.white,
                                    );
                                    return;
                                  }

                                  // No medicine ID = Save new medicine
                                  if (_selectedMedicineId == null) {
                                    _onSave();
                                  }
                                  // Medicine ID exists = Update medicine
                                  else {
                                    _onupdateSave();
                                  }
                                },
                                 // onPressed: (){
                                    // if(widget.isUpdate==false){
                                    //   if(_medsNameController.text.isEmpty){
                                    //     Fluttertoast.showToast(
                                    //       msg: "Meds name is required",
                                    //       backgroundColor: Colors.red,
                                    //       textColor: Colors.white,
                                    //     );
                                    //   }
                                    //   else if(_dosageController.text.isEmpty){
                                    //     Fluttertoast.showToast(
                                    //       msg: "Dosage is required",
                                    //       backgroundColor: Colors.red,
                                    //       textColor: Colors.white,
                                    //     );
                                    //   }else{
                                    //     _onSave();
                                    //   }
                                    //
                                    // }
                                    // else{
                                    //   if(_medsNameController.text.isEmpty){
                                    //     Fluttertoast.showToast(
                                    //       msg: "Meds name is required",
                                    //       backgroundColor: Colors.red,
                                    //       textColor: Colors.white,
                                    //     );
                                    //   }
                                    //   else if(_dosageController.text.isEmpty){
                                    //     Fluttertoast.showToast(
                                    //       msg: "Dosage is required",
                                    //       backgroundColor: Colors.red,
                                    //       textColor: Colors.white,
                                    //     );
                                    //   }else{
                                    //     _onupdateSave();
                                    //   }
                                    //
                                    // }



                                 // }


                              ),
                              // SizedBox(height: 24),
                              // widget.isUpdate == true
                              //     ? isLoadingdelete
                              //     ? Center(child: Image.asset(
                              //   Appimages.applogo,
                              //   height: size.height * 0.07,
                              //   fit: BoxFit.contain,
                              // ),)
                              //
                              //     : SizedBox(
                              //   width: double.infinity,
                              //   child: OutlinedButton.icon(
                              //     onPressed:   _deleteMedicine,
                              //     icon: const Icon(
                              //       Icons.delete_outline,
                              //       color: Colors.red,
                              //     ),
                              //     label: const Text(
                              //       "Delete Medicine",
                              //       style: TextStyle(color: Colors.red),
                              //     ),
                              //     style: OutlinedButton.styleFrom(
                              //       shape: RoundedRectangleBorder(
                              //         borderRadius: BorderRadius.circular(12),
                              //       ),
                              //       side: const BorderSide(color: Colors.red),
                              //       padding: const EdgeInsets.symmetric(vertical: 14),
                              //     ),
                              //   ),
                              // )
                              //     : const SizedBox(),
                              //
                              // widget.isUpdate ==true?SizedBox(height: 24):SizedBox(),
                            ],
                          ),
                        ),
                      //),
                    ),
                  ),
                ),
              ):const Center(child: CircularProgressIndicator())
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text(
        //   AppText.choose_history,
        //   style: Apptextstyle.s18wbctitle,
        // ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppText.choose_history,
              style: Apptextstyle.s18wbctitle,
            ),
            TextButton(
              onPressed: () {
                Get.to(()=>MedicineScreen());
                print("View clicked");
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                "View All",
                style: Apptextstyle.s18wbctitle,
              ),
            ),
            // GestureDetector(
            //   onTap: () {
            //     //Get.to(()=>MedicineScreen());
            //
            //     print("View clicked");
            //   },
            //   child: Text(
            //     "View",
            //     style: Apptextstyle.s18wbctitle,
            //   ),
            // ),
          ],
        ),
        SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(
                Icons.arrow_back_ios,
                color: Color(0xFF94A3B8),
                size: 16,
              ),
              onPressed: () {
                if (!_historyScrollController.hasClients) return;

                final offset = (_historyScrollController.offset - 120).clamp(
                  0.0,
                  _historyScrollController.position.maxScrollExtent,
                );

                _historyScrollController.animateTo(
                  offset,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
            ),
            // Scrolling shortcut buttons
            _medicines.isNotEmpty?
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                controller: _historyScrollController,
                physics:  BouncingScrollPhysics(),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _medicines.map((medicine) {
                    bool isSelected = medicine.id == _selectedMedicineId;

                    return Padding(
                      padding: const EdgeInsets.only(right: 24),
                      child: GestureDetector(
                        onTap: () async {
                          setState(() {
                            _selectedMedicineId = medicine.id;
                            _selectedimage =medicine.medicineImage;
                          });
                          print("selectedmedid:$_selectedMedicineId");
                          await _fetchMedicine(medicine.id!);
                        },
                        child: isSelected
                            ? _buildActiveHistoryItem(
                          medicine.medsName ?? "",
                          medicine.medicineImage,
                        )
                            : _buildDottedHistoryItem(
                          medicine.medsName ?? "",
                          medicine.medicineImage,
                        ),
                      ),
                    );
                  }).toList(),
                  // children: [
                  //   _buildActiveHistoryItem("Amitriptyline"),
                  //   SizedBox(width: 24),
                  //   _buildDottedHistoryItem("Amitriptyline"),
                  //   SizedBox(width: 24),
                  //   _buildDottedHistoryItem("Amitriptyline"),
                  //   SizedBox(width: 24),
                  //   _buildDottedHistoryItem("Amitriptyline"),
                  //   SizedBox(width: 24),
                  //   _buildDottedHistoryItem("Amitriptyline"),
                  //   SizedBox(width: 24),
                  //   _buildDottedHistoryItem("Amitriptyline"),
                  // ],
                ),
              ),
            ):Text("No meds history available"),
            // Right navigation arrow
            IconButton(
              icon: const Icon(
                Icons.arrow_forward_ios,
                color: Color(0xFF94A3B8),
                size: 16,
              ),
              onPressed: () {
                if (!_historyScrollController.hasClients) return;

                final offset = (_historyScrollController.offset + 120).clamp(
                  0.0,
                  _historyScrollController.position.maxScrollExtent,
                );

                _historyScrollController.animateTo(
                  offset,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
            ),
          ],
        ),
      ],
    );
  }
  Widget _buildPillIcon() {
    return GestureDetector(
      onTap: () {
        _showImagePickerDialog();
      },
      child: SizedBox(
        width: 64,
        height: 64,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Dashed Circle
            CustomPaint(
              size: const Size(90, 90),
              painter: DashedCirclePainter(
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
                child: _pickedImagePath!= null
                    ? Image.file(
                  File(_pickedImagePath!),
                  width: 76,
                  height: 76,
                  fit: BoxFit.cover,
                )
                    : (_selectedimage != null && _selectedimage!.trim().isNotEmpty)
                    ? CachedNetworkImage(
                  imageUrl: _selectedimage!,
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
                  errorWidget: (context, url, error) => const Icon(
                    Icons.medication,
                    color: AppColors.d_appbar,
                    size: 32,
                  ),
                )
                    : const Icon(
                  Icons.medication,
                  color: AppColors.d_appbar,
                  size: 32,
                ),
              ),
            )

          ],
        ),
      ),
    );
  }
  Widget _buildActiveHistoryItem(
      String name,
      String? imageUrl,
      ) {
    return Column(
      children: [
        SizedBox(
          width: 64,
          height: 64,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(90, 90),
                painter: DashedCirclePainter(
                  color: AppColors.d_appbar,
                  strokeWidth: 2,
                  dashes: 30,
                ),
              ),

              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: imageUrl != null && imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) =>
                    const Icon(
                      Icons.medication,
                      size: 34,
                      color: AppColors.d_appbar,
                    ),
                  )
                      : const Icon(
                    Icons.medication,
                    size: 34,
                    color: AppColors.d_appbar,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 80,
          child: Text(
            name,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: Apptextstyle.s14wbcb.copyWith(
              fontSize: 12,
              color: const Color(0xFF64748B),
            ),
          ),
        ),
      ],
    );
  }
  Widget _buildDottedHistoryItem(
      String name,
      String? imageUrl,
      ) {
    return Opacity(
      opacity: .45,
      child: Column(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(90, 90),
                  painter: DashedCirclePainter(
                    color: AppColors.d_appbar,
                    strokeWidth: 2,
                    dashes: 30,
                  ),
                ),

                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: imageUrl != null && imageUrl.isNotEmpty
                        ? CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                      const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      ),
                      errorWidget:
                          (context, url, error) =>
                      const Icon(
                        Icons.medication,
                        color: AppColors.d_appbar,
                      ),
                    )
                        : const Icon(
                      Icons.medication,
                      color: AppColors.d_appbar,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 80,
            child: Text(
              name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: Apptextstyle.s14wbcb.copyWith(
                fontSize: 12,
                color: const Color(0xFF94A3B8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInformationSection(bool isTablet) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // const Text(
          //   "Information",
          //   style: Apptextstyle.s18wbctitle,
          // ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Information",
                style: Apptextstyle.s18wbctitle,
              ),
              // TextButton(
              //   onPressed: _clearInformation,
              //   // style: TextButton.styleFrom(
              //   //   backgroundColor: Colors.red,
              //   //   foregroundColor: Colors.white,
              //   //   padding: const EdgeInsets.symmetric(
              //   //     horizontal: 20,
              //   //     vertical: 10,
              //   //   ),
              //   //   shape: RoundedRectangleBorder(
              //   //     borderRadius: BorderRadius.circular(8),
              //   //   ),
              //   //   // side: const BorderSide(
              //   //   //   color: Colors.red,
              //   //   //   width: 1,
              //   //   // ),
              //   //   elevation: 0,
              //   // ),
              //   child: const Text(
              //     "Clear",
              //     style: Apptextstyle.s18wbctitle,
              //   ),
              // ),
              TextButton(
                onPressed: _clearInformation,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.clear,
                      size: 15,
                      color:AppColors.d_appbar
                    ),
                    SizedBox(width: 3),
                    Text(
                      "Clear",
                      style: Apptextstyle.s18wbctitle,
                    ),
                  ],
                ),
              ),
              // GestureDetector(
              //   onTap: () {
              //     _clearInformation();
              //
              //   },
              //   child: const Text(
              //     "Clear",
              //     style: Apptextstyle.s18wbctitle,
              //   ),
              // ),
            ],
          ),
          const SizedBox(height: 16),

          // ---------------------------------------------------------
          // Prescription No + Meds ID
          // ---------------------------------------------------------
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildPillIcon(),
              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  children: [
                    MedsFormField(
                      label: '',
                      hintText: 'Prescription No.',
                      controller: _prescriptionController,
                      padding: EdgeInsets.zero,
                    ),

                    const SizedBox(height: 12),

                    MedsFormField(
                      label: '',
                      hintText: 'Meds ID',
                      controller: _medsIdController,
                      padding: EdgeInsets.zero,
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ---------------------------------------------------------
          // Medicine Name - REQUIRED
          // ---------------------------------------------------------
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: "Meds Name",
                  style: Apptextstyle.s14wbcb,
                ),
                const TextSpan(
                  text: " *",
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 6),

          TypeAheadField<RxNormMedicine>(
            controller: _medsNameController,

            debounceDuration: const Duration(
              milliseconds: 500,
            ),

            suggestionsCallback: (pattern) async {
              return _searchRxNormMedicines(pattern);
            },

            builder: (
                context,
                controller,
                focusNode,
                ) {
              return TextFormField(
                controller: controller,
                focusNode: focusNode,

                // -------------------------------------------------
                // Medicine Name Validation
                // -------------------------------------------------
                // validator: (value) {
                //   if (value == null || value.trim().isEmpty) {
                //     return 'Medicine name is required';
                //   }
                //
                //   return null;
                // },

                decoration: InputDecoration(
                  hintText: 'Amitriptyline',

                  hintStyle: const TextStyle(
                    color: Color(0xFFC3C6D5),
                    fontSize: 14,
                  ),

                  errorStyle: const TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                  ),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFFE2E8F0),
                    ),
                  ),

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFFE2E8F0),
                    ),
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF365C7F),
                      width: 1.5,
                    ),
                  ),

                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Colors.red,
                    ),
                  ),

                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Colors.red,
                      width: 1.5,
                    ),
                  ),

                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                ),
              );
            },

            // -------------------------------------------------------
            // Suggestions
            // -------------------------------------------------------
            itemBuilder: (
                context,
                medicine,
                ) {
              return ListTile(
                dense: true,

                leading: const Icon(
                  Icons.medication_outlined,
                  color: Color(0xFF365C7F),
                ),

                title: Text(
                  medicine.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            },

            // -------------------------------------------------------
            // Selected Medicine
            // -------------------------------------------------------
            onSelected: (medicine) {
              _medsNameController.text = medicine.name;
            },

            // -------------------------------------------------------
            // Loading
            // -------------------------------------------------------
            loadingBuilder: (context) {
              return const Padding(
                padding: EdgeInsets.all(16),

                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,

                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  ),
                ),
              );
            },

            // -------------------------------------------------------
            // Empty
            // -------------------------------------------------------
            emptyBuilder: (context) {
              return const Padding(
                padding: EdgeInsets.all(16),

                child: Text(
                  'No matching medicine found.\n'
                      'You can enter your medicine name manually.',

                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
              );
            },

            // -------------------------------------------------------
            // Error
            // -------------------------------------------------------
            errorBuilder: (
                context,
                error,
                ) {
              return const Padding(
                padding: EdgeInsets.all(16),

                child: Text(
                  'Medicine suggestions unavailable.\n'
                      'You can enter the medicine manually.',

                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 16),

          // ---------------------------------------------------------
          // Dosage - REQUIRED
          // ---------------------------------------------------------
          RichText(
            text: TextSpan(
              children: [
                const TextSpan(
                  text: "Dosage",
                  style: Apptextstyle.s14wbcb,
                ),
                const TextSpan(
                  text: " *",
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 6),

          TextFormField(
            controller: _dosageController,

            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),

            // -------------------------------------------------------
            // Dosage Validation
            // -------------------------------------------------------
            // validator: (value) {
            //   if (value == null || value.trim().isEmpty) {
            //     return 'Dosage is required';
            //   }
            //
            //   return null;
            // },

            decoration: InputDecoration(
              hintText: '1.0',

              hintStyle: const TextStyle(
                color: Color(0xFFC3C6D5),
                fontSize: 14,
              ),

              errorStyle: const TextStyle(
                color: Colors.red,
                fontSize: 12,
              ),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFFE2E8F0),
                ),
              ),

              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFFE2E8F0),
                ),
              ),

              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF365C7F),
                  width: 1.5,
                ),
              ),

              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Colors.red,
                ),
              ),

              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Colors.red,
                  width: 1.5,
                ),
              ),

              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),

          const SizedBox(height: 16),

          // ---------------------------------------------------------
          // Brand Name - OPTIONAL
          // ---------------------------------------------------------
          MedsFormField(
            label: 'Brand Name',
            hintText: 'APO-Amitriptyline',
            controller: _brandNameController,
            padding: EdgeInsets.zero,
          ),

          const SizedBox(height: 16),

          // ---------------------------------------------------------
          // Days Taken + Current Inventory - OPTIONAL
          // ---------------------------------------------------------
          Row(
            children: [
              Expanded(
                child: MedsFormField(
                  label: 'Days Taken',
                  hintText: '5.0',
                  controller: _daysTakenController,
                  keyboardType:
                  const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: MedsFormField(
                  label: 'Current Inventory',
                  hintText: '1.0',
                  controller: _inventoryController,
                  keyboardType:
                  const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ---------------------------------------------------------
          // Refill Repeats + Approved Qty - OPTIONAL
          // ---------------------------------------------------------
          Row(
            children: [
              Expanded(
                child: MedsFormField(
                  label: 'Refill Repeats',
                  hintText: '5',
                  controller: _refillController,
                  keyboardType: TextInputType.number,
                  padding: EdgeInsets.zero,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: MedsFormField(
                  label: 'Approved Qty',
                  hintText: '2.0',
                  controller: _approved_qtyController,
                  padding: EdgeInsets.zero,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ---------------------------------------------------------
          // Last Fill - OPTIONAL
          // ---------------------------------------------------------
          MedsFormField(
            label: 'Last Fill',
            hintText: 'MM/DD/YYYY',
            controller: _lastFillController,
            readOnly: true,

            onTap: () => _selectLastFillDate(context),

            suffixIcon: const Padding(
              padding: EdgeInsets.only(right: 8.0),

              child: Icon(
                Icons.calendar_today,
                color: Color(0xFF94A3B8),
                size: 20,
              ),
            ),

            padding: EdgeInsets.zero,
          ),

          const SizedBox(height: 16),

          // ---------------------------------------------------------
          // Instruction - OPTIONAL
          // ---------------------------------------------------------
          MedsFormField(
            label: 'Instruction',
            hintText: 'Take Tablet',
            controller: instructionController,
            padding: EdgeInsets.zero,
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
  Widget _buildApprovedQtySection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //  Text(
          //   "Approved Qty",
          //   style: Apptextstyle.s18wbctitle,
          // ),
          const SizedBox(height: 8),
          // MedsDropdownField(
          //   label: 'Pharmacy',
          //   hintText: 'Select Pharmacy',
          //   value: _selectedPharmacy,
          //   items: _pharmacies,
          //   onChanged: (val) {
          //     setState(() {
          //       _selectedPharmacy = val;
          //     });
          //   },
          //   padding: EdgeInsets.zero,
          // ),
          MedsDropdownField(
            label: 'Pharmacy',
            hintText: 'Select Pharmacy',
            value: _selectedPharmacy,
            items: _pharmacies,
            onChanged: (value) {

              setState(() {

                _selectedPharmacy = value;
                _selectedPharmacist = null;

                final pharmacy = pharmacyList.firstWhere(
                      (e) => e.name == value,
                );
                _selectedPharmacyId = pharmacy.id.toString();
                print(" _selectedPharmacyId:$_selectedPharmacyId ");

                _pharmacists = pharmacy.pharmacist
                    .map((e) => e.name)
                    .toList();

              });

            },
          ),
          const SizedBox(height: 16),
          MedsDropdownField(
            label: 'Pharmacist',
            hintText: 'Select Pharmacist',
            value: _selectedPharmacist,
            items: _pharmacists,
            onChanged: (value) {

              setState(() {

                _selectedPharmacist = value;
                final pharmacy = pharmacyList.firstWhere(
                      (e) => e.name == _selectedPharmacy,
                );

                final pharmacist = pharmacy.pharmacist.firstWhere(
                      (e) => e.name == value,
                );
                _selectedPharmacistId = pharmacist.id.toString();
                print("_selectePharmacistId:$_selectedPharmacistId ");
              });

            },
          ),
          // MedsDropdownField(
          //   label: 'Pharmacist',
          //   hintText: 'Select Pharmacist',
          //   value: _selectedPharmacist,
          //   items: _pharmacists,
          //   onChanged: (val) {
          //     setState(() {
          //       _selectedPharmacist = val;
          //     });
          //   },
          //   padding: EdgeInsets.zero,
          // ),
          const SizedBox(height: 16),
          MedsDropdownField(
            label: 'Doctor',
            hintText: 'Select Doctor',
            value: _selectedDoctor,
            items: _doctors,
            onChanged: (value) {

              setState(() {

                _selectedDoctor = value;
                final doctor = doctorList.firstWhere(
                      (e) => e.name == value,
                );

                _selectedDoctorId = doctor.id.toString();
                print("_selecteddoctorid:$_selectedDoctorId ");
              });

            },
          ),
          // MedsDropdownField(
          //   label: 'Doctor',
          //   hintText: 'Select Doctor',
          //   value: _selectedDoctor,
          //   items: _doctors,
          //   onChanged: (val) {
          //     setState(() {
          //       _selectedDoctor = val;
          //     });
          //   },
          //   padding: EdgeInsets.zero,
          // ),
        ],
      ),
    );
  }

  Widget _buildAlertBanner() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9), // Light background to highlight
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline,
            color: Color(0xFF365C7F),
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "Email alerts are automatically sent to your Pharmacy and/or Guardian when the remaining medication inventory is insufficient to cover your prescription.",
              style: Apptextstyle.s14wbcb.copyWith(
                color: const Color(0xFF475569),
                fontWeight: FontWeight.normal,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Interactive Warning Threshold Box
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: TextFormField(
              controller: _alertThresholdController,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              style: Apptextstyle.s14wbcb.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: const Color(0xFF1E293B),
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
  Future<List<RxNormMedicine>> _searchRxNormMedicines(
      String query,
      ) async {
    final search = query.trim();

    if (search.length < 2) {
      return [];
    }

    try {
      final encodedQuery = Uri.encodeQueryComponent(search);

      final url = Uri.parse(
        'https://rxnav.nlm.nih.gov/REST/Prescribe/approximateTerm.json'
            '?term=$encodedQuery'
            '&maxEntries=10',
      );

      final response = await http.get(url);

      if (response.statusCode != 200) {
        return [];
      }

      final data = jsonDecode(response.body);

      final candidates =
      data['approximateGroup']?['candidate'] as List?;

      if (candidates == null) {
        return [];
      }

      return candidates
          .map((item) {
        final name = item['name']?.toString();

        if (name == null || name.isEmpty) {
          return null;
        }

        return RxNormMedicine(name: name);
      })
          .whereType<RxNormMedicine>()
          .toList();
    } catch (e) {
      debugPrint('RxNorm search error: $e');

      // IMPORTANT:
      // API failure should NOT prevent manual medicine entry.
      return [];
    }
  }
  Future<List<String>> _searchMedicines(String query) async {
    if (query.trim().length < 2) {
      return [];
    }

    final medicines = [
      'Amitriptyline',
      'Amoxicillin',
      'Azithromycin',
      'Paracetamol',
      'Pantoprazole',
      'Metformin',
      'Cetirizine',
      'Ibuprofen',
    ];

    return medicines
        .where(
          (medicine) =>
          medicine.toLowerCase().contains(query.toLowerCase()),
    )
        .take(10)
        .toList();
  }
}


class RxNormMedicine {
  final String name;

  RxNormMedicine({
    required this.name,
  });

  factory RxNormMedicine.fromJson(String name) {
    return RxNormMedicine(name: name);
  }
}