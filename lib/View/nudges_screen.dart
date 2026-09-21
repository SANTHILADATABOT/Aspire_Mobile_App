
import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:azpire_new/Controller/alarm_controller.dart';
import 'package:azpire_new/cling_ble_service.dart';
import 'package:azpire_new/View/add_new_meds_screen.dart';
import 'package:azpire_new/View/meds_alarm_screen.dart' hide DashedCirclePainter;
import 'package:azpire_new/local_storage/local_storage.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/utils/appimages.dart';
import 'package:azpire_new/utils/apptext.dart';
import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:azpire_new/widgets/add_guardian_button.dart';
import 'package:azpire_new/widgets/meds_save_button.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:azpire_new/widgets/appheader.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Controller/medicine_controller.dart';
import '../Model/medicine_model.dart';
import '../widgets/time_remainder_picker.dart';
import 'package:azpire_new/widgets/dash_circle.dart';

class NudgesScreen extends StatefulWidget {
  //final MedicationReminder? reminder;
  String alarmgroupid;
   NudgesScreen({Key? key, required this.alarmgroupid, }) : super(key: key);

  @override
  State<NudgesScreen> createState() => _NudgesScreenState();
}

class _NudgesScreenState extends State<NudgesScreen> {
  Set<int> _selectedDays = {}; // Monday through Friday by default
  late int _hour;
  late int _minute;
  late bool _isAm;
  String? imageUrl;

  String? _pickedImagePath;
  List<MedicinelistModel> _medicines = [];
  bool _isLoading = false;
  List<dynamic> _savedReminders = [];
  bool isLoadingDelete =false;
  bool _isSaving = false;
  bool _isupdating = false;

  bool _isMedicineDropdownOpen = false;

  final List<int> _selectedMedicineIds = [];
  @override
  void initState() {
    super.initState();

    // Set default time immediately.
    // This guarantees that build() can safely access
    // _hour, _minute and _isAm.
    final now = DateTime.now();

    _hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    _minute = now.minute;
    _isAm = now.hour < 12;

    if (widget.alarmgroupid.isNotEmpty) {
      // Edit mode
      loadMedicinesWithAlarm();
    } else {
      // Create mode
      _fetchMedicineData();
      //loadMedicines();
    }
  }
  Future<void> _fetchMedicineData() async {
    if (!mounted) return;

    // setState(() {
    //   isLoadinghistory = true;
    // });

    try {
      final SharedPreferences prefs =
      await SharedPreferences.getInstance();

      final String userId =
          prefs.getString("user_id") ?? "";

      final List<MedicinelistModel> medicines =
      await MedicineController().getAllMedicines(userId);

      if (!mounted) return;

      setState(() {
        _medicines = medicines;
      });
    } catch (e) {
      print("Error fetching medicine data: $e");
    } finally {
      if (mounted) {
        setState(() {
          //isLoadinghistory = false;
        });
      }
    }
  }
  Future<void> loadMedicines() async {
    final medicine = await LocalMedicineStorage.getMedicines();
    print("medicine:$medicine");
    print("All medicine data:");

    for (final e in medicine) {
      print("id: ${e.id}");
      print("medsName: ${e.medsName ?? ""}");
      print("dosage: ${e.dosage?.toString() ?? ""}");
      print("currentInventory: ${e.currentInventory?.toString() ?? "0"}");
      print("medicineImage: ${e.medicineimage}");
      print("-------------------------");
    }
    setState(() {
      _medicines = medicine.map((e) => MedicinelistModel(
        id: e.id ?? 0,
        medsName: e.medsName ?? "",
        dosage: e.dosage?.toString() ?? "",
        currentInventory: e.currentInventory?.toString() ?? "0",
        medicineImage: e.medicineimage,
      )).toList();

    });

  }
  Future<void> _fetchAlarmDetails() async {
    setState(() => _isLoading = true);

    try {
      final result = await AlarmController().getAlarmDetails(widget.alarmgroupid);

      if (result != null && result["status"] == true) {
        final data = (result["data"] as Map).cast<String, dynamic>();

        // ---- Time: "18:30" -> 12h display fields ----
        final timeParts = (data["alerm_time"] as String).split(":");
        final int hour24 = int.parse(timeParts[0]);
        final int minute = int.parse(timeParts[1]);

        // ---- Weekdays: [0,1,2,3,4,5] -> Set<int> ----
        final List<int> weekdays =
        List<int>.from(data["weekdays"] ?? []);

        // ---- Medicines ----
        final List<dynamic> medsRaw = data["medicines"] ?? [];
        final List<MedicinelistModel> meds = medsRaw.map((m) {
          final medicine = (m as Map).cast<String, dynamic>();
          return MedicinelistModel(
            id: medicine["medicine_id"] ?? medicine["meds_id"] ?? 0,
            medsName: medicine["meds_name"] ?? "",
            dosage: medicine["dosage"]?.toString() ?? "",
            currentInventory: medicine["current_inventory"]?.toString() ?? "0",
            medicineImage: medicine["medicine_image"],
          );
        }).toList();

        setState(() {
          _hour = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24);
          _minute = minute;
          _isAm = hour24 < 12;
          _selectedDays = weekdays.toSet();
          _medicines = meds;
        });
      } else {
        Fluttertoast.showToast(
          msg: result?["message"] ?? "Failed to load reminder",
          backgroundColor: Colors.black,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      print("Error fetching alarm details: $e");
      Fluttertoast.showToast(
        msg: "Something went wrong while loading the reminder",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
  Future<void> loadMedicinesWithAlarm() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // =========================================================
      // 1. GET ALL MEDICINES
      // =========================================================
      final allMedicines = await MedicineController().getAllMedicines(
        (await SharedPreferences.getInstance()).getString("user_id") ?? "",
      );

      // =========================================================
      // 2. EDIT MODE -> GET ALARM DETAILS
      // =========================================================
      final Set<int> selectedIds = {};
      List<MedicinelistModel> selectedMedicines = [];

      if (widget.alarmgroupid.isNotEmpty) {
        final result = await AlarmController()
            .getAlarmDetails(widget.alarmgroupid);

        if (result != null && result["status"] == true) {
          final data =
          (result["data"] as Map).cast<String, dynamic>();

          // -----------------------------
          // TIME
          // -----------------------------
          final timeParts =
          data["alerm_time"].toString().split(":");

          final int hour24 = int.tryParse(timeParts[0]) ?? 0;
          final int minute = int.tryParse(timeParts[1]) ?? 0;

          _hour = hour24 == 0
              ? 12
              : hour24 > 12
              ? hour24 - 12
              : hour24;

          _minute = minute;
          _isAm = hour24 < 12;

          // -----------------------------
          // WEEKDAYS
          // -----------------------------
          _selectedDays = Set<int>.from(
            data["weekdays"] ?? [],
          );

          // -----------------------------
          // SELECTED MEDICINES
          // -----------------------------
          final List<dynamic> medsRaw =
              data["medicines"] ?? [];

          for (final item in medsRaw) {
            final medicine =
            (item as Map).cast<String, dynamic>();

            final int medicineId = int.tryParse(
              medicine["medicine_id"]?.toString() ??
                  medicine["meds_id"]?.toString() ??
                  "0",
            ) ??
                0;

            if (medicineId == 0) continue;

            selectedIds.add(medicineId);

            selectedMedicines.add(
              MedicinelistModel(
                id: medicineId,
                medsName:
                medicine["meds_name"]?.toString() ?? "",
                dosage:
                medicine["dosage"]?.toString() ?? "",
                currentInventory:
                medicine["current_inventory"]?.toString() ??
                    "0",
                medicineImage:
                medicine["medicine_image"],
              ),
            );
          }
        }
      }

      // =========================================================
      // 3. COMBINE ALL MEDICINES + SELECTED MEDICINES
      // =========================================================
      final Map<int, MedicinelistModel> medicineMap = {};

      // First: ALL medicines
      for (final medicine in allMedicines) {
        final id = medicine.id;

        if (id != null) {
          medicineMap[id] = medicine;
        }
      }

      // Then: selected medicines from alarm API
      // This makes sure selected medicines are present even if
      // they are missing from the general medicine API.
      for (final medicine in selectedMedicines) {
        final id = medicine.id;

        if (id != null) {
          medicineMap[id] = medicine;
        }
      }

      // =========================================================
      // 4. ALSO ADD LOCAL MEDICINES IF NEEDED
      // =========================================================
      final localMedicines =
      await LocalMedicineStorage.getMedicines();

      for (final e in localMedicines) {
        final int id = e.id ?? 0;

        if (id == 0) continue;

        if (!medicineMap.containsKey(id)) {
          medicineMap[id] = MedicinelistModel(
            id: id,
            medsName: e.medsName ?? "",
            dosage: e.dosage?.toString() ?? "",
            currentInventory:
            e.currentInventory?.toString() ?? "0",
            medicineImage: e.medicineimage,
          );
        }
      }

      // =========================================================
      // 5. UPDATE STATE
      // =========================================================
      if (!mounted) return;

      setState(() {
        _medicines = medicineMap.values.toList();

        // IMPORTANT:
        // Only selected medicines go here.
        _selectedMedicineIds
          ..clear()
          ..addAll(selectedIds);
      });

      print("====================================");
      print("ALL MEDICINES: ${_medicines.length}");
      print("SELECTED IDS: $_selectedMedicineIds");

      for (final medicine in _medicines) {
        print(
          "${medicine.id} - ${medicine.medsName} - "
              "selected: ${_selectedMedicineIds.contains(medicine.id)}",
        );
      }

      print("====================================");
    } catch (e, stackTrace) {
      print("Error loading medicines with alarm: $e");
      print(stackTrace);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  Future<void> loadMedicinesWithAlarm2() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      List<MedicinelistModel> medicines = [];

      // ============================================
      // 1. EDIT MODE - LOAD ALARM DETAILS
      // ============================================
      if (widget.alarmgroupid.isNotEmpty) {
        final result = await AlarmController()
            .getAlarmDetails(widget.alarmgroupid);

        if (result != null && result["status"] == true) {
          final data =
          (result["data"] as Map).cast<String, dynamic>();

          // ==========================================
          // TIME
          // ==========================================
          final timeParts =
          (data["alerm_time"] as String).split(":");

          final hour24 = int.parse(timeParts[0]);
          final minute = int.parse(timeParts[1]);

          _hour = hour24 == 0
              ? 12
              : (hour24 > 12 ? hour24 - 12 : hour24);

          _minute = minute;
          _isAm = hour24 < 12;

          // ==========================================
          // WEEKDAYS
          // ==========================================
          _selectedDays = Set<int>.from(
            data["weekdays"] ?? [],
          );

          // ==========================================
          // MEDICINES
          // ==========================================
          final medsRaw = data["medicines"] ?? [];

          // Clear previous selections
          _selectedMedicineIds.clear();

          medicines = medsRaw.map<MedicinelistModel>((m) {
            final medicine =
            (m as Map).cast<String, dynamic>();

            final medicineId =
                int.tryParse(
                  medicine["medicine_id"]?.toString() ??
                      medicine["meds_id"]?.toString() ??
                      "0",
                ) ??
                    0;

            // IMPORTANT:
            // Save the medicine ID as selected
            if (medicineId != 0) {
              _selectedMedicineIds.add(medicineId);
            }

            return MedicinelistModel(
              id: medicineId,
              medsName: medicine["meds_name"]?.toString() ?? "",
              dosage: medicine["dosage"]?.toString() ?? "",
              currentInventory:
              medicine["current_inventory"]?.toString() ?? "0",
              medicineImage:
              medicine["medicine_image"],
            );
          }).toList();
        }
      }

      // ============================================
      // 2. NEW ALARM MODE
      // ============================================
      else {
        final now = DateTime.now();

        _hour = now.hour % 12 == 0
            ? 12
            : now.hour % 12;

        _minute = now.minute;
        _isAm = now.hour < 12;

        _selectedMedicineIds.clear();
      }

      // ============================================
      // 3. LOAD LOCAL MEDICINES
      // ============================================
      final local =
      await LocalMedicineStorage.getMedicines();

      for (final e in local) {
        final medicineId = e.id ?? 0;

        if (!medicines.any((m) => m.id == medicineId)) {
          medicines.add(
            MedicinelistModel(
              id: medicineId,
              medsName: e.medsName ?? "",
              dosage: e.dosage?.toString() ?? "",
              currentInventory:
              e.currentInventory?.toString() ?? "0",
              medicineImage: e.medicineimage,
            ),
          );
        }
      }

      // ============================================
      // 4. UPDATE UI
      // ============================================
      if (!mounted) return;

      setState(() {
        _medicines = medicines;
      });

      print(
        "Selected medicine IDs: $_selectedMedicineIds",
      );
    } catch (e) {
      print("Error loading alarm medicines: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  Future<void> loadMedicinesWithAlarm1() async {
    setState(() => _isLoading = true);

    try {
      List<MedicinelistModel> medicines = [];

      // 1. Load API medicines first (Edit Mode)
      if (widget.alarmgroupid.isNotEmpty) {
        final result =
        await AlarmController().getAlarmDetails(widget.alarmgroupid);

        if (result != null && result["status"] == true) {
          final data = (result["data"] as Map).cast<String, dynamic>();


          // Time
          final timeParts = (data["alerm_time"] as String).split(":");
          final hour24 = int.parse(timeParts[0]);
          final minute = int.parse(timeParts[1]);

          _hour = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24);
          _minute = minute;
          _isAm = hour24 < 12;

          // Weekdays
          _selectedDays = Set<int>.from(data["weekdays"] ?? []);

          // API medicines
          final medsRaw = data["medicines"] ?? [];

          medicines = medsRaw.map<MedicinelistModel>((m) {
            final medicine = (m as Map).cast<String, dynamic>();

            return MedicinelistModel(
              id: medicine["medicine_id"] ?? medicine["meds_id"] ?? 0,
              medsName: medicine["meds_name"] ?? "",
              dosage: medicine["dosage"]?.toString() ?? "",
              currentInventory:
              medicine["current_inventory"]?.toString() ?? "0",
              medicineImage: medicine["medicine_image"],
            );
          }).toList();
        }
      } else {
        final now = DateTime.now();
        _hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
        _minute = now.minute;
        _isAm = now.hour < 12;
      }

      // 2. Load local medicines
      final local = await LocalMedicineStorage.getMedicines();

      for (final e in local) {
        // Add only if not already in API list
        if (!medicines.any((m) => m.id == e.id)) {
          medicines.add(
            MedicinelistModel(
              id: e.id ?? 0,
              medsName: e.medsName ?? "",
              dosage: e.dosage?.toString() ?? "",
              currentInventory: e.currentInventory?.toString() ?? "0",
              medicineImage: e.medicineimage,
            ),
          );
        }
      }

      setState(() {
        _medicines = medicines;
      });
    } catch (e) {
      print("Error: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  Widget buildMedicineImage1(String image) {
    if (image.isEmpty) {
      return   SizedBox(
        width: 54,
        height: 54,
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
              width: 54,
              height: 54,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child:
                const Icon(
                  Icons.medication,
                  size: 34,
                  color: AppColors.d_appbar,
                ),
              ),
            )
          ],
        ),
      );

    }

    if (image.startsWith("http")) {
      return   SizedBox(
        width: 54,
        height: 54,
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
              width: 54,
              height: 54,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: image != null && image.isNotEmpty
                    ? CachedNetworkImage(
                  imageUrl: image,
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
            )
          ],
        ),
      );


      // CachedNetworkImage(imageUrl: image);
    }

    return Image.file(
      File(image),
      fit: BoxFit.cover,
    );
  }
  Widget buildMedicineImage(String? image) {
    final imagePath = image?.trim() ?? "";

    if (imagePath.isEmpty) {
      return SizedBox(
        width: 54,
        height: 54,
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
              width: 54,
              height: 54,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              child: const ClipOval(
                child: Icon(
                  Icons.medication,
                  size: 34,
                  color: AppColors.d_appbar,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (imagePath.startsWith("http")) {
      return SizedBox(
        width: 54,
        height: 54,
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
              width: 54,
              height: 54,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: CachedNetworkImage(
                  imageUrl: imagePath,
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
                  errorWidget: (context, url, error) {
                    return const Icon(
                      Icons.medication,
                      size: 34,
                      color: AppColors.d_appbar,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      width: 54,
      height: 54,
      child: ClipOval(
        child: Image.file(
          File(imagePath),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(
              Icons.medication,
              size: 34,
              color: AppColors.d_appbar,
            );
          },
        ),
      ),
    );
  }


  Future<void> _deleteAlarm(String alarmGroupId) async {
    setState(() {
      isLoadingDelete = true;
    });

    try {

      // STEP 1 : Get alarm details before deleting
      final alarmDetails =
      await AlarmController().getAlarmDetails(alarmGroupId);

      int? hour;
      int? minute;

      if (alarmDetails != null &&
          alarmDetails["status"] == true) {

        final data = alarmDetails["data"];

        final time = data["alerm_time"].toString().split(":");

        hour = int.parse(time[0]);
        minute = int.parse(time[1]);
      }

      // STEP 2 : Delete from backend
      final result =
      await AlarmController().deleteAlarm(alarmGroupId);

      if (result != null && result["success"] == true) {

        // STEP 3 : Delete from watch
        if (hour != null && minute != null) {
          await ClingBleService.deleteMedsReminder(
            hour: hour,
            minute: minute,
          );

          //print("Watch reminder deleted : $hour:$minute");
          print("========== DELETE DETAILS ==========");
          print("Deleted Alarm");
          print("Hour   : $hour");
          print("Minute : $minute");

// Load updated watch reminders
          final updatedJson = await ClingBleService.loadMedsAlarmsFromNative();
          final updatedList = jsonDecode(updatedJson);

          print("Remaining Watch Reminders (${updatedList.length})");
          print(const JsonEncoder.withIndent('  ').convert(updatedList));

// Verify deletion
          final stillExists = updatedList.any((alarm) =>
          alarm["hour"] == hour &&
              alarm["minute"] == minute);

          if (stillExists) {
            print("❌ Delete Failed - Reminder still exists on watch.");
          } else {
            print("✅ Delete Successful - Reminder removed from watch.");
          }

          print("====================================");
        }

        Fluttertoast.showToast(
          msg: result["message"],
          backgroundColor: Colors.black,
          textColor: Colors.white,
        );

        Get.to(() => MedsAlarmScreen());

      } else {

        Fluttertoast.showToast(
          msg: result?["message"] ?? "Delete failed",
        );
      }

    } catch (e) {

      print(e);

    } finally {

      if (mounted) {
        setState(() {
          isLoadingDelete = false;
        });
      }
    }
  }



  Future<void> saveAlarm() async {

    if (_medicines.isEmpty) {
      Fluttertoast.showToast(
        msg: "Please select at least one medicine",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    // Validate selected days
    if (_selectedDays.isEmpty) {
      Fluttertoast.showToast(
        msg: "Please select at least one day",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    setState(() {
      _isSaving = true;

    });
    // Convert to 24-hour format
    int hour24;
    if (_isAm) {
      hour24 = _hour == 12 ? 0 : _hour;
    } else {
      hour24 = _hour == 12 ? 12 : _hour + 12;
    }

    //Limit check for watch reminders (max 25)
    try {
      final jsonStr = await ClingBleService.loadMedsAlarmsFromNative();
      List<dynamic> list = jsonDecode(jsonStr);
      int index = list.indexWhere((alarm) =>
          alarm["hour"] == hour24 &&
          alarm["minute"] == _minute);
      if (index == -1 && list.length >= 25) {
        Fluttertoast.showToast(
          msg: "The watch can store a maximum of 25 medication remainders. Please delete an existing remainder first.",
          backgroundColor: Colors.black,
          textColor: Colors.white,
        );
        return; // Block save
      }
    } catch (e) {
      print("Error checking reminder limits: $e");
    }

    final prefs = await SharedPreferences.getInstance();

    String userId = prefs.getString("user_id") ?? "";

    // Medicine IDs
    // List<int> medicineIds =
    // _medicines.map((e) => e.id!).toList();
    List<int> medicineIds = List<int>.from(_selectedMedicineIds);
    // Selected weekdays
    List<int> weekdays =
    _selectedDays.toList()..sort();

    String alarmTime =
        "${hour24.toString().padLeft(2, '0')}:${_minute.toString().padLeft(2, '0')}";

    String startDate =
    DateFormat("yyyy-MM-dd").format(DateTime.now());

    print("medicineids:$medicineIds");
    print("weekdays:$weekdays");
    print("alarm time:$alarmTime");
    print("starttime:$startDate");
    // Map<String, dynamic> response =
    // await AlarmController().addAlarm(data);
    Map<String, dynamic> response = await AlarmController().addAlarm(
      userId: userId,
      medicineIds: medicineIds,
      weekdays: weekdays,
      alarmTime: alarmTime,
      startDate: startDate,
    );

    if (response["status"] == true) {

      // ================= WATCH MEDICATION REMINDER =================
      int hour24 = _isAm
          ? (_hour == 12 ? 0 : _hour)
          : (_hour == 12 ? 12 : _hour + 12);

      int weekdayBitmask = 0;
      for (int day in _selectedDays) {
        weekdayBitmask |= (1 << day);
      }

      try {
        final jsonStr = await ClingBleService.loadMedsAlarmsFromNative();
        List<dynamic> list = jsonDecode(jsonStr);


        Map<String, dynamic> newAlarm = {
          "alarmGroupId": response["alarm_group_id"],
          'hour': hour24,
          'minute': _minute,
          'weekday': weekdayBitmask,
          'isEnable': true,
          'medicines': _medicines.map((m) => {
            'id': m.id,
            'name': m.medsName,
            'dosage': m.dosage,
            'remaining': m.currentInventory,
          }).toList(),
        };

        int index = list.indexWhere((alarm) =>
        alarm["hour"] == hour24 &&
            alarm["minute"] == _minute);

        if (index != -1) {
          list[index] = newAlarm;
        } else {
          list.add(newAlarm);
        }

        print("Reminder count: ${list.length}");
        print(jsonEncode(list));
        print("Medicine count: ${_medicines.length}");

        print("FINAL WATCH JSON");
        print(const JsonEncoder.withIndent("  ").convert(list));

        await ClingBleService.saveMedsAlarmsToNative(
          jsonEncode(list),
        );

        await _loadSavedReminders();

        print("✅ Medication reminder synced to watch");
      } catch (e) {
        print("❌ Failed to sync medication reminder to watch: $e");
      }

      finally {
        if (mounted) {
          setState(() {
            _isSaving = false;
          });
        }
      }
      // ================= END WATCH REMINDER =================

      final String message =
          response['message']?.toString() ?? "Alarm saved successfully";

      Fluttertoast.showToast(
        msg: message,
        backgroundColor: Colors.black,
        textColor: Colors.white,
      );

      await LocalMedicineStorage.clearMedicines();
      Get.to(() => MedsAlarmScreen());

    } else {
      Fluttertoast.showToast(
        msg: response["message"],
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }


  Future<void> updateAlarm() async {

    if (_medicines.isEmpty) {
      Fluttertoast.showToast(
        msg: "Please select at least one medicine",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    // Validate selected days
    if (_selectedDays.isEmpty) {
      Fluttertoast.showToast(
        msg: "Please select at least one day",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }


    setState(() {
      _isupdating = true;
    });

    try {
      // Convert to 24-hour format
      int hour24;
      if (_isAm) {
        hour24 = _hour == 12 ? 0 : _hour;
      } else {
        hour24 = _hour == 12 ? 12 : _hour + 12;
      }

      //Limit check for watch reminders (max 25)
      try {
        final jsonStr = await ClingBleService.loadMedsAlarmsFromNative();
        List<dynamic> list = jsonDecode(jsonStr);
        int index = list.indexWhere((alarm) =>
        alarm["hour"] == hour24 &&
            alarm["minute"] == _minute);
        if (index == -1 && list.length >= 25) {
          Fluttertoast.showToast(
            msg: "The watch can store a maximum of 25 medication reminders. Please delete an existing reminder first.",
            backgroundColor: Colors.black,
            textColor: Colors.white,
          );
          return; // Block save
        }
      } catch (e) {
        print("Error checking reminder limits: $e");
      }

      final prefs = await SharedPreferences.getInstance();
      String userId = prefs.getString("user_id") ?? "";

      // Medicine IDs
      //List<int> medicineIds = _medicines.map((e) => e.id!).toList();
      List<int> medicineIds = List<int>.from(_selectedMedicineIds);
      // Selected weekdays
      List<int> weekdays = _selectedDays.toList()..sort();

      String alarmTime =
          "${hour24.toString().padLeft(2, '0')}:${_minute.toString().padLeft(2, '0')}";

      String startDate =
      DateFormat("yyyy-MM-dd").format(DateTime.now());

      print("medicineids update:$medicineIds");
      print("weekdays:$weekdays");
      print("alarm time:$alarmTime");
      print("starttime:$startDate");

      Map<String, dynamic> response = await AlarmController().updateAlarm(
        userId: userId,
        medicineIds: medicineIds,
        weekdays: weekdays,
        alarmTime: alarmTime,
        startDate: startDate,
        alarmgroupid: widget.alarmgroupid,
      );

      if (response["status"] == true) {

        // ================= WATCH MEDICATION REMINDER =================
        try {

          List<dynamic> watchList = [];

          final jsonStr = await ClingBleService.loadMedsAlarmsFromNative();
          watchList = jsonDecode(jsonStr);

          print("WATCH BEFORE UPDATE");
          print(const JsonEncoder.withIndent("  ").convert(watchList));



          watchList.removeWhere(
                (alarm) => alarm["alarmGroupId"] == widget.alarmgroupid,
          );

          //---------------------------------------------------------
          // WEEKDAY BITMASK
          //---------------------------------------------------------

          int weekdayBitmask = 0;

          for (final day in _selectedDays) {
            weekdayBitmask |= (1 << day);
          }



          Map<String, dynamic> newAlarm = {
           // "alarmGroupId": response["alarm_group_id"], // IMPORTANT
            "alarmGroupId": widget.alarmgroupid,
            "hour": hour24,
            "minute": _minute,
            "weekday": weekdayBitmask,
            "isEnable": true,
            "medicines": _medicines.map((m) => {
              "id": m.id,
              "name": m.medsName,
              "dosage": m.dosage,
              "remaining": m.currentInventory,
            }).toList(),
          };

          watchList.add(newAlarm);

          print("WATCH AFTER UPDATE");
          print(const JsonEncoder.withIndent("  ").convert(watchList));

          await ClingBleService.saveMedsAlarmsToNative(
              jsonEncode(watchList));

          await _loadSavedReminders();

          print("Medication reminder updated.");

        } catch (e) {
          print(e);
        }



        final String message =
            response['message']?.toString() ??
                "Alarm Updated successfully";

        Fluttertoast.showToast(
          msg: message,
          backgroundColor: Colors.black,
          textColor: Colors.white,
        );

        await LocalMedicineStorage.clearMedicines();
        Get.to(() => MedsAlarmScreen());
      } else {
        Fluttertoast.showToast(
          msg: response["message"],
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      print("Error updating alarm: $e");

      Fluttertoast.showToast(
        msg: "An error occurred while updating the alarm.",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isupdating = false;
        });
      }
    }
  }

  Future<void> _loadSavedReminders() async {
    try {
      final jsonStr = await ClingBleService.loadMedsAlarmsFromNative();
      setState(() {
        _savedReminders = jsonDecode(jsonStr);
      });
    } catch (e) {
      print("Error loading saved reminders: $e");
    }
  }


  void _parseReminderTime(String timeStr) {
    try {
      final parts = timeStr.split(':');
      if (parts.length == 2) {
        int rawHour = int.parse(parts[0]);
        _minute = int.parse(parts[1]);
        if (rawHour >= 12) {
          _isAm = false;
          _hour = rawHour == 12 ? 12 : rawHour - 12;
        } else {
          _isAm = true;
          _hour = rawHour == 0 ? 12 : rawHour;
        }
      }
    } catch (e) {
      // Fallback defaults on parse error
      _hour = 8;
      _minute = 30;
      _isAm = true;
    }


  }

  Future<bool> _onWillPop() async {
    //Get.to(()=>MedsAlarmScreen());
    Get.back();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery
        .of(context)
        .size;

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor:  Color(0xFFF9FBFD),
        body: SafeArea(
          child: Column(
            children: [
              AppHeader(
                title: AppText.notification_heading,
                onBackPressed: _onWillPop,
              ),
              Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),
              _isLoading?Center(
                child: CircularProgressIndicator(),
              ):Expanded(
                child: SingleChildScrollView(
                  physics: BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle(AppText.weekdays),
                      SizedBox(height: 12),
                      WeekdaysSelector(
                        selectedDays: _selectedDays,
                        onChanged: (days) {
                          setState(() {
                            _selectedDays = days;
                          });
                        },
                      ),
                      SizedBox(height: 28),
                      _buildSectionTitle(AppText.time_to_remind),
                      SizedBox(height: 12),
                      TimeToRemindPicker(
                        initialHour: _hour,
                        initialMinute: _minute,
                        initialIsAm: _isAm,
                        onChanged: (h, m, am) {
                          setState(() {
                            _hour = h;
                            _minute = m;
                            _isAm = am;
                          });
                        },
                      ),
                      SizedBox(height: 28),
                      _buildSectionTitle(AppText.choose_meds),
                      const SizedBox(height: 12),

                      _isLoading
                          ? const Center(
                        child: CircularProgressIndicator(),
                      )
                          : _buildMedicineDropdown(),

                      const SizedBox(height: 16),

                      // AddGuardianButton(
                      //   text: AppText.add_new_meds,
                      //   onPressed: () {
                      //     Get.to(
                      //           () => AddNewMedsScreen(
                      //         isUpdate: false,
                      //         alarmgroupid: widget.alarmgroupid,
                      //       ),
                      //     );
                      //   },
                      // ),
                      // _buildSectionTitle(AppText.choose_meds),
                      // SizedBox(height: 12),
                      // _isLoading
                      //     ? const Center(child: CircularProgressIndicator())
                      //     : Column(
                      //   children: _medicines.map((medicine) {
                      //     return _buildMedicationCard(
                      //       medicine.id!,
                      //       medicine.medsName!,
                      //       "${medicine.dosage} mg",
                      //       "${medicine.currentInventory} pills",
                      //       medicine.medicineImage,
                      //       //medicine.medicineImage!,
                      //     );
                      //   }).toList(),
                      // ),
                      // SizedBox(height: 16),
                      // AddGuardianButton(
                      //   text: AppText.add_new_meds,
                      //   onPressed: () {
                      //     Get.to(() =>  AddNewMedsScreen(isUpdate: false,alarmgroupid:widget.alarmgroupid));
                      //   },
                      // ),
                      _medicines.isNotEmpty?
                      _isSaving == true
                          ?Center(child: Image.asset(
                        Appimages.applogo,
                        height: size.height * 0.07,
                        fit: BoxFit.contain,
                      ),):
                      _isupdating == true
                          ?Center(child: Image.asset(
                        Appimages.applogo,
                        height: size.height * 0.07,
                        fit: BoxFit.contain,
                      ),):
                      MedsSaveButton(
                        text: "Save",
                        onPressed: (){
                          if(widget.alarmgroupid==""){
                          saveAlarm();
                          }else{
                            updateAlarm();
                          }

                        },
                      ):SizedBox(),
                       SizedBox(height: 28),
                      widget.alarmgroupid != ""
                          ? isLoadingDelete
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
                          onPressed: (){
                            _deleteAlarm(widget.alarmgroupid);
                          },
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          label: const Text(
                            "Delete Alarm",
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
                      widget.alarmgroupid != ""?SizedBox(height: 24):SizedBox(),
                      // _buildSectionTitle("Saved Medication Reminders"),
                      // const SizedBox(height: 12),
                      // _savedReminders.isEmpty
                      //     ? const Text(
                      //         "No medication reminders set on the watch.",
                      //         style: TextStyle(color: Colors.grey, fontSize: 14),
                      //       )
                      //     : Column(
                      //         children: _savedReminders.map((reminder) {
                      //           return _buildSavedReminderRow(reminder as Map<String, dynamic>);
                      //         }).toList(),
                      //       ),
                      //_buildSaveButton(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Apptextstyle.s18wbctitle,
      // style:  TextStyle(
      //   fontFamily: "Inter",
      //   fontSize: 18,
      //   fontWeight: FontWeight.w600,
      //   color: AppColors.d_appbar,
      // ),
    );
  }
  Widget _buildMedicationCard(
      int id,
      String name,
      String dosage,
      String remaining,
      String? image,
      ) {
    print("remaing:$remaining");
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        print("medid:$id");
        Get.to(
              () => AddNewMedsScreen(
            isUpdate: true,
                //id: 537,

                 id: id,
                alarmgroupid:widget.alarmgroupid,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            buildMedicineImage(image),
            //_buildPillIcon(image),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: Apptextstyle.s14w700ctablet.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dosage,
                    style: Apptextstyle.s14wbcdosage.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            if(remaining!="0.00 pills"&&remaining!="0 pills"&&remaining!="0.0 pills")
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "REMAIN",
                  style: Apptextstyle.s14wbcdosage.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  remaining,
                  style: Apptextstyle.s14w700ctablet.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildPillIcon() {
    return SizedBox(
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
              child: _pickedImagePath != null
                  ? Image.file(
                File(_pickedImagePath!),
                fit: BoxFit.cover,
              )
                  : const Icon(
                Icons.medication,
                color: AppColors.d_appbar,
                size: 34,
              ),
            ),
          ),
        ],
      ),
    );
  }


  // Widget _buildPillIcon(String? imageUrl) {
  //   return Container(
  //     width: 64,
  //     height: 64,
  //     decoration: BoxDecoration(
  //       borderRadius: BorderRadius.circular(18),
  //       gradient: const LinearGradient(
  //         begin: Alignment.topCenter,
  //         end: Alignment.bottomCenter,
  //         colors: [
  //           Color(0xFF122033),
  //           Color(0xFF26364D),
  //         ],
  //       ),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.black.withOpacity(0.18),
  //           blurRadius: 12,
  //           offset: const Offset(0, 6),
  //         ),
  //       ],
  //     ),
  //     child: Center(
  //       child: Container(
  //         // width: 38,
  //         // height: 38,
  //         decoration: BoxDecoration(
  //           shape: BoxShape.circle,
  //           boxShadow: [
  //             BoxShadow(
  //               color: Colors.black.withOpacity(0.25),
  //               blurRadius: 8,
  //               offset: const Offset(0, 4),
  //             ),
  //           ],
  //         ),
  //         child: ClipOval(
  //           child: imageUrl != null && imageUrl.isNotEmpty
  //               ? CachedNetworkImage(
  //             imageUrl: imageUrl,
  //             fit: BoxFit.cover,
  //             placeholder: (context, url) => const Center(
  //               child: SizedBox(
  //                 width: 18,
  //                 height: 18,
  //                 child: CircularProgressIndicator(strokeWidth: 2),
  //               ),
  //             ),
  //             errorWidget: (context, url, error) => Image.asset(
  //               Appimages.tablet,
  //               fit: BoxFit.contain,
  //             ),
  //           )
  //               : Image.asset(
  //             Appimages.tablet,
  //             fit: BoxFit.contain,
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }



  // Future<void> _saveMedsReminder() async {
  //   // 1. Calculate 24h hour and minute
  //   int hour24 = _isAm ? (_hour == 12 ? 0 : _hour) : (_hour == 12 ? 12 : _hour + 12);
  //
  //   int weekdayBitmask = 0;
  //   for (int day in _selectedDays) {
  //     weekdayBitmask |= (1 << day);
  //   }
  //
  //
  //   try {
  //     final jsonStr = await ClingBleService.loadMedsAlarmsFromNative();
  //     List<dynamic> list = jsonDecode(jsonStr);
  //
  //     Map<String, dynamic> newAlarm = {
  //       'id': widget.reminder != null ? widget.reminder.hashCode : DateTime.now().millisecondsSinceEpoch,
  //       'hour': hour24,
  //       'minute': _minute,
  //       'weekday': weekdayBitmask,
  //       'isEnable': true,
  //       'medicines': _medicines.map((m) => {
  //         'id': m.id,
  //         'name': m.medsName,
  //         'dosage': m.dosage,
  //         'remaining': m.currentInventory,
  //       }).toList(),
  //     };
  //
  //     if (widget.reminder != null) {
  //       int idx = list.indexWhere((x) => x['hour'] == _parseRawHour(widget.reminder!.time) && x['minute'] == _parseRawMinute(widget.reminder!.time));
  //       if (idx != -1) {
  //         list[idx] = newAlarm;
  //       } else {
  //         list.add(newAlarm);
  //       }
  //     } else {
  //       list.add(newAlarm);
  //     }
  //
  //     await ClingBleService.saveMedsAlarmsToNative(jsonEncode(list));
  //     await _loadSavedReminders();
  //
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text("Medication reminder saved to watch")),
  //     );
  //   } catch (e) {
  //     print("Error saving meds reminder: $e");
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text("Failed to save reminder to watch")),
  //     );
  //   }
  // }
  Widget _buildMedicineDropdown() {
    final selectedMedicines = _medicines.where((medicine) {
      return medicine.id != null &&
          _selectedMedicineIds.contains(medicine.id);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ==============================
        // DROPDOWN FIELD
        // ==============================
        GestureDetector(
          onTap: () {
            setState(() {
              _isMedicineDropdownOpen = !_isMedicineDropdownOpen;
            });
          },
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(
              minHeight: 58,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFBFC1C7),
                width: 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ==========================
                // SELECTED MEDICINE CHIPS
                // ==========================
                // Expanded(
                //   child: selectedMedicines.isEmpty
                //       ? Text(
                //     'Choose Medications',
                //     style: TextStyle(
                //       fontSize: 14,
                //       color: Colors.grey.shade600,
                //       fontWeight: FontWeight.w400,
                //     ),
                //   )
                //       : Wrap(
                //     spacing: 8,
                //     runSpacing: 6,
                //     children: selectedMedicines.map((medicine) {
                //       return Container(
                //         padding: const EdgeInsets.symmetric(
                //           horizontal: 12,
                //           vertical: 7,
                //         ),
                //         decoration: BoxDecoration(
                //           color: const Color(0xFFF0F1F6),
                //           borderRadius: BorderRadius.circular(8),
                //         ),
                //         child: Row(
                //           mainAxisSize: MainAxisSize.min,
                //           children: [
                //             Text(
                //               medicine.medsName ?? '',
                //               style: const TextStyle(
                //                 fontSize: 14,
                //                 color: Color(0xFF33343A),
                //                 fontWeight: FontWeight.w400,
                //               ),
                //             ),
                //             const SizedBox(width: 6),
                //
                //             GestureDetector(
                //               onTap: () {
                //                 setState(() {
                //                   _selectedMedicineIds
                //                       .remove(medicine.id);
                //                 });
                //               },
                //               child: const Icon(
                //                 Icons.close,
                //                 size: 17,
                //                 color: Color(0xFF33343A),
                //               ),
                //             ),
                //           ],
                //         ),
                //       );
                //     }).toList(),
                //   ),
                // ),
                Expanded(
                  child: selectedMedicines.isEmpty
                      ? Text(
                    'Choose Medications',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w400,
                    ),
                  )
                      : Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: selectedMedicines.map((medicine) {
                      return ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 180,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F1F6),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  medicine.medsName ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF33343A),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedMedicineIds.remove(medicine.id);
                                  });
                                },
                                child: const Icon(
                                  Icons.close,
                                  size: 17,
                                  color: Color(0xFF33343A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(width: 8),

                // ==========================
                // ARROW
                // ==========================
                AnimatedRotation(
                  turns: _isMedicineDropdownOpen ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.keyboard_arrow_down,
                    size: 24,
                    color: Color(0xFF66686D),
                  ),
                ),
              ],
            ),
          ),
        ),

        // ==============================
        // DROPDOWN LIST
        // ==============================
        if (_isMedicineDropdownOpen)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFE1E1E5),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // ==========================
                // MEDICINE ITEMS
                // ==========================
                ..._medicines.map((medicine) {
                  final bool isSelected =
                      medicine.id != null &&
                          _selectedMedicineIds.contains(medicine.id);

                  return InkWell(
                    // onTap: () {
                    //   setState(() {
                    //     if (medicine.id == null) return;
                    //
                    //     // Single selection
                    //     _selectedMedicineIds.clear();
                    //     _selectedMedicineIds.add(medicine.id!);
                    //
                    //     // Close dropdown after selecting
                    //     _isMedicineDropdownOpen = false;
                    //   });
                    // },
                    onTap: () {
                      setState(() {
                        if (medicine.id == null) return;

                        if (isSelected) {
                          _selectedMedicineIds.remove(medicine.id);
                        } else {
                          _selectedMedicineIds.add(medicine.id!);
                        }
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      child: Row(
                        children: [
                          // ========================
                          // CHECK CIRCLE
                          // ========================
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 21,
                            height: 21,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? const Color(0xFF3C6687)
                                  : Colors.transparent,
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF3C6687)
                                    : const Color(0xFFB8BBC2),
                                width: 1.5,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.white,
                            )
                                : null,
                          ),

                          const SizedBox(width: 12),

                          // ========================
                          // MEDICINE DETAILS
                          // ========================
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  medicine.medsName ?? '',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Color(0xFF33343A),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${medicine.dosage ?? 0}mg • '
                                      '${medicine.currentInventory ?? 0} pills',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF8A8B91),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),

                // ==============================
                // DIVIDER
                // ==============================
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFE6E6E8),
                ),

              ],
            ),
          ),
      ],
    );
  }
  Future<void> _deleteSavedReminder(Map<String, dynamic> alarmToDelete) async {
    try {
      final jsonStr = await ClingBleService.loadMedsAlarmsFromNative();
      List<dynamic> list = jsonDecode(jsonStr);

      list.removeWhere((alarm) =>
          alarm['hour'] == alarmToDelete['hour'] &&
          alarm['minute'] == alarmToDelete['minute']);

      await ClingBleService.saveMedsAlarmsToNative(jsonEncode(list));

      setState(() {
        _savedReminders = list;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Medication reminder removed")),
      );
    } catch (e) {
      print("Error deleting meds reminder: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to delete reminder")),
      );
    }
  }

  Widget _buildSavedReminderRow(Map<String, dynamic> reminder) {
    final int hour = reminder['hour'] ?? 0;
    final int minute = reminder['minute'] ?? 0;
    final int weekdayBitmask = reminder['weekday'] ?? 0;
    final List<dynamic> medicines = reminder['medicines'] ?? [];

    final String isAmStr = hour < 12 ? "AM" : "PM";
    final int hour12 = hour % 12 == 0 ? 12 : hour % 12;
    final String timeStr = "${hour12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $isAmStr";

    String daysStr = "";
    if (weekdayBitmask == 127) {
      daysStr = "Everyday";
    } else if (weekdayBitmask == 0) {
      daysStr = "No days selected";
    } else {
      final List<String> shortDays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
      final List<String> selectedList = [];
      for (int i = 0; i < 7; i++) {
        if ((weekdayBitmask & (1 << i)) != 0) {
          selectedList.add(shortDays[i]);
        }
      }
      daysStr = selectedList.join(", ");
    }

    final List<String> medsNames = medicines.map((m) => m['name'] as String? ?? "Meds").toList();
    final String medsStr = medsNames.isEmpty ? "No medication" : medsNames.join(", ");

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.alarm, color: AppColors.d_appbar, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  timeStr,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Days: $daysStr",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "Medications: $medsStr",
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.d_appbar,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: () async {
              await _deleteSavedReminder(reminder);
            },
          ),
        ],
      ),
    );
  }

  int _parseRawHour(String timeStr) {
    try {
      return int.parse(timeStr.split(':')[0]);
    } catch (_) {
      return 8;
    }
  }

  int _parseRawMinute(String timeStr) {
    try {
      return int.parse(timeStr.split(':')[1]);
    } catch (_) {
      return 30;
    }
  }
}

// Weekdays bubble selector widget
class WeekdaysSelector extends StatelessWidget {
  final Set<int> selectedDays;
  final ValueChanged<Set<int>> onChanged;

  const WeekdaysSelector({
    Key? key,
    required this.selectedDays,
    required this.onChanged,
  }) : super(key: key);

  static const List<String> _dayLabels = ["S", "M", "T", "W", "T", "F", "S"];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        final isSelected = selectedDays.contains(index);
        return GestureDetector(
          onTap: () {
            final newSelected = Set<int>.from(selectedDays);
            if (isSelected) {
              newSelected.remove(index);
            } else {
              newSelected.add(index);
            }
            onChanged(newSelected);
          },
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.d_appbar : Colors.white,
              shape: BoxShape.circle,
              border: isSelected
                  ? null
                  : Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.d_appbar.withOpacity(0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      )
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              _dayLabels[index],
              style: Apptextstyle.s14wbcothers1.copyWith(
                color: isSelected ? Colors.white : const Color(0xFF94A3B8),
              ),
            ),
          ),
        );
      }),
    );
  }
}





















