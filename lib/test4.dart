//
// import 'dart:convert';
// import 'dart:io';
// import 'dart:ui';
// import 'package:azpire_new/Controller/alarm_controller.dart';
// import 'package:azpire_new/cling_ble_service.dart';
// import 'package:azpire_new/View/add_new_meds_screen.dart';
// import 'package:azpire_new/View/meds_alarm_screen.dart'
//     hide DashedCirclePainter;
// import 'package:azpire_new/local_storage/local_storage.dart';
// import 'package:azpire_new/utils/app_color.dart';
// import 'package:azpire_new/utils/appimages.dart';
// import 'package:azpire_new/utils/apptext.dart';
// import 'package:azpire_new/utils/apptextstyle.dart';
// import 'package:azpire_new/widgets/add_guardian_button.dart';
// import 'package:azpire_new/widgets/meds_save_button.dart';
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:azpire_new/widgets/appheader.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../Controller/medicine_controller.dart';
// import '../Model/medicine_model.dart';
// import '../widgets/time_remainder_picker.dart';
// import 'package:azpire_new/widgets/dash_circle.dart';
//
// class NudgesScreen extends StatefulWidget {
//   //final MedicationReminder? reminder;
//   String ?alarmgroupid;
//   NudgesScreen({Key? key, this. alarmgroupid, }) : super(key: key);
//
//   @override
//   State<NudgesScreen> createState() => _NudgesScreenState();
// }
//
// class _NudgesScreenState extends State<NudgesScreen> {
//   Set<int> _selectedDays = {}; // Monday through Friday by default
//   late int _hour;
//   late int _minute;
//   late bool _isAm;
//   String? imageUrl;
//
//   String? _pickedImagePath;
//   List<MedicinelistModel> _medicines = [];
//   bool _isLoading = false;
//   List<dynamic> _savedReminders = [];
//   bool isLoadingDelete =false;
//   void initState() {
//     super.initState();
//     loadMedicines();
//     //_fetchMedicineData();
//     final now = DateTime.now();
//
//     _hour = now.hour % 12;
//     if (_hour == 0) {
//       _hour = 12;
//     }
//
//     _minute = now.minute;
//     _isAm = now.hour < 12;
//   }
//
//   Future<void> loadMedicines() async {
//     final medicine = await LocalMedicineStorage.getMedicines();
//     print("medicine:$medicine");
//     setState(() {
//       _medicines = medicine.map((e) => MedicinelistModel(
//         id: e.id ?? 0,
//         medsName: e.medsName ?? "",
//         dosage: e.dosage?.toString() ?? "",
//         currentInventory: e.currentInventory?.toString() ?? "0",
//         medicineImage: e.medicineimage,
//       )).toList();
//     });
//   }
//   Future<void> _deleteAlarm(int id) async {
//     setState(() {
//       isLoadingDelete = true;
//     });
//
//     try {
//       final result = await AlarmController().deleteAlarm(id);
//
//       if (result != null && result["status"] == true) {
//         print("Alarm deleted successfully");
//         Fluttertoast.showToast(
//           msg: result["message"],
//           backgroundColor: Colors.black,
//           textColor: Colors.white,
//         );
//         Get.to(()=>MedsAlarmScreen());
//       } else {
//         Fluttertoast.showToast(
//           msg: result?["message"] ?? "Delete failed",
//           backgroundColor: Colors.black,
//           textColor: Colors.white,
//         );
//         print(result?["message"] ?? "Delete failed");
//       }
//     } catch (e) {
//       Fluttertoast.showToast(
//         msg: "Something went wrong",
//         backgroundColor: Colors.red,
//         textColor: Colors.white,
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           isLoadingDelete = false;
//         });
//       }
//     }
//   }
//
//   // Widget buildMedicineImage(String image) {
//   //   if (image.isEmpty) {
//   //     return const Icon(Icons.medication);
//   //   }
//   //
//   //   if (image.startsWith("http")) {
//   //     return CachedNetworkImage(imageUrl: image);
//   //   }
//   //
//   //   return Image.file(
//   //     File(image),
//   //     fit: BoxFit.cover,
//   //   );
//   // }
//   Widget buildMedicineImage(String image) {
//     if (image.isEmpty) {
//       return   SizedBox(
//         width: 54,
//         height: 54,
//         child: Stack(
//           alignment: Alignment.center,
//           children: [
//             // Dashed Circle
//             CustomPaint(
//               size: const Size(90, 90),
//               painter: DashedCirclePainter(
//                 color: AppColors.d_appbar,
//                 strokeWidth: 2,
//                 dashes: 30,
//               ),
//             ),
//             Container(
//               width: 54,
//               height: 54,
//               decoration: const BoxDecoration(
//                 shape: BoxShape.circle,
//               ),
//               child: ClipOval(
//                 child:
//                 const Icon(
//                   Icons.medication,
//                   size: 34,
//                   color: AppColors.d_appbar,
//                 ),
//               ),
//             )
//           ],
//         ),
//       );
//
//     }
//
//     if (image.startsWith("http")) {
//       return   SizedBox(
//         width: 54,
//         height: 54,
//         child: Stack(
//           alignment: Alignment.center,
//           children: [
//             // Dashed Circle
//             CustomPaint(
//               size: const Size(90, 90),
//               painter: DashedCirclePainter(
//                 color: AppColors.d_appbar,
//                 strokeWidth: 2,
//                 dashes: 30,
//               ),
//             ),
//             Container(
//               width: 54,
//               height: 54,
//               decoration: const BoxDecoration(
//                 shape: BoxShape.circle,
//               ),
//               child: ClipOval(
//                 child: image != null && image.isNotEmpty
//                     ? CachedNetworkImage(
//                   imageUrl: image,
//                   fit: BoxFit.cover,
//                   placeholder: (context, url) => const Center(
//                     child: SizedBox(
//                       width: 18,
//                       height: 18,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2,
//                       ),
//                     ),
//                   ),
//                   errorWidget: (context, url, error) =>
//                   const Icon(
//                     Icons.medication,
//                     size: 34,
//                     color: AppColors.d_appbar,
//                   ),
//                 )
//                     : const Icon(
//                   Icons.medication,
//                   size: 34,
//                   color: AppColors.d_appbar,
//                 ),
//               ),
//             )
//           ],
//         ),
//       );
//
//
//       // CachedNetworkImage(imageUrl: image);
//     }
//
//     return Image.file(
//       File(image),
//       fit: BoxFit.cover,
//     );
//   }
//
//   // @override
//   // void initState() {
//   //   super.initState();
//   //   _fetchMedicineData();
//   //   _loadSavedReminders();
//   //   if (widget.reminder != null) {
//   //     _parseReminderTime(widget.reminder!.time);
//   //     _loadSelectedDaysFromSavedAlarm();
//   //   } else {
//   //     final now = DateTime.now();
//   //     _hour = now.hour % 12;
//   //     if (_hour == 0) {
//   //       _hour = 12;
//   //     }
//   //     _minute = now.minute;
//   //     _isAm = now.hour < 12;
//   //   }
//   // }
//
//   Future<void> saveAlarm() async {
//
//     final prefs = await SharedPreferences.getInstance();
//
//     String userId = prefs.getString("user_id") ?? "";
//
//     // Medicine IDs
//     List<int> medicineIds =
//     _medicines.map((e) => e.id!).toList();
//
//     // Selected weekdays
//     List<int> weekdays =
//     _selectedDays.toList()..sort();
//
//     // Convert to 24-hour format
//     int hour24;
//
//     if (_isAm) {
//       hour24 = _hour == 12 ? 0 : _hour;
//     } else {
//       hour24 = _hour == 12 ? 12 : _hour + 12;
//     }
//
//     String alarmTime =
//         "${hour24.toString().padLeft(2, '0')}:${_minute.toString().padLeft(2, '0')}";
//
//     String startDate =
//     DateFormat("yyyy-MM-dd").format(DateTime.now());
//
//     print("medicineids:$medicineIds");
//     print("weekdays:$weekdays");
//     print("alarm time:$alarmTime");
//     print("starttime:$startDate");
//     // Map<String, dynamic> response =
//     // await AlarmController().addAlarm(data);
//     Map<String, dynamic> response = await AlarmController().addAlarm(
//       userId: userId,
//       medicineIds: medicineIds,
//       weekdays: weekdays,
//       alarmTime: alarmTime,
//       startDate: startDate,
//     );
//     // if (response["status"] == true) {
//     //   final String message =
//     //       response['message']?.toString() ?? "Alarm saved successfully";
//     //
//     //   Fluttertoast.showToast(
//     //     msg: message,
//     //     backgroundColor: Colors.black,
//     //     textColor: Colors.white,
//     //   );
//     //
//     //   await LocalMedicineStorage.clearMedicines();
//     //   Get.to(()=>MedsAlarmScreen());
//     // }
//     //
//     // else {
//     //   Fluttertoast.showToast(
//     //     msg: response["message"],
//     //     backgroundColor: Colors.black,
//     //     textColor: Colors.white,
//     //   );
//     // }
//     if (response["status"] == true) {
//
//       // ================= WATCH MEDICATION REMINDER =================
//       int hour24 = _isAm
//           ? (_hour == 12 ? 0 : _hour)
//           : (_hour == 12 ? 12 : _hour + 12);
//
//       int weekdayBitmask = 0;
//       for (int day in _selectedDays) {
//         weekdayBitmask |= (1 << day);
//       }
//
//       try {
//         final jsonStr = await ClingBleService.loadMedsAlarmsFromNative();
//         List<dynamic> list = jsonDecode(jsonStr);
//
//         // Map<String, dynamic> newAlarm = {
//         //  // 'id': DateTime.now().millisecondsSinceEpoch,
//         //   'hour': hour24,
//         //   'minute': _minute,
//         //   'weekday': weekdayBitmask,
//         //   'isEnable': true,
//         //   'medicines': _medicines.map((m) => {
//         //     'id': m.id,
//         //     'name': m.medsName,
//         //     'dosage': m.dosage,
//         //     'remaining': m.currentInventory,
//         //   }).toList(),
//         // };
//
//         //list.add(newAlarm);
//
//         Map<String, dynamic> newAlarm = {
//           'hour': hour24,
//           'minute': _minute,
//           'weekday': weekdayBitmask,
//           'isEnable': true,
//           'medicines': _medicines.map((m) => {
//             'id': m.id,
//             'name': m.medsName,
//             'dosage': m.dosage,
//             'remaining': m.currentInventory,
//           }).toList(),
//         };
//
//         int index = list.indexWhere((alarm) =>
//         alarm["hour"] == hour24 &&
//             alarm["minute"] == _minute);
//
//         if (index != -1) {
//           list[index] = newAlarm;
//         } else {
//           list.add(newAlarm);
//         }
//
//         print("Reminder count: ${list.length}");
//         print(jsonEncode(list));
//         print("Medicine count: ${_medicines.length}");
//
//         await ClingBleService.saveMedsAlarmsToNative(
//           jsonEncode(list),
//         );
//
//         await _loadSavedReminders();
//
//         print("✅ Medication reminder synced to watch");
//       } catch (e) {
//         print("❌ Failed to sync medication reminder to watch: $e");
//       }
//       // ================= END WATCH REMINDER =================
//
//       final String message =
//           response['message']?.toString() ?? "Alarm saved successfully";
//
//       Fluttertoast.showToast(
//         msg: message,
//         backgroundColor: Colors.black,
//         textColor: Colors.white,
//       );
//
//       await LocalMedicineStorage.clearMedicines();
//       Get.to(() => MedsAlarmScreen());
//
//     } else {
//       Fluttertoast.showToast(
//         msg: response["message"],
//         backgroundColor: Colors.black,
//         textColor: Colors.white,
//       );
//     }
//   }
//
//   Future<void> _loadSavedReminders() async {
//     try {
//       final jsonStr = await ClingBleService.loadMedsAlarmsFromNative();
//       setState(() {
//         _savedReminders = jsonDecode(jsonStr);
//       });
//     } catch (e) {
//       print("Error loading saved reminders: $e");
//     }
//   }
//
//   // Future<void> _loadSelectedDaysFromSavedAlarm() async {
//   //   if (widget.reminder == null) return;
//   //   try {
//   //     final jsonStr = await ClingBleService.loadMedsAlarmsFromNative();
//   //     final List<dynamic> list = jsonDecode(jsonStr);
//   //     final int hour24 = _isAm ? (_hour == 12 ? 0 : _hour) : (_hour == 12 ? 12 : _hour + 12);
//   //     for (var alarm in list) {
//   //       if (alarm['hour'] == hour24 && alarm['minute'] == _minute) {
//   //         final int weekdayBitmask = alarm['weekday'] ?? 0;
//   //         final Set<int> days = {};
//   //         for (int i = 0; i < 7; i++) {
//   //           if ((weekdayBitmask & (1 << i)) != 0) {
//   //             days.add(i);
//   //           }
//   //         }
//   //         setState(() {
//   //           _selectedDays = days;
//   //         });
//   //         break;
//   //       }
//   //     }
//   //   } catch (e) {
//   //     print("Error loading selected days: $e");
//   //   }
//   // }
//
//   // Future<void> _fetchMedicineData() async {
//   //   setState(() {
//   //     _isLoading = true;
//   //   });
//   //
//   //   try {
//   //     final SharedPreferences prefs =
//   //     await SharedPreferences.getInstance();
//   //
//   //     String userId = prefs.getString('user_id') ?? "";
//   //
//   //     print("user_id: $userId");
//   //
//   //     final List<MedicinelistModel> fetchedMedicines =
//   //     await MedicineController().getAllMedicines(userId);
//   //
//   //     setState(() {
//   //       _medicines.clear();
//   //       _medicines.addAll(fetchedMedicines);
//   //     });
//   //   } catch (e) {
//   //     print("Error fetching medicines: $e");
//   //   } finally {
//   //     if (mounted) {
//   //       setState(() {
//   //         _isLoading = false;
//   //       });
//   //     }
//   //   }
//   // }
//   void _parseReminderTime(String timeStr) {
//     try {
//       final parts = timeStr.split(':');
//       if (parts.length == 2) {
//         int rawHour = int.parse(parts[0]);
//         _minute = int.parse(parts[1]);
//         if (rawHour >= 12) {
//           _isAm = false;
//           _hour = rawHour == 12 ? 12 : rawHour - 12;
//         } else {
//           _isAm = true;
//           _hour = rawHour == 0 ? 12 : rawHour;
//         }
//       }
//     } catch (e) {
//       // Fallback defaults on parse error
//       _hour = 8;
//       _minute = 30;
//       _isAm = true;
//     }
//
//
//   }
//
//   Future<bool> _onWillPop() async {
//     Get.to(()=>MedsAlarmScreen());
//     return true;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: _onWillPop,
//       child: Scaffold(
//         backgroundColor:  Color(0xFFF9FBFD),
//         body: SafeArea(
//           child: Column(
//             children: [
//               AppHeader(
//                 title: AppText.notification_heading,
//                 onBackPressed: _onWillPop,
//               ),
//               Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),
//               Expanded(
//                 child: SingleChildScrollView(
//                   physics: BouncingScrollPhysics(),
//                   padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       _buildSectionTitle(AppText.weekdays),
//                       SizedBox(height: 12),
//                       WeekdaysSelector(
//                         selectedDays: _selectedDays,
//                         onChanged: (days) {
//                           setState(() {
//                             _selectedDays = days;
//                           });
//                         },
//                       ),
//                       SizedBox(height: 28),
//                       _buildSectionTitle(AppText.time_to_remind),
//                       SizedBox(height: 12),
//                       TimeToRemindPicker(
//                         initialHour: _hour,
//                         initialMinute: _minute,
//                         initialIsAm: _isAm,
//                         onChanged: (h, m, am) {
//                           setState(() {
//                             _hour = h;
//                             _minute = m;
//                             _isAm = am;
//                           });
//                         },
//                       ),
//                       SizedBox(height: 28),
//                       _buildSectionTitle(AppText.choose_meds),
//                       SizedBox(height: 12),
//                       _isLoading
//                           ? const Center(child: CircularProgressIndicator())
//                           : Column(
//                         children: _medicines.map((medicine) {
//                           return _buildMedicationCard(
//                             medicine.id!,
//
//                             medicine.medsName!,
//                             "${medicine.dosage} mg",
//                             "${medicine.currentInventory} pills",
//                             // "",
//                             medicine.medicineImage!,
//                           );
//                         }).toList(),
//                       ),
//                       // _buildMedicationCard(
//                       //   widget.reminder?.name ?? "Amitriptyline",
//                       //   widget.reminder != null ? "10mg • ${widget.reminder!.quantity} pill" : "10mg • 1 pill",
//                       //   "${widget.reminder?.remaining ?? 24} pills",
//                       // ),
//                       // _buildMedicationCard("Lisinopril", "20mg • 1 pill", "12 pills"),
//                       SizedBox(height: 16),
//                       AddGuardianButton(
//                         text: AppText.add_new_meds,
//                         onPressed: () {
//                           Get.to(() =>  AddNewMedsScreen(isUpdate: false));
//                         },
//                       ),
//                       // SizedBox(height: 40),
//                       // MedsSaveButton(
//                       //   text: "Save ",
//                       //   onPressed: () async {
//                       //     await _saveMedsReminder();
//                       //   },
//                       // ),
//                       _medicines.isNotEmpty?
//                       MedsSaveButton(
//                         text: "Save ",
//                         onPressed: (){
//                           saveAlarm();
//                         },
//                       ):SizedBox(),
//                       SizedBox(height: 28),
//                       // _buildSectionTitle("Saved Medication Reminders"),
//                       // const SizedBox(height: 12),
//                       // _savedReminders.isEmpty
//                       //     ? const Text(
//                       //         "No medication reminders set on the watch.",
//                       //         style: TextStyle(color: Colors.grey, fontSize: 14),
//                       //       )
//                       //     : Column(
//                       //         children: _savedReminders.map((reminder) {
//                       //           return _buildSavedReminderRow(reminder as Map<String, dynamic>);
//                       //         }).toList(),
//                       //       ),
//                       //_buildSaveButton(),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSectionTitle(String title) {
//     return Text(
//       title,
//       style: Apptextstyle.s18wbctitle,
//       // style:  TextStyle(
//       //   fontFamily: "Inter",
//       //   fontSize: 18,
//       //   fontWeight: FontWeight.w600,
//       //   color: AppColors.d_appbar,
//       // ),
//     );
//   }
//   Widget _buildMedicationCard(
//       int id,
//       String name,
//       String dosage,
//       String remaining,
//       String? image,
//       ) {
//     return InkWell(
//       borderRadius: BorderRadius.circular(12),
//       onTap: () {
//         print("medid:$id");
//         Get.to(
//               () => AddNewMedsScreen(
//             isUpdate: true,
//             id: id,
//           ),
//         );
//       },
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 12),
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.02),
//               blurRadius: 10,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             buildMedicineImage(image ?? ""),
//             //_buildPillIcon(image),
//             const SizedBox(width: 16),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     name,
//                     style: Apptextstyle.s14w700ctablet.copyWith(
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     dosage,
//                     style: Apptextstyle.s14wbcdosage.copyWith(
//                       fontSize: 14,
//                       fontWeight: FontWeight.normal,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.end,
//               children: [
//                 Text(
//                   "REMAIN",
//                   style: Apptextstyle.s14wbcdosage.copyWith(
//                     fontSize: 14,
//                     fontWeight: FontWeight.normal,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   remaining,
//                   style: Apptextstyle.s14w700ctablet.copyWith(
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//   // Widget _buildMedicationCard(
//   //     int id,
//   //     String name,
//   //     String dosage,
//   //     String remaining,
//   //     String? image,
//   //     ) {
//   //   return InkWell(
//   //     borderRadius: BorderRadius.circular(12),
//   //     onTap: () {
//   //       print("medid:$id");
//   //       Get.to(
//   //             () => AddNewMedsScreen(
//   //           isUpdate: true,
//   //           id: id,
//   //         ),
//   //       );
//   //     },
//   //     child: Container(
//   //       margin: const EdgeInsets.only(bottom: 12),
//   //       padding: const EdgeInsets.all(16),
//   //       decoration: BoxDecoration(
//   //         color: Colors.white,
//   //         borderRadius: BorderRadius.circular(12),
//   //         boxShadow: [
//   //           BoxShadow(
//   //             color: Colors.black.withOpacity(0.02),
//   //             blurRadius: 10,
//   //             offset: const Offset(0, 4),
//   //           ),
//   //         ],
//   //       ),
//   //       child: Row(
//   //         children: [
//   //           _buildPillIcon(),
//   //           const SizedBox(width: 16),
//   //           Expanded(
//   //             child: Column(
//   //               crossAxisAlignment: CrossAxisAlignment.start,
//   //               children: [
//   //                 Text(
//   //                   name,
//   //                   style: Apptextstyle.s14w700ctablet.copyWith(
//   //                     fontWeight: FontWeight.w600,
//   //                   ),
//   //                 ),
//   //                 const SizedBox(height: 4),
//   //                 Text(
//   //                   dosage,
//   //                   style: Apptextstyle.s14wbcdosage.copyWith(
//   //                     fontSize: 14,
//   //                     fontWeight: FontWeight.normal,
//   //                   ),
//   //                 ),
//   //               ],
//   //             ),
//   //           ),
//   //           Column(
//   //             crossAxisAlignment: CrossAxisAlignment.end,
//   //             children: [
//   //               Text(
//   //                 "REMAIN",
//   //                 style: Apptextstyle.s14wbcdosage.copyWith(
//   //                   fontSize: 14,
//   //                   fontWeight: FontWeight.normal,
//   //                 ),
//   //               ),
//   //               const SizedBox(height: 2),
//   //               Text(
//   //                 remaining,
//   //                 style: Apptextstyle.s14w700ctablet.copyWith(
//   //                   fontWeight: FontWeight.bold,
//   //                 ),
//   //               ),
//   //             ],
//   //           ),
//   //         ],
//   //       ),
//   //     ),
//   //   );
//   // }
//
//
//   Widget _buildPillIcon() {
//     return SizedBox(
//       width: 64,
//       height: 64,
//       child: Stack(
//         alignment: Alignment.center,
//         children: [
//           CustomPaint(
//             size: const Size(90, 90),
//             painter: DashedCirclePainter(
//               color: AppColors.d_appbar,
//               strokeWidth: 2,
//               dashes: 30,
//             ),
//           ),
//           Container(
//             width: 64,
//             height: 64,
//             decoration: const BoxDecoration(
//               shape: BoxShape.circle,
//             ),
//             child: ClipOval(
//               child: _pickedImagePath != null
//                   ? Image.file(
//                 File(_pickedImagePath!),
//                 fit: BoxFit.cover,
//               )
//                   : const Icon(
//                 Icons.medication,
//                 color: AppColors.d_appbar,
//                 size: 34,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//
//   // Widget _buildPillIcon(String? imageUrl) {
//   //   return Container(
//   //     width: 64,
//   //     height: 64,
//   //     decoration: BoxDecoration(
//   //       borderRadius: BorderRadius.circular(18),
//   //       gradient: const LinearGradient(
//   //         begin: Alignment.topCenter,
//   //         end: Alignment.bottomCenter,
//   //         colors: [
//   //           Color(0xFF122033),
//   //           Color(0xFF26364D),
//   //         ],
//   //       ),
//   //       boxShadow: [
//   //         BoxShadow(
//   //           color: Colors.black.withOpacity(0.18),
//   //           blurRadius: 12,
//   //           offset: const Offset(0, 6),
//   //         ),
//   //       ],
//   //     ),
//   //     child: Center(
//   //       child: Container(
//   //         // width: 38,
//   //         // height: 38,
//   //         decoration: BoxDecoration(
//   //           shape: BoxShape.circle,
//   //           boxShadow: [
//   //             BoxShadow(
//   //               color: Colors.black.withOpacity(0.25),
//   //               blurRadius: 8,
//   //               offset: const Offset(0, 4),
//   //             ),
//   //           ],
//   //         ),
//   //         child: ClipOval(
//   //           child: imageUrl != null && imageUrl.isNotEmpty
//   //               ? CachedNetworkImage(
//   //             imageUrl: imageUrl,
//   //             fit: BoxFit.cover,
//   //             placeholder: (context, url) => const Center(
//   //               child: SizedBox(
//   //                 width: 18,
//   //                 height: 18,
//   //                 child: CircularProgressIndicator(strokeWidth: 2),
//   //               ),
//   //             ),
//   //             errorWidget: (context, url, error) => Image.asset(
//   //               Appimages.tablet,
//   //               fit: BoxFit.contain,
//   //             ),
//   //           )
//   //               : Image.asset(
//   //             Appimages.tablet,
//   //             fit: BoxFit.contain,
//   //           ),
//   //         ),
//   //       ),
//   //     ),
//   //   );
//   // }
//
//
//
//   // Future<void> _saveMedsReminder() async {
//   //   // 1. Calculate 24h hour and minute
//   //   int hour24 = _isAm ? (_hour == 12 ? 0 : _hour) : (_hour == 12 ? 12 : _hour + 12);
//   //
//   //   int weekdayBitmask = 0;
//   //   for (int day in _selectedDays) {
//   //     weekdayBitmask |= (1 << day);
//   //   }
//   //
//   //
//   //   try {
//   //     final jsonStr = await ClingBleService.loadMedsAlarmsFromNative();
//   //     List<dynamic> list = jsonDecode(jsonStr);
//   //
//   //     Map<String, dynamic> newAlarm = {
//   //       'id': widget.reminder != null ? widget.reminder.hashCode : DateTime.now().millisecondsSinceEpoch,
//   //       'hour': hour24,
//   //       'minute': _minute,
//   //       'weekday': weekdayBitmask,
//   //       'isEnable': true,
//   //       'medicines': _medicines.map((m) => {
//   //         'id': m.id,
//   //         'name': m.medsName,
//   //         'dosage': m.dosage,
//   //         'remaining': m.currentInventory,
//   //       }).toList(),
//   //     };
//   //
//   //     if (widget.reminder != null) {
//   //       int idx = list.indexWhere((x) => x['hour'] == _parseRawHour(widget.reminder!.time) && x['minute'] == _parseRawMinute(widget.reminder!.time));
//   //       if (idx != -1) {
//   //         list[idx] = newAlarm;
//   //       } else {
//   //         list.add(newAlarm);
//   //       }
//   //     } else {
//   //       list.add(newAlarm);
//   //     }
//   //
//   //     await ClingBleService.saveMedsAlarmsToNative(jsonEncode(list));
//   //     await _loadSavedReminders();
//   //
//   //     ScaffoldMessenger.of(context).showSnackBar(
//   //       const SnackBar(content: Text("Medication reminder saved to watch")),
//   //     );
//   //   } catch (e) {
//   //     print("Error saving meds reminder: $e");
//   //     ScaffoldMessenger.of(context).showSnackBar(
//   //       const SnackBar(content: Text("Failed to save reminder to watch")),
//   //     );
//   //   }
//   // }
//
//   Future<void> _deleteSavedReminder(Map<String, dynamic> alarmToDelete) async {
//     try {
//       final jsonStr = await ClingBleService.loadMedsAlarmsFromNative();
//       List<dynamic> list = jsonDecode(jsonStr);
//
//       list.removeWhere((alarm) =>
//       alarm['hour'] == alarmToDelete['hour'] &&
//           alarm['minute'] == alarmToDelete['minute']);
//
//       await ClingBleService.saveMedsAlarmsToNative(jsonEncode(list));
//
//       setState(() {
//         _savedReminders = list;
//       });
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Medication reminder removed")),
//       );
//     } catch (e) {
//       print("Error deleting meds reminder: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Failed to delete reminder")),
//       );
//     }
//   }
//
//   Widget _buildSavedReminderRow(Map<String, dynamic> reminder) {
//     final int hour = reminder['hour'] ?? 0;
//     final int minute = reminder['minute'] ?? 0;
//     final int weekdayBitmask = reminder['weekday'] ?? 0;
//     final List<dynamic> medicines = reminder['medicines'] ?? [];
//
//     final String isAmStr = hour < 12 ? "AM" : "PM";
//     final int hour12 = hour % 12 == 0 ? 12 : hour % 12;
//     final String timeStr = "${hour12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $isAmStr";
//
//     String daysStr = "";
//     if (weekdayBitmask == 127) {
//       daysStr = "Everyday";
//     } else if (weekdayBitmask == 0) {
//       daysStr = "No days selected";
//     } else {
//       final List<String> shortDays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
//       final List<String> selectedList = [];
//       for (int i = 0; i < 7; i++) {
//         if ((weekdayBitmask & (1 << i)) != 0) {
//           selectedList.add(shortDays[i]);
//         }
//       }
//       daysStr = selectedList.join(", ");
//     }
//
//     final List<String> medsNames = medicines.map((m) => m['name'] as String? ?? "Meds").toList();
//     final String medsStr = medsNames.isEmpty ? "No medication" : medsNames.join(", ");
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.02),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           const Icon(Icons.alarm, color: AppColors.d_appbar, size: 28),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   timeStr,
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: Color(0xFF1E293B),
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   "Days: $daysStr",
//                   style: const TextStyle(
//                     fontSize: 12,
//                     color: Color(0xFF64748B),
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   "Medications: $medsStr",
//                   style: const TextStyle(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w500,
//                     color: AppColors.d_appbar,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           IconButton(
//             icon: const Icon(Icons.delete, color: Colors.redAccent),
//             onPressed: () async {
//               await _deleteSavedReminder(reminder);
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   int _parseRawHour(String timeStr) {
//     try {
//       return int.parse(timeStr.split(':')[0]);
//     } catch (_) {
//       return 8;
//     }
//   }
//
//   int _parseRawMinute(String timeStr) {
//     try {
//       return int.parse(timeStr.split(':')[1]);
//     } catch (_) {
//       return 30;
//     }
//   }
// }
//
// // Weekdays bubble selector widget
// class WeekdaysSelector extends StatelessWidget {
//   final Set<int> selectedDays;
//   final ValueChanged<Set<int>> onChanged;
//
//   const WeekdaysSelector({
//     Key? key,
//     required this.selectedDays,
//     required this.onChanged,
//   }) : super(key: key);
//
//   static const List<String> _dayLabels = ["S", "M", "T", "W", "T", "F", "S"];
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: List.generate(7, (index) {
//         final isSelected = selectedDays.contains(index);
//         return GestureDetector(
//           onTap: () {
//             final newSelected = Set<int>.from(selectedDays);
//             if (isSelected) {
//               newSelected.remove(index);
//             } else {
//               newSelected.add(index);
//             }
//             onChanged(newSelected);
//           },
//           child: Container(
//             width: 40,
//             height: 40,
//             decoration: BoxDecoration(
//               color: isSelected ? AppColors.d_appbar : Colors.white,
//               shape: BoxShape.circle,
//               border: isSelected
//                   ? null
//                   : Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
//               boxShadow: isSelected
//                   ? [
//                 BoxShadow(
//                   color: AppColors.d_appbar.withOpacity(0.3),
//                   blurRadius: 6,
//                   offset: const Offset(0, 3),
//                 )
//               ]
//                   : null,
//             ),
//             alignment: Alignment.center,
//             child: Text(
//               _dayLabels[index],
//               style: Apptextstyle.s14wbcothers1.copyWith(
//                 color: isSelected ? Colors.white : const Color(0xFF94A3B8),
//               ),
//             ),
//           ),
//         );
//       }),
//     );
//   }
// }
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
