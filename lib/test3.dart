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
//
//   @override
//   void initState() {
//     super.initState();
//     _pageController = PageController(initialPage: 0);
//   }
//
//   @override
//   void dispose() {
//     _pageController.dispose();
//     super.dispose();
//   }
//
//   Future<bool> _onWillPop() async {
//     Get.back();
//     return true;
//   }
//
//   final List<MedicationReminder> _reminders = const [
//     MedicationReminder(
//       time: "13:03",
//       frequency: "Everyday",
//       name: "Amitriptyline 10g",
//       rxNumber: "rx929... Lotus",
//       quantity: 1,
//       remaining: 1,
//     ),
//     // MedicationReminder(
//     //   time: "13:11",
//     //   frequency: "Everyday",
//     //   name: "Amitriptyline 12g",
//     //   rxNumber: "rx929... Lotus",
//     //   quantity: 1,
//     //   remaining: 1,
//     // ),
//     // MedicationReminder(
//     //   time: "13:15",
//     //   frequency: "Everyday",
//     //   name: "Amitriptyline 20g",
//     //   rxNumber: "rx929... Lotus",
//     //   quantity: 1,
//     //   remaining: 1,
//     // ),
//     MedicationReminder(
//       time: "13:06",
//       frequency: "Everyday",
//       name: "Amitriptyline 15g",
//       rxNumber: "rfghjji... Lotus",
//       quantity: 1,
//       isHighlighted: true,
//     ),
//   ];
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
//           ..._reminders.map((reminder) => MedicationCard(reminder: reminder)).toList(),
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
//                           title: "Meds Reminder",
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
//                               _buildHubButton(
//                                 imagePath: Appimages.nudges,
//                                 label: "Nudges",
//                                 onTap: () {
//                                   _pageController.animateToPage(
//                                     0,
//                                     duration: const Duration(milliseconds: 300),
//                                     curve: Curves.easeInOut,
//                                   );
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
//                             text: const TextSpan(
//                               text: "Dear ",
//                               style: TextStyle(
//                                 fontFamily: "Inter",
//                                 fontSize: 15,
//                                 color: Color(0xFF475569),
//                                 height: 1.5,
//                               ),
//                               children: [
//                                 TextSpan(
//                                   text: "Amelia",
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
//
//                   // Scrollable Body for Pages
//                   Expanded(
//                     child: SingleChildScrollView(
//                       physics: const BouncingScrollPhysics(),
//                       child: ExpandablePageView(
//                         controller: _pageController,
//                         onPageChanged: (index) {
//                           setState(() {
//                             _activeCategory = _categories[index];
//                           });
//                         },
//                         children: [
//                           _buildNudgesPage(),
//                           // _buildHistoryPage(),
//                           // _buildPharmacyPage(),
//                           // _buildDoctorPage(),
//                           // _buildGuardianPage(),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }