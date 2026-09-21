// import 'dart:convert';
//
// import 'package:azpire_new/Model/medicine_model.dart';
// import 'package:azpire_new/View/Dashboard_screen.dart';
// import 'package:azpire_new/cling_ble_service.dart';
// import 'package:azpire_new/utils/apptext.dart';
// import 'package:azpire_new/widgets/appheader.dart';
// import 'package:flutter/material.dart';
// import 'package:azpire_new/View/alerts_screen.dart';
// import 'package:azpire_new/View/history_screen.dart';
// import 'package:azpire_new/View/pharmacy_screen.dart';
// import 'package:azpire_new/View/doctor_screen.dart';
// import 'package:azpire_new/View/guardian_screen.dart';
// import 'package:azpire_new/utils/appimages.dart';
// import 'package:expandable_page_view/expandable_page_view.dart';
// import 'package:get/get.dart';
// import 'package:azpire_new/View/nudges_screen.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../Controller/alarm_controller.dart';
// import 'package:fluttertoast/fluttertoast.dart';
//
//
// // class MedsAlarmScreen extends StatefulWidget {
// //   const MedsAlarmScreen({Key? key}) : super(key: key);
// //
// //   @override
// //   State<MedsAlarmScreen> createState() => _MedsAlarmScreenState();
// // }
// //
// // class _MedsAlarmScreenState extends State<MedsAlarmScreen> {
// //   // Local state to keep track of active quick access tab for UI presentation
// //   String _activeCategory = "Nudges";
// //   final List<String> _categories = ["Nudges"];
// //   late PageController _pageController;
// //   String? _registeredDevice;
// // var name;
// //   @override
// //   void initState() {
// //     super.initState();
// //     _pageController = PageController(initialPage: 0);
// //     loaddata();
// //     loadAlarms();
// //
// //   }
// //   final AlarmController alarmController = AlarmController();
// //   Future<void> loadAlarms() async {
// //     setState(() {
// //       isLoading = true;
// //     });
// //
// //     try {
// //       final prefs = await SharedPreferences.getInstance();
// //       String userId = prefs.getString("user_id") ?? "";
// //
// //       reminders = await alarmController.getAlarmList(int.parse(userId));
// //
// //       print("Alarm Count: ${reminders.length}");
// //     } catch (e) {
// //       print("Error loading alarms: $e");
// //     } finally {
// //       if (mounted) {
// //         setState(() {
// //           isLoading = false;
// //         });
// //       }
// //     }
// //   }
// //   // Future<void> loadAlarms() async {
// //   //   final prefs = await SharedPreferences.getInstance();
// //   //
// //   //   String userId = prefs.getString("user_id") ?? "";
// //   //
// //   //   reminders = await alarmController.getAlarmList(int.parse(userId));
// //   //
// //   //   print("Alarm Count: ${reminders.length}");
// //   //
// //   //   setState(() {
// //   //     isLoading = false;
// //   //   });
// //   // }
// //   Future<void> loaddata() async {
// //     final SharedPreferences prefs = await SharedPreferences.getInstance();
// //     await Future.delayed(Duration(seconds: 2));
// //     name = prefs.getString('name');
// //     if (mounted) {
// //       setState(() {
// //         //user_id = prefs.getString('user_id');
// //         name = prefs.getString('name');
// //         // mobile_no = prefs.getString('mobile_no');
// //         // email = prefs.getString('email');
// //         // pofileimage = prefs.getString('pofile');
// //         // isLoading = false;
// //       });
// //     }
// //
// //     if (prefs.getString("name") != null) {
// //       await prefs.setString("username", prefs.getString("name")!);
// //     }
// //
// //   }
// //
// //   @override
// //   void dispose() {
// //     _pageController.dispose();
// //     super.dispose();
// //   }
// //
// //   Future<bool> _onWillPop() async {
// //     Get.to(()=>DashboardScreen(deviceID: ''));
// //     return true;
// //   }
// //   List<MedicationReminder> reminders = [];
// //   bool isLoading = false;
// //
// //
// //   Widget _buildHubButton({
// //     required String imagePath,
// //     required String label,
// //     required VoidCallback onTap,
// //   }) {
// //     final bool isActive = _activeCategory == label;
// //     final bool showCircularBg = isActive && label == "Nudges";
// //
// //     return GestureDetector(
// //       onTap: () {
// //         setState(() {
// //           _activeCategory = label;
// //         });
// //         onTap();
// //       },
// //       child: Column(
// //         mainAxisSize: MainAxisSize.min,
// //         children: [
// //           Container(
// //             width: 56,
// //             height: 56,
// //             decoration: BoxDecoration(
// //               color: showCircularBg ? const Color(0xFFE8EFFF) : Colors.transparent,
// //               shape: BoxShape.circle,
// //             ),
// //             child: Center(
// //               child: Image.asset(
// //                 imagePath,
// //                 width: 24,
// //                 height: 24,
// //                 color: isActive ? const Color(0xFF0F3661) : const Color(0xFF6B7280),
// //               ),
// //             ),
// //           ),
// //           const SizedBox(height: 8),
// //           Text(
// //             label,
// //             style: TextStyle(
// //               fontFamily: "Inter",
// //               fontSize: 12,
// //               fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
// //               color: isActive ? const Color(0xFF0F3661) : const Color(0xFF6B7280),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildNudgesPage() {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           ...reminders.map((reminder) => GestureDetector(
// //             onTap: () {
// //               Navigator.push(
// //                 context,
// //                 MaterialPageRoute(
// //                   builder: (context) => NudgesScreen(
// //                     //reminder: reminder
// //                   ),
// //                 ),
// //               );
// //             },
// //             child: MedicationCard(reminder: reminder, onDelete: loadAlarms,),
// //           )).toList(),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildHistoryPage() {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
// //       child: Container(
// //         padding: const EdgeInsets.all(24),
// //         decoration: BoxDecoration(
// //           color: Colors.white,
// //           borderRadius: BorderRadius.circular(16),
// //           boxShadow: [
// //             BoxShadow(
// //               color: Colors.black.withOpacity(0.02),
// //               blurRadius: 10,
// //               offset: const Offset(0, 4),
// //             ),
// //           ],
// //         ),
// //         child: const Center(
// //           child: Text(
// //             "No medication history recorded yet.",
// //             style: TextStyle(
// //               fontFamily: "Inter",
// //               fontSize: 14,
// //               color: Color(0xFF64748B),
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildPharmacyPage() {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
// //       child: Column(
// //         children: [
// //           Container(
// //             padding: const EdgeInsets.all(16),
// //             decoration: BoxDecoration(
// //               color: Colors.white,
// //               borderRadius: BorderRadius.circular(16),
// //               boxShadow: [
// //                 BoxShadow(
// //                   color: Colors.black.withOpacity(0.02),
// //                   blurRadius: 10,
// //                   offset: const Offset(0, 4),
// //                 ),
// //               ],
// //             ),
// //             child: Row(
// //               children: [
// //                 const CircleAvatar(
// //                   backgroundColor: Color(0xFFE8EFFF),
// //                   child: Icon(Icons.local_pharmacy, color: Color(0xFF0F3661)),
// //                 ),
// //                 const SizedBox(width: 16),
// //                 Expanded(
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: const [
// //                       Text(
// //                         "Walgreens Pharmacy",
// //                         style: TextStyle(
// //                           fontFamily: "Inter",
// //                           fontSize: 16,
// //                           fontWeight: FontWeight.bold,
// //                           color: Color(0xFF1E293B),
// //                         ),
// //                       ),
// //                       SizedBox(height: 4),
// //                       Text(
// //                         "9292928867",
// //                         style: TextStyle(
// //                           fontFamily: "Inter",
// //                           fontSize: 14,
// //                           color: Color(0xFF64748B),
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //                 IconButton(
// //                   icon: const Icon(Icons.chevron_right, color: Color(0xFF0F3661)),
// //                   onPressed: () {
// //                     Navigator.push(
// //                       context,
// //                       MaterialPageRoute(builder: (context) => const PharmacyScreen()),
// //                     );
// //                   },
// //                 ),
// //               ],
// //             ),
// //           ),
// //           const SizedBox(height: 16),
// //           SizedBox(
// //             width: double.infinity,
// //             height: 48,
// //             child: OutlinedButton(
// //               onPressed: () {
// //                 Navigator.push(
// //                   context,
// //                   MaterialPageRoute(builder: (context) => const PharmacyScreen()),
// //                 );
// //               },
// //               style: OutlinedButton.styleFrom(
// //                 side: const BorderSide(color: Color(0xFF0F3661), width: 1.5),
// //                 shape: RoundedRectangleBorder(
// //                   borderRadius: BorderRadius.circular(24),
// //                 ),
// //               ),
// //               child: const Text(
// //                 "+ Manage Pharmacies",
// //                 style: TextStyle(
// //                   color: Color(0xFF0F3661),
// //                   fontSize: 15,
// //                   fontWeight: FontWeight.bold,
// //                 ),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildDoctorPage() {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
// //       child: Column(
// //         children: [
// //           Container(
// //             padding: const EdgeInsets.all(16),
// //             decoration: BoxDecoration(
// //               color: Colors.white,
// //               borderRadius: BorderRadius.circular(16),
// //               boxShadow: [
// //                 BoxShadow(
// //                   color: Colors.black.withOpacity(0.02),
// //                   blurRadius: 10,
// //                   offset: const Offset(0, 4),
// //                 ),
// //               ],
// //             ),
// //             child: Row(
// //               children: [
// //                 const CircleAvatar(
// //                   backgroundColor: Color(0xFFE8EFFF),
// //                   child: Icon(Icons.medical_services_outlined, color: Color(0xFF0F3661)),
// //                 ),
// //                 const SizedBox(width: 16),
// //                 Expanded(
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: const [
// //                       Text(
// //                         "Dr. Srinivasan",
// //                         style: TextStyle(
// //                           fontFamily: "Inter",
// //                           fontSize: 16,
// //                           fontWeight: FontWeight.bold,
// //                           color: Color(0xFF1E293B),
// //                         ),
// //                       ),
// //                       SizedBox(height: 4),
// //                       Text(
// //                         "9292928867",
// //                         style: TextStyle(
// //                           fontFamily: "Inter",
// //                           fontSize: 14,
// //                           color: Color(0xFF64748B),
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //                 IconButton(
// //                   icon: const Icon(Icons.chevron_right, color: Color(0xFF0F3661)),
// //                   onPressed: () {
// //                     Navigator.push(
// //                       context,
// //                       MaterialPageRoute(builder: (context) => const DoctorScreen()),
// //                     );
// //                   },
// //                 ),
// //               ],
// //             ),
// //           ),
// //           const SizedBox(height: 16),
// //           SizedBox(
// //             width: double.infinity,
// //             height: 48,
// //             child: OutlinedButton(
// //               onPressed: () {
// //                 Navigator.push(
// //                   context,
// //                   MaterialPageRoute(builder: (context) => const DoctorScreen()),
// //                 );
// //               },
// //               style: OutlinedButton.styleFrom(
// //                 side: const BorderSide(color: Color(0xFF0F3661), width: 1.5),
// //                 shape: RoundedRectangleBorder(
// //                   borderRadius: BorderRadius.circular(24),
// //                 ),
// //               ),
// //               child: const Text(
// //                 "+ Manage Doctors",
// //                 style: TextStyle(
// //                   color: Color(0xFF0F3661),
// //                   fontSize: 15,
// //                   fontWeight: FontWeight.bold,
// //                 ),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildGuardianPage() {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
// //       child: Column(
// //         children: [
// //           Container(
// //             padding: const EdgeInsets.all(16),
// //             decoration: BoxDecoration(
// //               color: Colors.white,
// //               borderRadius: BorderRadius.circular(16),
// //               boxShadow: [
// //                 BoxShadow(
// //                   color: Colors.black.withOpacity(0.02),
// //                   blurRadius: 10,
// //                   offset: const Offset(0, 4),
// //                 ),
// //               ],
// //             ),
// //             child: Row(
// //               children: [
// //                 const CircleAvatar(
// //                   backgroundColor: Color(0xFFE8EFFF),
// //                   child: Icon(Icons.shield_outlined, color: Color(0xFF0F3661)),
// //                 ),
// //                 const SizedBox(width: 16),
// //                 Expanded(
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: const [
// //                       Text(
// //                         "Sakthi (Guardian)",
// //                         style: TextStyle(
// //                           fontFamily: "Inter",
// //                           fontSize: 16,
// //                           fontWeight: FontWeight.bold,
// //                           color: Color(0xFF1E293B),
// //                         ),
// //                       ),
// //                       SizedBox(height: 4),
// //                       Text(
// //                         "9292928867",
// //                         style: TextStyle(
// //                           fontFamily: "Inter",
// //                           fontSize: 14,
// //                           color: Color(0xFF64748B),
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //                 IconButton(
// //                   icon: const Icon(Icons.chevron_right, color: Color(0xFF0F3661)),
// //                   onPressed: () {
// //                     Navigator.push(
// //                       context,
// //                       MaterialPageRoute(builder: (context) => const GuardianScreen()),
// //                     );
// //                   },
// //                 ),
// //               ],
// //             ),
// //           ),
// //           const SizedBox(height: 16),
// //           SizedBox(
// //             width: double.infinity,
// //             height: 48,
// //             child: OutlinedButton(
// //               onPressed: () {
// //                 Navigator.push(
// //                   context,
// //                   MaterialPageRoute(builder: (context) => const GuardianScreen()),
// //                 );
// //               },
// //               style: OutlinedButton.styleFrom(
// //                 side: const BorderSide(color: Color(0xFF0F3661), width: 1.5),
// //                 shape: RoundedRectangleBorder(
// //                   borderRadius: BorderRadius.circular(24),
// //                 ),
// //               ),
// //               child: const Text(
// //                 "+ Manage Guardians",
// //                 style: TextStyle(
// //                   color: Color(0xFF0F3661),
// //                   fontSize: 15,
// //                   fontWeight: FontWeight.bold,
// //                 ),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final double screenWidth = MediaQuery.of(context).size.width;
// //     final bool isTablet = screenWidth > 600;
// //
// //     return WillPopScope(
// //       onWillPop:_onWillPop,
// //       child: Scaffold(
// //         backgroundColor: const Color(0xFFEEF2F6), // Soft light grey-blue Figma background
// //         body: SafeArea(
// //           child: Center(
// //             child: ConstrainedBox(
// //               constraints: BoxConstraints(
// //                 maxWidth: isTablet ? 850 : double.infinity,
// //               ),
// //               child: Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   // White Top Container (Header, Tabs, Greeting)
// //                   Container(
// //                     color: Colors.white,
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         AppHeader(
// //                           title: AppText.meds_remainder,
// //                           onBackPressed: _onWillPop,
// //                         ),
// //                         Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
// //
// //                         // Tab / Quick Access Bar
// //                         Padding(
// //                           padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
// //                           child: Row(
// //                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                             children: [
// //                               // _buildHubButton(
// //                               //   imagePath: Appimages.nudges,
// //                               //   label: "Nudges",
// //                               //   onTap: () {
// //                               //     _pageController.animateToPage(
// //                               //       0,
// //                               //       duration: const Duration(milliseconds: 300),
// //                               //       curve: Curves.easeInOut,
// //                               //     );
// //                               //   },
// //                               // ),
// //                               _buildHubButton(
// //                                 imagePath: Appimages.nudges,
// //                                 label: "Nudges",
// //                                 onTap: () {
// //                                   Navigator.push(
// //                                     context,
// //                                     MaterialPageRoute(
// //                                       builder: (_) => NudgesScreen(
// //                                         // reminder: reminders.first, // pass the required reminder
// //                                       ),
// //                                     ),
// //                                   ).then((_) {
// //                                     setState(() {
// //                                       _activeCategory = "Nudges";
// //                                     });
// //                                   });
// //                                 },
// //                               ),
// //                               _buildHubButton(
// //                                 imagePath: Appimages.history,
// //                                 label: "History",
// //                                 onTap: () {
// //                                   Navigator.push(
// //                                     context,
// //                                     MaterialPageRoute(builder: (context) => const HistoryScreen()),
// //                                   ).then((_) {
// //                                     setState(() {
// //                                       _activeCategory = "Nudges";
// //                                     });
// //                                     _pageController.jumpToPage(0);
// //                                   });
// //                                 },
// //                               ),
// //                               _buildHubButton(
// //                                 imagePath: Appimages.pharmacy,
// //                                 label: "Pharmacy",
// //                                 onTap: () {
// //                                   Navigator.push(
// //                                     context,
// //                                     MaterialPageRoute(builder: (context) => const PharmacyScreen()),
// //                                   ).then((_) {
// //                                     setState(() {
// //                                       _activeCategory = "Nudges";
// //                                     });
// //                                     _pageController.jumpToPage(0);
// //                                   });
// //                                 },
// //                               ),
// //                               _buildHubButton(
// //                                 imagePath: Appimages.doctor,
// //                                 label: "Doctor",
// //                                 onTap: () {
// //                                   Navigator.push(
// //                                     context,
// //                                     MaterialPageRoute(builder: (context) => const DoctorScreen()),
// //                                   ).then((_) {
// //                                     setState(() {
// //                                       _activeCategory = "Nudges";
// //                                     });
// //                                     _pageController.jumpToPage(0);
// //                                   });
// //                                 },
// //                               ),
// //                               _buildHubButton(
// //                                 imagePath: Appimages.guardian,
// //                                 label: "Guardian",
// //                                 onTap: () {
// //                                   Navigator.push(
// //                                     context,
// //                                     MaterialPageRoute(builder: (context) => const GuardianScreen()),
// //                                   ).then((_) {
// //                                     setState(() {
// //                                       _activeCategory = "Nudges";
// //                                     });
// //                                     _pageController.jumpToPage(0);
// //                                   });
// //                                 },
// //                               ),
// //                             ],
// //                           ),
// //                         ),
// //
// //                         // Greeting Banner Section
// //                         Padding(
// //                           padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 20.0),
// //                           child: RichText(
// //                             text:  TextSpan(
// //                               text: "Dear ",
// //                               style: TextStyle(
// //                                 fontFamily: "Inter",
// //                                 fontSize: 15,
// //                                 color: Color(0xFF475569),
// //                                 height: 1.5,
// //                               ),
// //                               children: [
// //                                 TextSpan(
// //                                   text: "$name",
// //                                   style: TextStyle(
// //                                     fontWeight: FontWeight.bold,
// //                                     color: Color(0xFF2E7D32),
// //                                   ),
// //                                 ),
// //                                 TextSpan(
// //                                   text: ", please take your medications as prescribed in order to maintain good health.",
// //                                 ),
// //                               ],
// //                             ),
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                   Expanded(
// //                     child: isLoading
// //                         ? const Center(
// //                       child: CircularProgressIndicator(),
// //                     )
// //                         : reminders.isEmpty
// //                         ? const Center(
// //                       child: Text(
// //                         "No Alarm",
// //                         style: TextStyle(
// //                           fontSize: 16,
// //                           fontWeight: FontWeight.w700,
// //                         ),
// //                       ),
// //                     )
// //                         : ListView.builder(
// //                       physics: const BouncingScrollPhysics(),
// //                       padding: const EdgeInsets.symmetric(
// //                         horizontal: 16,
// //                         vertical: 16,
// //                       ),
// //                       itemCount: reminders.length,
// //                       itemBuilder: (context, index) {
// //                         return MedicationCard(
// //                           reminder: reminders[index],
// //                           onDelete: loadAlarms,
// //                         );
// //                       },
// //                     ),
// //                   ),
// //                   // reminders.length!=0?
// //                   // Expanded(
// //                   //   child: isLoading
// //                   //       ? const Center(child: CircularProgressIndicator())
// //                   //       : ListView.builder(
// //                   //     physics: const BouncingScrollPhysics(),
// //                   //     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
// //                   //     itemCount: reminders.length,
// //                   //     itemBuilder: (context, index) {
// //                   //       return MedicationCard(reminder: reminders[index], onDelete: loadAlarms,);
// //                   //     },
// //                   //   ),
// //                   // )
// //                   //     :       Column(
// //                   //   crossAxisAlignment: CrossAxisAlignment.center,
// //                   //   children: [
// //                   //     // Time and Frequency Header
// //                   //     Padding(
// //                   //       padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 155),
// //                   //       child: Row(
// //                   //         mainAxisAlignment: MainAxisAlignment.center,
// //                   //         children: [
// //                   //           Text(
// //                   //             "No Alarm",
// //                   //             style: const TextStyle(
// //                   //               fontFamily: "Inter",
// //                   //               fontSize: 16,
// //                   //               fontWeight: FontWeight.w700,
// //                   //               color: Color(0xFF1E293B),
// //                   //             ),
// //                   //           ),
// //                   //
// //                   //         ],
// //                   //       ),
// //                   //     ),
// //                   //     // Thin divider line
// //                   //
// //                   //   ],
// //                   // ),
// //
// //                 ],
// //               ),
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
// //
// // class DashedCirclePainter extends CustomPainter {
// //   final Color color;
// //   final double strokeWidth;
// //   final int dashesCount;
// //   final double gapPercentage;
// //
// //   DashedCirclePainter({
// //     required this.color,
// //     required this.strokeWidth,
// //     required this.dashesCount,
// //     required this.gapPercentage,
// //   });
// //
// //   @override
// //   void paint(Canvas canvas, Size size) {
// //     final double radius = size.width / 2;
// //     final double centerX = size.width / 2;
// //     final double centerY = size.height / 2;
// //
// //     final Paint paint = Paint()
// //       ..color = color
// //       ..strokeWidth = strokeWidth
// //       ..style = PaintingStyle.stroke;
// //
// //     final double dashAngle = (2 * 3.141592653589793) / dashesCount;
// //     final double arcLength = dashAngle * (1 - gapPercentage);
// //
// //     for (int i = 0; i < dashesCount; i++) {
// //       final double startAngle = i * dashAngle;
// //       canvas.drawArc(
// //         Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
// //         startAngle,
// //         arcLength,
// //         false,
// //         paint,
// //       );
// //     }
// //   }
// //
// //   @override
// //   bool shouldRepaint(covariant DashedCirclePainter oldDelegate) {
// //     return oldDelegate.color != color ||
// //         oldDelegate.strokeWidth != strokeWidth ||
// //         oldDelegate.dashesCount != dashesCount ||
// //         oldDelegate.gapPercentage != gapPercentage;
// //   }
// // }
// //
// // class DashedCircle extends StatelessWidget {
// //   final Widget child;
// //   final Color color;
// //   final double strokeWidth;
// //   final int dashesCount;
// //   final double gapPercentage;
// //   final double size;
// //
// //   const DashedCircle({
// //     Key? key,
// //     required this.child,
// //     this.color = Colors.grey,
// //     this.strokeWidth = 1.5,
// //     this.dashesCount = 14,
// //     this.gapPercentage = 0.35,
// //     this.size = 46,
// //   }) : super(key: key);
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return CustomPaint(
// //       painter: DashedCirclePainter(
// //         color: color,
// //         strokeWidth: strokeWidth,
// //         dashesCount: dashesCount,
// //         gapPercentage: gapPercentage,
// //       ),
// //       child: SizedBox(
// //         width: size,
// //         height: size,
// //         child: Center(child: child),
// //       ),
// //     );
// //   }
// // }
// //
// // class MedicationCard extends StatefulWidget  {
// //   final MedicationReminder reminder;
// //   final VoidCallback onDelete;
// //   const MedicationCard({
// //     Key? key,
// //     required this.reminder,
// //     required this.onDelete,
// //   }) : super(key: key);
// //
// //   @override
// //   State<MedicationCard> createState() => _MedicationCardState();
// // }
// //
// // class _MedicationCardState extends State<MedicationCard> {
// //   String getWeekDays(List<int> days) {
// //     if (days.length == 7 &&
// //         List.generate(7, (i) => i).every((e) => days.contains(e))) {
// //       return "Everyday";
// //     }
// //
// //     const names = [
// //       "Sun",
// //       "Mon",
// //       "Tue",
// //       "Wed",
// //       "Thu",
// //       "Fri",
// //       "Sat",
// //     ];
// //
// //     return days.map((e) => names[e]).join(", ");
// //   }
// //   bool isLoadingdelete =false;
// //   final AlarmController alarmController = AlarmController();
// //   List<MedicationReminder> reminders = [];
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     if (widget.reminder.dosage=="1") {
// //       return _buildHighlightedCard(context);
// //     } else {
// //       return _buildNormalCard(context);
// //     }
// //   }
// //
// //   Widget _buildNormalCard(BuildContext context) {
// //     return Container(
// //       margin: const EdgeInsets.only(bottom: 16),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(16),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.02),
// //             blurRadius: 10,
// //             offset: const Offset(0, 4),
// //           ),
// //         ],
// //       ),
// //       child:
// //       Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // Time and Frequency Header
// //           Padding(
// //             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //             child: Row(
// //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //               children: [
// //                 Text(
// //                   widget.reminder.time,
// //                   style: const TextStyle(
// //                     fontFamily: "Inter",
// //                     fontSize: 16,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF1E293B),
// //                   ),
// //                 ),
// //                 Text(
// //                   getWeekDays(widget.reminder.weekdays),
// //                   style: const TextStyle(
// //                     fontFamily: "Inter",
// //                     fontSize: 12,
// //                     color: Color(0xFF64748B),
// //                     fontWeight: FontWeight.w400,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           // Thin divider line
// //           Divider(
// //             height: 1,
// //             thickness: 0.8,
// //             color: Colors.grey.shade100,
// //           ),
// //           // Card Body
// //           Padding(
// //             padding: const EdgeInsets.all(16),
// //             child: Row(
// //               children: [
// //                 // Dashed Circle with Pill Bottle Icon
// //                 DashedCircle(
// //                   color: Colors.grey.shade300,
// //                   child: const Icon(
// //                     Icons.medication_liquid_outlined,
// //                     color: Color(0xFF94A3B8),
// //                     size: 24,
// //                   ),
// //                 ),
// //                 const SizedBox(width: 16),
// //                 // Med Name and Info
// //                 Expanded(
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       Text(
// //                         widget.reminder.medicineName,
// //                         style: const TextStyle(
// //                           fontFamily: "Inter",
// //                           fontSize: 16,
// //                           fontWeight: FontWeight.w600,
// //                           color: Color(0xFF1E293B),
// //                         ),
// //                       ),
// //                       const SizedBox(height: 4),
// //                       Text(
// //                         widget.reminder.dosage,
// //                         style: const TextStyle(
// //                           fontFamily: "Inter",
// //                           fontSize: 12,
// //                           color: Color(0xFF64748B),
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //                 // Quantities on the right
// //                 Column(
// //                   crossAxisAlignment: CrossAxisAlignment.end,
// //                   children: [
// //                     Text(
// //                       "x ${widget.reminder.quantity}",
// //                       style: const TextStyle(
// //                         fontFamily: "Inter",
// //                         fontSize: 15,
// //                         fontWeight: FontWeight.bold,
// //                         color: Color(0xFF2E7D32),
// //                       ),
// //                     ),
// //                     if (widget.reminder.inventory != null) ...[
// //                       const SizedBox(height: 4),
// //                       RichText(
// //                         text: TextSpan(
// //                           text: "Remain ",
// //                           style: const TextStyle(
// //                             fontFamily: "Inter",
// //                             fontSize: 11,
// //                             color: Color(0xFF64748B),
// //                           ),
// //                           children: [
// //                             TextSpan(
// //                               text: "${widget.reminder.inventory}",
// //                               style: const TextStyle(
// //                                 fontWeight: FontWeight.bold,
// //                                 color: Colors.red,
// //                               ),
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                     ]
// //                   ],
// //                 ),
// //
// //                 Column(
// //                   crossAxisAlignment: CrossAxisAlignment.end,
// //                   children: [
// //                     IconButton(
// //                       icon: const Icon(Icons.delete_outline, color:Color(0xFF64748B)),
// //                       onPressed:(){
// //                         print("deletealarm:${widget.reminder.id}");
// //                         _deletealarm(widget.reminder.id);
// //                       } ,
// //                     ),
// //                   ],
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //   Future<void> _deletealarm(int id) async {
// //
// //
// //     setState(() {
// //       isLoadingdelete = true;
// //     });
// //
// //     try {
// //       final result = await AlarmController().deleteAlarm(id!);
// //
// //       if (result != null && result["status"] == true) {
// //         print("Alarm deleted successfully");
// //         Fluttertoast.showToast(
// //           msg:result["message"],
// //           backgroundColor: Colors.black,
// //           textColor: Colors.white,
// //         );
// //         //widget.onDelete();
// //         widget.onDelete();
// //         Navigator.pop(context);
// //       } else {
// //         Fluttertoast.showToast(
// //           msg:result?["message"],
// //           backgroundColor: Colors.black,
// //           textColor: Colors.white,
// //         );
// //         print(result?["message"] ?? "Delete failed");
// //       }
// //     } catch (e) {
// //       Fluttertoast.showToast(
// //         msg: "Something went wrong",
// //         backgroundColor: Colors.red,
// //         textColor: Colors.white,
// //       );
// //     } finally {
// //       if (mounted) {
// //         setState(() {
// //           isLoadingdelete = false;
// //         });
// //       }
// //     }
// //   }
// //
// //   Widget _buildHighlightedCard(BuildContext context) {
// //     return Container(
// //       margin: const EdgeInsets.only(bottom: 16),
// //       decoration: BoxDecoration(
// //         color: const Color(0xFFE8F2FF),
// //         borderRadius: BorderRadius.circular(16),
// //         boxShadow: [
// //           BoxShadow(
// //             color: const Color(0xFF0F3661).withOpacity(0.05),
// //             blurRadius: 12,
// //             offset: const Offset(0, 6),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // Dark Blue Header Section
// //           Container(
// //             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //             decoration: const BoxDecoration(
// //               color: Color(0xFF3B6085),
// //               borderRadius: BorderRadius.only(
// //                 topLeft: Radius.circular(16),
// //                 topRight: Radius.circular(16),
// //               ),
// //             ),
// //             child: Row(
// //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //               children: [
// //                 Text(
// //                   widget.reminder.time,
// //                   style: const TextStyle(
// //                     fontFamily: "Inter",
// //                     fontSize: 16,
// //                     fontWeight: FontWeight.w700,
// //                     color: Colors.white,
// //                   ),
// //                 ),
// //                 Text(
// //                   getWeekDays(widget.reminder.weekdays),
// //                   style: const TextStyle(
// //                     fontFamily: "Inter",
// //                     fontSize: 12,
// //                     color: Colors.white70,
// //                     fontWeight: FontWeight.w400,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           // Body Section
// //           Padding(
// //             padding: const EdgeInsets.all(16),
// //             child: Row(
// //               children: [
// //                 // Dark Blue Dashed Circle with Pill Bottle Icon
// //                 const DashedCircle(
// //                   color: Color(0xFF3B6085),
// //                   child: Icon(
// //                     Icons.medication_liquid_outlined,
// //                     color: Color(0xFF3B6085),
// //                     size: 24,
// //                   ),
// //                 ),
// //                 const SizedBox(width: 16),
// //                 // Med Name and Info
// //                 Expanded(
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       Text(
// //                         widget.reminder.medicineName,
// //                         style: const TextStyle(
// //                           fontFamily: "Inter",
// //                           fontSize: 16,
// //                           fontWeight: FontWeight.w600,
// //                           color: Color(0xFF0F3661),
// //                         ),
// //                       ),
// //                       const SizedBox(height: 4),
// //                       Text(
// //                         "${widget.reminder.dosage} mg",
// //                         style: const TextStyle(
// //                           fontFamily: "Inter",
// //                           fontSize: 12,
// //                           color: Color(0xFF3B6085),
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //                 // Quantities on the right
// //                 Text(
// //                   "x ${widget.reminder.quantity}",
// //                   style: const TextStyle(
// //                     fontFamily: "Inter",
// //                     fontSize: 15,
// //                     fontWeight: FontWeight.bold,
// //                     color: Color(0xFF0F3661),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// import 'dart:convert';
//
// import 'package:azpire_new/Model/medicine_model.dart';
// import 'package:azpire_new/View/Dashboard_screen.dart';
// import 'package:azpire_new/cling_ble_service.dart';
// import 'package:azpire_new/utils/apptext.dart';
// import 'package:azpire_new/widgets/appheader.dart';
// import 'package:flutter/material.dart';
// import 'package:azpire_new/View/alerts_screen.dart';
// import 'package:azpire_new/View/history_screen.dart';
// import 'package:azpire_new/View/pharmacy_screen.dart';
// import 'package:azpire_new/View/doctor_screen.dart';
// import 'package:azpire_new/View/guardian_screen.dart';
// import 'package:azpire_new/utils/appimages.dart';
// import 'package:expandable_page_view/expandable_page_view.dart';
// import 'package:get/get.dart';
// import 'package:azpire_new/View/nudges_screen.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../Controller/alarm_controller.dart';
// import 'package:fluttertoast/fluttertoast.dart';
//
//
// class MedsAlarmScreen extends StatefulWidget {
//   const MedsAlarmScreen({Key? key}) : super(key: key);
//
//   @override
//   State<MedsAlarmScreen> createState() => _MedsAlarmScreenState();
// }
//
// class _MedsAlarmScreenState extends State<MedsAlarmScreen> {
//   // Local state to keep track of active quick access tab for UI presentation
//   String _activeCategory = "Nudges";
//   final List<String> _categories = ["Nudges"];
//   late PageController _pageController;
//   String? _registeredDevice;
//   var name;
//   @override
//   void initState() {
//     super.initState();
//     _pageController = PageController(initialPage: 0);
//     loaddata();
//     loadAlarms();
//
//   }
//   final AlarmController alarmController = AlarmController();
//   Future<void> loadAlarms() async {
//     setState(() {
//       isLoading = true;
//     });
//
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       String userId = prefs.getString("user_id") ?? "";
//
//       alarmGroups = await alarmController.getAlarmList(int.parse(userId));
//
//       print("Alarm Group Count: ${alarmGroups.length}");
//     } catch (e) {
//       print("Error loading alarms: $e");
//     } finally {
//       if (mounted) {
//         setState(() {
//           isLoading = false;
//         });
//       }
//     }
//   }
//   // Future<void> loadAlarms() async {
//   //   final prefs = await SharedPreferences.getInstance();
//   //
//   //   String userId = prefs.getString("user_id") ?? "";
//   //
//   //   reminders = await alarmController.getAlarmList(int.parse(userId));
//   //
//   //   print("Alarm Count: ${reminders.length}");
//   //
//   //   setState(() {
//   //     isLoading = false;
//   //   });
//   // }
//   Future<void> loaddata() async {
//     final SharedPreferences prefs = await SharedPreferences.getInstance();
//     await Future.delayed(Duration(seconds: 2));
//     name = prefs.getString('name');
//     if (mounted) {
//       setState(() {
//         //user_id = prefs.getString('user_id');
//         name = prefs.getString('name');
//         // mobile_no = prefs.getString('mobile_no');
//         // email = prefs.getString('email');
//         // pofileimage = prefs.getString('pofile');
//         // isLoading = false;
//       });
//     }
//
//     if (prefs.getString("name") != null) {
//       await prefs.setString("username", prefs.getString("name")!);
//     }
//
//   }
//
//   @override
//   void dispose() {
//     _pageController.dispose();
//     super.dispose();
//   }
//
//   Future<bool> _onWillPop() async {
//     Get.to(()=>DashboardScreen(deviceID: ''));
//     return true;
//   }
//   List<AlarmGroup> alarmGroups = [];
//   bool isLoading = false;
//
//
//   Widget _buildHubButton({
//     required String imagePath,
//     required String label,
//     required VoidCallback onTap,
//   }) {
//     final bool isActive = _activeCategory == label;
//     final bool showCircularBg = isActive && label == "Nudges";
//
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           _activeCategory = label;
//         });
//         onTap();
//       },
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             width: 56,
//             height: 56,
//             decoration: BoxDecoration(
//               color: showCircularBg ? const Color(0xFFE8EFFF) : Colors.transparent,
//               shape: BoxShape.circle,
//             ),
//             child: Center(
//               child: Image.asset(
//                 imagePath,
//                 width: 24,
//                 height: 24,
//                 color: isActive ? const Color(0xFF0F3661) : const Color(0xFF6B7280),
//               ),
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             label,
//             style: TextStyle(
//               fontFamily: "Inter",
//               fontSize: 12,
//               fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
//               color: isActive ? const Color(0xFF0F3661) : const Color(0xFF6B7280),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildNudgesPage() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           ...alarmGroups.map((group) => GestureDetector(
//             onTap: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) => NudgesScreen(
//                     //reminder: reminder
//                   ),
//                 ),
//               );
//             },
//             child: AlarmGroupCard(group: group, onDelete: loadAlarms,),
//           )).toList(),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildHistoryPage() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
//       child: Container(
//         padding: const EdgeInsets.all(24),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.02),
//               blurRadius: 10,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: const Center(
//           child: Text(
//             "No medication history recorded yet.",
//             style: TextStyle(
//               fontFamily: "Inter",
//               fontSize: 14,
//               color: Color(0xFF64748B),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildPharmacyPage() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
//       child: Column(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(16),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.02),
//                   blurRadius: 10,
//                   offset: const Offset(0, 4),
//                 ),
//               ],
//             ),
//             child: Row(
//               children: [
//                 const CircleAvatar(
//                   backgroundColor: Color(0xFFE8EFFF),
//                   child: Icon(Icons.local_pharmacy, color: Color(0xFF0F3661)),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: const [
//                       Text(
//                         "Walgreens Pharmacy",
//                         style: TextStyle(
//                           fontFamily: "Inter",
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: Color(0xFF1E293B),
//                         ),
//                       ),
//                       SizedBox(height: 4),
//                       Text(
//                         "9292928867",
//                         style: TextStyle(
//                           fontFamily: "Inter",
//                           fontSize: 14,
//                           color: Color(0xFF64748B),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.chevron_right, color: Color(0xFF0F3661)),
//                   onPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(builder: (context) => const PharmacyScreen()),
//                     );
//                   },
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 16),
//           SizedBox(
//             width: double.infinity,
//             height: 48,
//             child: OutlinedButton(
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const PharmacyScreen()),
//                 );
//               },
//               style: OutlinedButton.styleFrom(
//                 side: const BorderSide(color: Color(0xFF0F3661), width: 1.5),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(24),
//                 ),
//               ),
//               child: const Text(
//                 "+ Manage Pharmacies",
//                 style: TextStyle(
//                   color: Color(0xFF0F3661),
//                   fontSize: 15,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildDoctorPage() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
//       child: Column(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(16),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.02),
//                   blurRadius: 10,
//                   offset: const Offset(0, 4),
//                 ),
//               ],
//             ),
//             child: Row(
//               children: [
//                 const CircleAvatar(
//                   backgroundColor: Color(0xFFE8EFFF),
//                   child: Icon(Icons.medical_services_outlined, color: Color(0xFF0F3661)),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: const [
//                       Text(
//                         "Dr. Srinivasan",
//                         style: TextStyle(
//                           fontFamily: "Inter",
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: Color(0xFF1E293B),
//                         ),
//                       ),
//                       SizedBox(height: 4),
//                       Text(
//                         "9292928867",
//                         style: TextStyle(
//                           fontFamily: "Inter",
//                           fontSize: 14,
//                           color: Color(0xFF64748B),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.chevron_right, color: Color(0xFF0F3661)),
//                   onPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(builder: (context) => const DoctorScreen()),
//                     );
//                   },
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 16),
//           SizedBox(
//             width: double.infinity,
//             height: 48,
//             child: OutlinedButton(
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const DoctorScreen()),
//                 );
//               },
//               style: OutlinedButton.styleFrom(
//                 side: const BorderSide(color: Color(0xFF0F3661), width: 1.5),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(24),
//                 ),
//               ),
//               child: const Text(
//                 "+ Manage Doctors",
//                 style: TextStyle(
//                   color: Color(0xFF0F3661),
//                   fontSize: 15,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildGuardianPage() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
//       child: Column(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(16),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.02),
//                   blurRadius: 10,
//                   offset: const Offset(0, 4),
//                 ),
//               ],
//             ),
//             child: Row(
//               children: [
//                 const CircleAvatar(
//                   backgroundColor: Color(0xFFE8EFFF),
//                   child: Icon(Icons.shield_outlined, color: Color(0xFF0F3661)),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: const [
//                       Text(
//                         "Sakthi (Guardian)",
//                         style: TextStyle(
//                           fontFamily: "Inter",
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: Color(0xFF1E293B),
//                         ),
//                       ),
//                       SizedBox(height: 4),
//                       Text(
//                         "9292928867",
//                         style: TextStyle(
//                           fontFamily: "Inter",
//                           fontSize: 14,
//                           color: Color(0xFF64748B),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.chevron_right, color: Color(0xFF0F3661)),
//                   onPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(builder: (context) => const GuardianScreen()),
//                     );
//                   },
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 16),
//           SizedBox(
//             width: double.infinity,
//             height: 48,
//             child: OutlinedButton(
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const GuardianScreen()),
//                 );
//               },
//               style: OutlinedButton.styleFrom(
//                 side: const BorderSide(color: Color(0xFF0F3661), width: 1.5),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(24),
//                 ),
//               ),
//               child: const Text(
//                 "+ Manage Guardians",
//                 style: TextStyle(
//                   color: Color(0xFF0F3661),
//                   fontSize: 15,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final double screenWidth = MediaQuery.of(context).size.width;
//     final bool isTablet = screenWidth > 600;
//
//     return WillPopScope(
//       onWillPop:_onWillPop,
//       child: Scaffold(
//         backgroundColor: const Color(0xFFEEF2F6), // Soft light grey-blue Figma background
//         body: SafeArea(
//           child: Center(
//             child: ConstrainedBox(
//               constraints: BoxConstraints(
//                 maxWidth: isTablet ? 850 : double.infinity,
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // White Top Container (Header, Tabs, Greeting)
//                   Container(
//                     color: Colors.white,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         AppHeader(
//                           title: AppText.meds_remainder,
//                           onBackPressed: _onWillPop,
//                         ),
//                         Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
//
//                         // Tab / Quick Access Bar
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               // _buildHubButton(
//                               //   imagePath: Appimages.nudges,
//                               //   label: "Nudges",
//                               //   onTap: () {
//                               //     _pageController.animateToPage(
//                               //       0,
//                               //       duration: const Duration(milliseconds: 300),
//                               //       curve: Curves.easeInOut,
//                               //     );
//                               //   },
//                               // ),
//                               _buildHubButton(
//                                 imagePath: Appimages.nudges,
//                                 label: "Nudges",
//                                 onTap: () {
//                                   Navigator.push(
//                                     context,
//                                     MaterialPageRoute(
//                                       builder: (_) => NudgesScreen(
//                                         // reminder: reminders.first, // pass the required reminder
//                                       ),
//                                     ),
//                                   ).then((_) {
//                                     setState(() {
//                                       _activeCategory = "Nudges";
//                                     });
//                                   });
//                                 },
//                               ),
//                               _buildHubButton(
//                                 imagePath: Appimages.history,
//                                 label: "History",
//                                 onTap: () {
//                                   Navigator.push(
//                                     context,
//                                     MaterialPageRoute(builder: (context) => const HistoryScreen()),
//                                   ).then((_) {
//                                     setState(() {
//                                       _activeCategory = "Nudges";
//                                     });
//                                     _pageController.jumpToPage(0);
//                                   });
//                                 },
//                               ),
//                               _buildHubButton(
//                                 imagePath: Appimages.pharmacy,
//                                 label: "Pharmacy",
//                                 onTap: () {
//                                   Navigator.push(
//                                     context,
//                                     MaterialPageRoute(builder: (context) => const PharmacyScreen()),
//                                   ).then((_) {
//                                     setState(() {
//                                       _activeCategory = "Nudges";
//                                     });
//                                     _pageController.jumpToPage(0);
//                                   });
//                                 },
//                               ),
//                               _buildHubButton(
//                                 imagePath: Appimages.doctor,
//                                 label: "Doctor",
//                                 onTap: () {
//                                   Navigator.push(
//                                     context,
//                                     MaterialPageRoute(builder: (context) => const DoctorScreen()),
//                                   ).then((_) {
//                                     setState(() {
//                                       _activeCategory = "Nudges";
//                                     });
//                                     _pageController.jumpToPage(0);
//                                   });
//                                 },
//                               ),
//                               _buildHubButton(
//                                 imagePath: Appimages.guardian,
//                                 label: "Guardian",
//                                 onTap: () {
//                                   Navigator.push(
//                                     context,
//                                     MaterialPageRoute(builder: (context) => const GuardianScreen()),
//                                   ).then((_) {
//                                     setState(() {
//                                       _activeCategory = "Nudges";
//                                     });
//                                     _pageController.jumpToPage(0);
//                                   });
//                                 },
//                               ),
//                             ],
//                           ),
//                         ),
//
//                         // Greeting Banner Section
//                         Padding(
//                           padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 20.0),
//                           child: RichText(
//                             text:  TextSpan(
//                               text: "Dear ",
//                               style: TextStyle(
//                                 fontFamily: "Inter",
//                                 fontSize: 15,
//                                 color: Color(0xFF475569),
//                                 height: 1.5,
//                               ),
//                               children: [
//                                 TextSpan(
//                                   text: "$name",
//                                   style: TextStyle(
//                                     fontWeight: FontWeight.bold,
//                                     color: Color(0xFF2E7D32),
//                                   ),
//                                 ),
//                                 TextSpan(
//                                   text: ", please take your medications as prescribed in order to maintain good health.",
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   Expanded(
//                     child: isLoading
//                         ? const Center(
//                       child: CircularProgressIndicator(),
//                     )
//                         : alarmGroups.isEmpty
//                         ? const Center(
//                       child: Text(
//                         "No Alarm",
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                     )
//                         : ListView.builder(
//                       physics: const BouncingScrollPhysics(),
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 16,
//                         vertical: 16,
//                       ),
//                       itemCount: alarmGroups.length,
//                       itemBuilder: (context, index) {
//                         return AlarmGroupCard(
//                           group: alarmGroups[index],
//                           onDelete: loadAlarms,
//                         );
//                       },
//                     ),
//                   ),
//                   // reminders.length!=0?
//                   // Expanded(
//                   //   child: isLoading
//                   //       ? const Center(child: CircularProgressIndicator())
//                   //       : ListView.builder(
//                   //     physics: const BouncingScrollPhysics(),
//                   //     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//                   //     itemCount: reminders.length,
//                   //     itemBuilder: (context, index) {
//                   //       return MedicationCard(reminder: reminders[index], onDelete: loadAlarms,);
//                   //     },
//                   //   ),
//                   // )
//                   //     :       Column(
//                   //   crossAxisAlignment: CrossAxisAlignment.center,
//                   //   children: [
//                   //     // Time and Frequency Header
//                   //     Padding(
//                   //       padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 155),
//                   //       child: Row(
//                   //         mainAxisAlignment: MainAxisAlignment.center,
//                   //         children: [
//                   //           Text(
//                   //             "No Alarm",
//                   //             style: const TextStyle(
//                   //               fontFamily: "Inter",
//                   //               fontSize: 16,
//                   //               fontWeight: FontWeight.w700,
//                   //               color: Color(0xFF1E293B),
//                   //             ),
//                   //           ),
//                   //
//                   //         ],
//                   //       ),
//                   //     ),
//                   //     // Thin divider line
//                   //
//                   //   ],
//                   // ),
//
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class DashedCirclePainter extends CustomPainter {
//   final Color color;
//   final double strokeWidth;
//   final int dashesCount;
//   final double gapPercentage;
//
//   DashedCirclePainter({
//     required this.color,
//     required this.strokeWidth,
//     required this.dashesCount,
//     required this.gapPercentage,
//   });
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final double radius = size.width / 2;
//     final double centerX = size.width / 2;
//     final double centerY = size.height / 2;
//
//     final Paint paint = Paint()
//       ..color = color
//       ..strokeWidth = strokeWidth
//       ..style = PaintingStyle.stroke;
//
//     final double dashAngle = (2 * 3.141592653589793) / dashesCount;
//     final double arcLength = dashAngle * (1 - gapPercentage);
//
//     for (int i = 0; i < dashesCount; i++) {
//       final double startAngle = i * dashAngle;
//       canvas.drawArc(
//         Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
//         startAngle,
//         arcLength,
//         false,
//         paint,
//       );
//     }
//   }
//
//   @override
//   bool shouldRepaint(covariant DashedCirclePainter oldDelegate) {
//     return oldDelegate.color != color ||
//         oldDelegate.strokeWidth != strokeWidth ||
//         oldDelegate.dashesCount != dashesCount ||
//         oldDelegate.gapPercentage != gapPercentage;
//   }
// }
//
// class DashedCircle extends StatelessWidget {
//   final Widget child;
//   final Color color;
//   final double strokeWidth;
//   final int dashesCount;
//   final double gapPercentage;
//   final double size;
//
//   const DashedCircle({
//     Key? key,
//     required this.child,
//     this.color = Colors.grey,
//     this.strokeWidth = 1.5,
//     this.dashesCount = 14,
//     this.gapPercentage = 0.35,
//     this.size = 46,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return CustomPaint(
//       painter: DashedCirclePainter(
//         color: color,
//         strokeWidth: strokeWidth,
//         dashesCount: dashesCount,
//         gapPercentage: gapPercentage,
//       ),
//       child: SizedBox(
//         width: size,
//         height: size,
//         child: Center(child: child),
//       ),
//     );
//   }
// }
//
// class AlarmGroupCard extends StatefulWidget {
//   final AlarmGroup group;
//   final VoidCallback onDelete;
//
//   const AlarmGroupCard({
//     Key? key,
//     required this.group,
//     required this.onDelete,
//   }) : super(key: key);
//
//   @override
//   State<AlarmGroupCard> createState() => _AlarmGroupCardState();
// }
//
// class _AlarmGroupCardState extends State<AlarmGroupCard> {
//   bool isLoadingDelete = false;
//
//   String getWeekDays(List<int> days) {
//     if (days.length == 7 &&
//         List.generate(7, (i) => i).every((e) => days.contains(e))) {
//       return "Everyday";
//     }
//
//     const names = [
//       "Sun",
//       "Mon",
//       "Tue",
//       "Wed",
//       "Thu",
//       "Fri",
//       "Sat",
//     ];
//
//     return days.map((e) => names[e]).join(", ");
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // One card per (time, weekdays) group. The time/weekdays header is
//     // rendered exactly once for the whole card -- when a group has more
//     // than one medicine, every medicine after the first is rendered as a
//     // plain row with no repeated header, matching the "everyday" style
//     // group shown in the reference screenshot.
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.02),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header -- time + weekdays, shown ONCE regardless of how many
//           // medicines are in this group.
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   widget.group.time,
//                   style: const TextStyle(
//                     fontFamily: "Inter",
//                     fontSize: 16,
//                     fontWeight: FontWeight.w700,
//                     color: Color(0xFF1E293B),
//                   ),
//                 ),
//                 Text(
//                   getWeekDays(widget.group.weekdays),
//                   style: const TextStyle(
//                     fontFamily: "Inter",
//                     fontSize: 12,
//                     color: Color(0xFF64748B),
//                     fontWeight: FontWeight.w400,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Divider(
//             height: 1,
//             thickness: 0.8,
//             color: Colors.grey.shade100,
//           ),
//           // One row per medicine in the group -- no header repeated here.
//           for (int i = 0; i < widget.group.medicines.length; i++) ...[
//             _buildMedicineRow(widget.group.medicines[i]),
//             if (i != widget.group.medicines.length - 1)
//               Divider(
//                 height: 1,
//                 thickness: 0.8,
//                 indent: 16,
//                 endIndent: 16,
//                 color: Colors.grey.shade100,
//               ),
//           ],
//         ],
//       ),
//     );
//   }
//
//   Widget _buildMedicineRow(AlarmMedicineItem medicine) {
//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: Row(
//         children: [
//           // Dashed Circle with Pill Bottle Icon
//           DashedCircle(
//             color: Colors.grey.shade300,
//             child: const Icon(
//               Icons.medication_liquid_outlined,
//               color: Color(0xFF94A3B8),
//               size: 24,
//             ),
//           ),
//           const SizedBox(width: 16),
//           // Med name (+ pharmacy, if present)
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   medicine.medicineName,
//                   style: const TextStyle(
//                     fontFamily: "Inter",
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                     color: Color(0xFF1E293B),
//                   ),
//                 ),
//                 if (medicine.pharmacyName.isNotEmpty) ...[
//                   const SizedBox(height: 4),
//                   Text(
//                     medicine.pharmacyName,
//                     style: const TextStyle(
//                       fontFamily: "Inter",
//                       fontSize: 12,
//                       color: Color(0xFF64748B),
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//           Med Name and Info
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                 medicine.medicineName,
//                   style: const TextStyle(
//                     fontFamily: "Inter",
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                     color: Color(0xFF1E293B),
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   medicine.dosage,
//                   style: const TextStyle(
//                     fontFamily: "Inter",
//                     fontSize: 12,
//                     color: Color(0xFF64748B),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // Quantities on the right
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             children: [
//               Text(
//                 "x ${medicine.quantity}",
//                 style: const TextStyle(
//                   fontFamily: "Inter",
//                   fontSize: 15,
//                   fontWeight: FontWeight.bold,
//                   color: Color(0xFF2E7D32),
//                 ),
//               ),
//               if (medicine.inventory != null) ...[
//                 const SizedBox(height: 4),
//                 RichText(
//                   text: TextSpan(
//                     text: "Remain ",
//                     style: const TextStyle(
//                       fontFamily: "Inter",
//                       fontSize: 11,
//                       color: Color(0xFF64748B),
//                     ),
//                     children: [
//                       TextSpan(
//                         text: "${medicine.inventory}",
//                         style: const TextStyle(
//                           fontWeight: FontWeight.bold,
//                           color: Colors.red,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ]
//             ],
//           ),
//
//           IconButton(
//             icon: const Icon(Icons.delete_outline, color: Color(0xFF64748B)),
//             onPressed: () {
//               print("deletealarm:${medicine.alarmId}");
//               _deleteAlarm(medicine.alarmId);
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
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
//         widget.onDelete();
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
// }
import 'dart:convert';

import 'package:azpire_new/Model/medicine_model.dart';
import 'package:azpire_new/View/Dashboard_screen.dart';
import 'package:azpire_new/cling_ble_service.dart';
import 'package:azpire_new/utils/apptext.dart';
import 'package:azpire_new/widgets/appheader.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:azpire_new/View/alerts_screen.dart';
import 'package:azpire_new/View/history_screen.dart';
import 'package:azpire_new/View/pharmacy_screen.dart';
import 'package:azpire_new/View/doctor_screen.dart';
import 'package:azpire_new/View/guardian_screen.dart';
import 'package:azpire_new/utils/appimages.dart';
import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:get/get.dart';
import 'package:azpire_new/View/nudges_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Controller/alarm_controller.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../utils/app_color.dart';
import 'package:azpire_new/widgets/dash_circle.dart';

import 'add_new_meds_screen.dart';

class MedsAlarmScreen extends StatefulWidget {
  const MedsAlarmScreen({Key? key}) : super(key: key);

  @override
  State<MedsAlarmScreen> createState() => _MedsAlarmScreenState();
}

class _MedsAlarmScreenState extends State<MedsAlarmScreen> {
  // Local state to keep track of active quick access tab for UI presentation
  String _activeCategory = "Nudges";
  final List<String> _categories = ["Nudges"];
  late PageController _pageController;
  String? _registeredDevice;
  //var name;
  String name = "";
  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    loaddata();
    loadAlarms();

  }
  final AlarmController alarmController = AlarmController();
  Future<void> loadAlarms() async {
    setState(() {
      isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      String userId = prefs.getString("user_id") ?? "";

      alarmGroups = await alarmController.getAlarmList(int.parse(userId));

      print("Alarm Group Count: ${alarmGroups.length}");
    } catch (e) {
      print("Error loading alarms: $e");
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
  // Future<void> loadAlarms() async {
  //   final prefs = await SharedPreferences.getInstance();
  //
  //   String userId = prefs.getString("user_id") ?? "";
  //
  //   reminders = await alarmController.getAlarmList(int.parse(userId));
  //
  //   print("Alarm Count: ${reminders.length}");
  //
  //   setState(() {
  //     isLoading = false;
  //   });
  // }
  // Future<void> loaddata() async {
  //   final SharedPreferences prefs = await SharedPreferences.getInstance();
  //   await Future.delayed(Duration(seconds: 2));
  //   name = prefs.getString('name');
  //   if (mounted) {
  //     setState(() {
  //       //user_id = prefs.getString('user_id');
  //       name = prefs.getString('name');
  //       // mobile_no = prefs.getString('mobile_no');
  //       // email = prefs.getString('email');
  //       // pofileimage = prefs.getString('pofile');
  //       // isLoading = false;
  //     });
  //   }
  //
  //   if (prefs.getString("name") != null) {
  //     await prefs.setString("username", prefs.getString("name")!);
  //   }
  //
  // }

  Future<void> loaddata() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      name = prefs.getString('name') ?? "";
    });

    if (name.isNotEmpty) {
      await prefs.setString("username", name);
    }
  }
  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    Get.back();
    return true;
  }
  List<AlarmGroup> alarmGroups = [];
  bool isLoading = false;


  Widget _buildHubButton({
    required String imagePath,
    required String label,
    required VoidCallback onTap,
  }) {
    final bool isActive = _activeCategory == label;
    final bool showCircularBg = isActive && label == "Nudges";

    return GestureDetector(
      onTap: () {
        setState(() {
          _activeCategory = label;
        });
        onTap();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: showCircularBg ? const Color(0xFFE8EFFF) : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Image.asset(
                imagePath,
                width: 24,
                height: 24,
                color: isActive ? const Color(0xFF0F3661) : const Color(0xFF6B7280),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? const Color(0xFF0F3661) : const Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }
  int _quickAccessPage = 0;
  final PageController _quickAccessController = PageController();

  final List<Map<String, dynamic>> _quickAccessItems = [
    {
      'image': Appimages.nudges,
      'label': 'Nudges',
    },
    {
      'image': Appimages.addmeds,
      'label': 'Add Meds',
    },
    {
      'image': Appimages.history,
      'label': 'History',
    },
    {
      'image': Appimages.pharmacy,
      'label': 'Pharmacy',
    },
    {
      'image': Appimages.doctor,
      'label': 'Doctor',
    },
    {
      'image': Appimages.guardian,
      'label': 'Guardian',
    },
  ];
  void _handleQuickAccessTap(String label) {
    switch (label) {
      case 'Nudges':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NudgesScreen(
              alarmgroupid: '',
            ),
          ),
        ).then((_) {
          if (!mounted) return;
          setState(() {
            _activeCategory = "Nudges";
          });
        });
        break;

      case 'Add Meds':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddNewMedsScreen(
              isUpdate: false,
              alarmgroupid: "",
            ),
          ),
        ).then((_) {
          if (!mounted) return;
          setState(() {
            _activeCategory = "Nudges";
          });
          _pageController.jumpToPage(0);
        });
        break;

      case 'History':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const HistoryScreen(),
          ),
        ).then((_) {
          if (!mounted) return;
          setState(() {
            _activeCategory = "Nudges";
          });
          _pageController.jumpToPage(0);
        });
        break;

      case 'Pharmacy':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const PharmacyScreen(),
          ),
        ).then((_) {
          if (!mounted) return;
          setState(() {
            _activeCategory = "Nudges";
          });
          _pageController.jumpToPage(0);
        });
        break;

      case 'Doctor':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const DoctorScreen(),
          ),
        ).then((_) {
          if (!mounted) return;
          setState(() {
            _activeCategory = "Nudges";
          });
          _pageController.jumpToPage(0);
        });
        break;

      case 'Guardian':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const GuardianScreen(),
          ),
        ).then((_) {
          if (!mounted) return;
          setState(() {
            _activeCategory = "Nudges";
          });
          _pageController.jumpToPage(0);
        });
        break;
    }
  }
  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth > 600;

    return WillPopScope(
      onWillPop:_onWillPop,
      child: Scaffold(
        backgroundColor: const Color(0xFFEEF2F6), // Soft light grey-blue Figma background
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isTablet ? 850 : double.infinity,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // White Top Container (Header, Tabs, Greeting)
                  Container(
                    color: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppHeader(
                          title: AppText.medicine,
                          onBackPressed: _onWillPop,
                        ),
                        Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
                        // Padding(
                        //   padding: const EdgeInsets.symmetric(
                        //     horizontal: 16.0,
                        //     vertical: 16.0,
                        //   ),
                        //   child: Row(
                        //     children: [
                        //       // LEFT ARROW
                        //       IconButton(
                        //         onPressed: _quickAccessPage > 0
                        //             ? () {
                        //           setState(() {
                        //             _quickAccessPage--;
                        //           });
                        //         }
                        //             : null,
                        //         icon: const Icon(
                        //           Icons.arrow_back_ios,
                        //           size: 22,
                        //         ),
                        //         color: _quickAccessPage > 0
                        //             ? Colors.black
                        //             : Colors.grey.shade400,
                        //       ),
                        //
                        //       // THREE BUTTONS
                        //       Expanded(
                        //         child: Row(
                        //           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        //           children: List.generate(
                        //             3,
                        //                 (index) {
                        //               final itemIndex =
                        //                   (_quickAccessPage * 3) + index;
                        //
                        //               if (itemIndex >= _quickAccessItems.length) {
                        //                 return const SizedBox();
                        //               }
                        //
                        //               final item = _quickAccessItems[itemIndex];
                        //
                        //               return _buildHubButton(
                        //                 imagePath: item['image'],
                        //                 label: item['label'],
                        //                 onTap: () {
                        //                   _handleQuickAccessTap(item['label']);
                        //                 },
                        //               );
                        //             },
                        //           ),
                        //         ),
                        //       ),
                        //
                        //       // RIGHT ARROW
                        //       IconButton(
                        //         onPressed: _quickAccessPage < 1
                        //             ? () {
                        //           setState(() {
                        //             _quickAccessPage++;
                        //           });
                        //         }
                        //             : null,
                        //         icon: const Icon(
                        //           Icons.arrow_forward_ios,
                        //           size: 22,
                        //         ),
                        //         color: _quickAccessPage < 1
                        //             ? Colors.black
                        //             : Colors.grey.shade400,
                        //       ),
                        //     ],
                        //   ),
                        // ),


                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8.0,
                            vertical: 16.0,
                          ),
                          child: Row(
                            children: [
                              // LEFT ARROW
                              IconButton(
                                onPressed: _quickAccessPage > 0
                                    ? () {
                                  _quickAccessController.previousPage(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  );
                                }
                                    : null,
                                icon: const Icon(
                                  Icons.arrow_back_ios,
                                  size: 20,
                                ),
                                color: _quickAccessPage > 0
                                    ? Colors.black
                                    : Colors.grey.shade400,
                              ),

                              // SWIPE AREA
                              Expanded(
                                child: SizedBox(
                                  height: 90,
                                  child: PageView.builder(
                                    controller: _quickAccessController,
                                    itemCount: 2,
                                    onPageChanged: (index) {
                                      setState(() {
                                        _quickAccessPage = index;
                                      });
                                    },
                                    itemBuilder: (context, pageIndex) {
                                      final startIndex = pageIndex * 3;

                                      return Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                        children: List.generate(3, (index) {
                                          final itemIndex = startIndex + index;

                                          final item = [
                                            {
                                              'image': Appimages.nudges,
                                              'label': 'Nudges',
                                            },
                                            {
                                              'image': Appimages.addmeds,
                                              'label': 'Add Meds',
                                            },
                                            {
                                              'image': Appimages.history,
                                              'label': 'History',
                                            },
                                            {
                                              'image': Appimages.pharmacy,
                                              'label': 'Pharmacy',
                                            },
                                            {
                                              'image': Appimages.doctor,
                                              'label': 'Doctor',
                                            },
                                            {
                                              'image': Appimages.guardian,
                                              'label': 'Guardian',
                                            },
                                          ][itemIndex];

                                          return _buildHubButton(
                                            imagePath: item['image']!,
                                            label: item['label']!,
                                            onTap: () {
                                              _handleQuickAccessTap(item['label']!);
                                            },
                                          );
                                        }),
                                      );
                                    },
                                  ),
                                ),
                              ),

                              // RIGHT ARROW
                              IconButton(
                                onPressed: _quickAccessPage < 1
                                    ? () {
                                  _quickAccessController.nextPage(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  );
                                }
                                    : null,
                                icon: const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 20,
                                ),
                                color: _quickAccessPage < 1
                                    ? Colors.black
                                    : Colors.grey.shade400,
                              ),
                            ],
                          ),
                        ),
                        // Tab / Quick Access Bar
                        // Padding(
                        //   padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                        //   child: Row(
                        //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //     children: [
                        //       // _buildHubButton(
                        //       //   imagePath: Appimages.nudges,
                        //       //   label: "Nudges",
                        //       //   onTap: () {
                        //       //     _pageController.animateToPage(
                        //       //       0,
                        //       //       duration: const Duration(milliseconds: 300),
                        //       //       curve: Curves.easeInOut,
                        //       //     );
                        //       //   },
                        //       // ),
                        //       _buildHubButton(
                        //         imagePath: Appimages.nudges,
                        //         label: "Nudges",
                        //         onTap: () {
                        //           Navigator.push(
                        //             context,
                        //             MaterialPageRoute(
                        //               builder: (_) => NudgesScreen(alarmgroupid: '',
                        //                 // reminder: reminders.first, // pass the required reminder
                        //               ),
                        //             ),
                        //           ).then((_) {
                        //             setState(() {
                        //               _activeCategory = "Nudges";
                        //             });
                        //           });
                        //         },
                        //       ),
                        //       _buildHubButton(
                        //         imagePath: Appimages.addmeds,
                        //         label: "Add Meds",
                        //         onTap: () {
                        //           Navigator.push(
                        //             context,
                        //             MaterialPageRoute(builder: (context) =>
                        //                 AddNewMedsScreen(isUpdate: false,alarmgroupid:"")),
                        //           ).then((_) {
                        //             setState(() {
                        //               _activeCategory = "Nudges";
                        //             });
                        //             _pageController.jumpToPage(0);
                        //           });
                        //         },
                        //       ),
                        //       _buildHubButton(
                        //         imagePath: Appimages.history,
                        //         label: "History",
                        //         onTap: () {
                        //           Navigator.push(
                        //             context,
                        //             MaterialPageRoute(builder: (context) => const HistoryScreen()),
                        //           ).then((_) {
                        //             setState(() {
                        //               _activeCategory = "Nudges";
                        //             });
                        //             _pageController.jumpToPage(0);
                        //           });
                        //         },
                        //       ),
                        //       _buildHubButton(
                        //         imagePath: Appimages.pharmacy,
                        //         label: "Pharmacy",
                        //         onTap: () {
                        //           Navigator.push(
                        //             context,
                        //             MaterialPageRoute(builder: (context) => const PharmacyScreen()),
                        //           ).then((_) {
                        //             setState(() {
                        //               _activeCategory = "Nudges";
                        //             });
                        //             _pageController.jumpToPage(0);
                        //           });
                        //         },
                        //       ),
                        //       _buildHubButton(
                        //         imagePath: Appimages.doctor,
                        //         label: "Doctor",
                        //         onTap: () {
                        //           Navigator.push(
                        //             context,
                        //             MaterialPageRoute(builder: (context) => const DoctorScreen()),
                        //           ).then((_) {
                        //             setState(() {
                        //               _activeCategory = "Nudges";
                        //             });
                        //             _pageController.jumpToPage(0);
                        //           });
                        //         },
                        //       ),
                        //       _buildHubButton(
                        //         imagePath: Appimages.guardian,
                        //         label: "Guardian",
                        //         onTap: () {
                        //           Navigator.push(
                        //             context,
                        //             MaterialPageRoute(builder: (context) => const GuardianScreen()),
                        //           ).then((_) {
                        //             setState(() {
                        //               _activeCategory = "Nudges";
                        //             });
                        //             _pageController.jumpToPage(0);
                        //           });
                        //         },
                        //       ),
                        //     ],
                        //   ),
                        // ),

                        // Greeting Banner Section
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 20.0),
                          child: RichText(
                            text:  TextSpan(
                              text: "Dear ",
                              style: TextStyle(
                                fontFamily: "Inter",
                                fontSize: 15,
                                color: Color(0xFF475569),
                                height: 1.5,
                              ),
                              children: [
                                TextSpan(
                                  text: "$name",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2E7D32),
                                  ),
                                ),
                                TextSpan(
                                  text: ", please take your medications as prescribed in order to maintain good health.",
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: isLoading
                        ? const Center(
                      child: CircularProgressIndicator(),
                    )
                        : alarmGroups.isEmpty
                        ? const Center(
                      child: Text(
                        "No Alarm",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                        : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      itemCount: alarmGroups.length,
                      itemBuilder: (context, index) {
                        return AlarmGroupCard(
                          group: alarmGroups[index],
                          onDelete: loadAlarms,
                        );
                      },
                    ),
                  ),
                  // reminders.length!=0?
                  // Expanded(
                  //   child: isLoading
                  //       ? const Center(child: CircularProgressIndicator())
                  //       : ListView.builder(
                  //     physics: const BouncingScrollPhysics(),
                  //     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  //     itemCount: reminders.length,
                  //     itemBuilder: (context, index) {
                  //       return MedicationCard(reminder: reminders[index], onDelete: loadAlarms,);
                  //     },
                  //   ),
                  // )
                  //     :       Column(
                  //   crossAxisAlignment: CrossAxisAlignment.center,
                  //   children: [
                  //     // Time and Frequency Header
                  //     Padding(
                  //       padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 155),
                  //       child: Row(
                  //         mainAxisAlignment: MainAxisAlignment.center,
                  //         children: [
                  //           Text(
                  //             "No Alarm",
                  //             style: const TextStyle(
                  //               fontFamily: "Inter",
                  //               fontSize: 16,
                  //               fontWeight: FontWeight.w700,
                  //               color: Color(0xFF1E293B),
                  //             ),
                  //           ),
                  //
                  //         ],
                  //       ),
                  //     ),
                  //     // Thin divider line
                  //
                  //   ],
                  // ),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DashedCirclePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final int dashesCount;
  final double gapPercentage;

  DashedCirclePainter({
    required this.color,
    required this.strokeWidth,
    required this.dashesCount,
    required this.gapPercentage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double radius = size.width / 2;
    final double centerX = size.width / 2;
    final double centerY = size.height / 2;

    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final double dashAngle = (2 * 3.141592653589793) / dashesCount;
    final double arcLength = dashAngle * (1 - gapPercentage);

    for (int i = 0; i < dashesCount; i++) {
      final double startAngle = i * dashAngle;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
        startAngle,
        arcLength,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant DashedCirclePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dashesCount != dashesCount ||
        oldDelegate.gapPercentage != gapPercentage;
  }
}

class DashedCircle extends StatelessWidget {
  final Widget child;
  final Color color;
  final double strokeWidth;
  final int dashesCount;
  final double gapPercentage;
  final double size;

  const DashedCircle({
    Key? key,
    required this.child,
    this.color = Colors.grey,
    this.strokeWidth = 1.5,
    this.dashesCount = 14,
    this.gapPercentage = 0.35,
    this.size = 46,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: DashedCirclePainter(
        color: color,
        strokeWidth: strokeWidth,
        dashesCount: dashesCount,
        gapPercentage: gapPercentage,
      ),
      child: SizedBox(
        width: size,
        height: size,
        child: Center(child: child),
      ),
    );
  }
}

class AlarmGroupCard extends StatefulWidget {
  final AlarmGroup group;
  final VoidCallback onDelete;

  const AlarmGroupCard({
    Key? key,
    required this.group,
    required this.onDelete,
  }) : super(key: key);

  @override
  State<AlarmGroupCard> createState() => _AlarmGroupCardState();
}

class _AlarmGroupCardState extends State<AlarmGroupCard> {
  bool isLoadingDelete = false;

  String getWeekDays(List<int> days) {
    if (days.length == 7 &&
        List.generate(7, (i) => i).every((e) => days.contains(e))) {
      return "Everyday";
    }

    const names = [
      "Sun",
      "Mon",
      "Tue",
      "Wed",
      "Thu",
      "Fri",
      "Sat",
    ];

    return days.map((e) => names[e]).join(", ");
  }

  @override
  Widget build(BuildContext context) {
    // One card per (time, weekdays) group. The time/weekdays header is
    // rendered exactly once for the whole card -- when a group has more
    // than one medicine, every medicine after the first is rendered as a
    // plain row with no repeated header, matching the "everyday" style
    // group shown in the reference screenshot.
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header -- time + weekdays, shown ONCE regardless of how many
          // medicines are in this group.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.group.time,
                  style: const TextStyle(
                    fontFamily: "Inter",
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Text(
                  getWeekDays(widget.group.weekdays),
                  style: const TextStyle(
                    fontFamily: "Inter",
                    fontSize: 12,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            thickness: 0.8,
            color: Colors.grey.shade100,
          ),
          // One row per medicine in the group -- no header repeated here.
          for (int i = 0; i < widget.group.medicines.length; i++) ...[
            _buildMedicineRow(widget.group.medicines[i]),
            if (i != widget.group.medicines.length - 1)
              Divider(
                height: 1,
                thickness: 0.8,
                indent: 16,
                endIndent: 16,
                color: Colors.grey.shade100,
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildMedicineRow(AlarmMedicineItem medicine) {
    return InkWell(
      onTap: (){
        Get.to(() => NudgesScreen(alarmgroupid:medicine.alarmgroupid));
      },
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Dashed Circle with Pill Bottle Icon
            // DashedCircle(
            //   color: Colors.grey.shade300,
            //   child: const Icon(
            //     Icons.medication_liquid_outlined,
            //     color: Color(0xFF94A3B8),
            //     size: 24,
            //   ),
            // ),
          SizedBox(
          width: 54,
          height: 54,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Dashed Circle
              // CustomPaint(
              //   size: const Size(90, 90),
              //   painter: DashedCirclePainter(
              //     color: AppColors.d_appbar,
              //     strokeWidth: 2,
              //     dashes: 30,
              //   ),
              // ),
              Container(
                width: 54,
                height: 54,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: medicine.medicineimage != null && medicine.medicineimage .isNotEmpty
                      ? CachedNetworkImage(
                    imageUrl: medicine.medicineimage ,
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
        ),
            const SizedBox(width: 16),
            // Med name + dosage
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    medicine.medicineName,
                    style: const TextStyle(
                      fontFamily: "Inter",
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${medicine.prescriptionno}  ${medicine.pharmacyName}",
                    style: const TextStyle(
                      fontFamily: "Inter",
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                    overflow: TextOverflow.ellipsis,

                  )
                ],
              ),
            ),
            // Quantity + remaining inventory, on the right

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if(medicine.approvedQty!="0.00")
                Text(
                  "x ${medicine.approvedQty}",
                  style: const TextStyle(
                    fontFamily: "Inter",
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32),
                  ),
                ),
                if (medicine.currentInventory.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  if(medicine.currentInventory!="0.00"
                  )
                  RichText(
                    text: TextSpan(
                      text: "Remain ",
                      style: const TextStyle(
                        fontFamily: "Inter",
                        fontSize: 11,
                        color: Color(0xFF64748B),
                      ),
                      children: [
                        TextSpan(
                          text: medicine.currentInventory,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            // IconButton(
            //   icon: const Icon(Icons.delete_outline, color: Color(0xFF64748B)),
            //   onPressed: () {
            //     print("deletealarm:${medicine.alarmId}");
            //     _deleteAlarm(medicine.alarmId);
            //   },
            // ),
          ],
        ),
      ),
    );
  }
}
