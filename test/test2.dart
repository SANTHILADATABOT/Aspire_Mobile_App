// import 'package:app_tracking_transparency/app_tracking_transparency.dart';
// import 'dart:async';
// import 'package:animated_notch_bottom_bar/animated_notch_bottom_bar/animated_notch_bottom_bar.dart';
// import 'package:azpire_new/Cling%20Connections/health_connect_service.dart';
// import 'package:azpire_new/Cling%20Connections/sync_data.dart';
// import 'package:azpire_new/Controller/AdminController.dart';
// import 'package:azpire_new/Controller/ToggleController.dart';
// import 'package:azpire_new/Controller/notifications_controller.dart';
// import 'package:azpire_new/Model/Today_medicine_model.dart';
// import 'package:azpire_new/View/AdminScreen.dart';
// import 'package:azpire_new/Cling%20Connections/clingchannelHandler.dart';
// import 'package:azpire_new/Cling%20Connections/minute_data.dart';
// import 'package:azpire_new/Cling%20Connections/sync_data.dart';
// import 'package:azpire_new/Controller/dashboard_controller.dart';
// import 'package:azpire_new/View/Dialy_steps.dart';
// import 'package:azpire_new/View/Heart_rate.dart';
// import 'package:azpire_new/View/Sleep_chart.dart';
// import 'package:azpire_new/View/blood_oxygenpressure.dart';
// import 'package:azpire_new/View/blood_pressure.dart';
// import 'package:azpire_new/View/profile.dart';
// import 'package:azpire_new/View/weight.dart';
// import 'package:azpire_new/cling_ble_service.dart';
// import 'package:azpire_new/healthkit/HealthKit.dart';
// import 'package:azpire_new/menu/NavMneu.dart';
// import 'package:azpire_new/utils/app_color.dart';
// import 'package:azpire_new/utils/appimages.dart';
// import 'package:azpire_new/utils/apptext.dart';
// import 'package:azpire_new/utils/apptextstyle.dart';
// import 'package:azpire_new/widgets/CustomBottomNavBar.dart';
// import 'package:azpire_new/widgets/charts/dashboard_blood_pressure.dart';
// import 'package:azpire_new/widgets/charts/dashboard_daily_steps.dart';
// import 'package:azpire_new/widgets/charts/dashboard_heart_rate.dart';
// import 'package:azpire_new/widgets/charts/dashboard_sleep.dart';
// import 'package:azpire_new/widgets/charts/dashboard_bloodoxygen.dart';
// import 'package:azpire_new/widgets/charts/dashboard_weight_chart.dart';
// import 'package:azpire_new/widgets/custom_card.dart';
// import 'package:azpire_new/widgets/disclaimers.dart';
// import 'package:azpire_new/widgets/shimmer_effects.dart';
// import 'package:azpire_new/widgets/text_widget.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// import 'package:lottie/lottie.dart';
// import 'package:provider/provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:shimmer/shimmer.dart'; // Import shimmer
// import 'package:flutter/foundation.dart' show kIsWeb;
// import 'dart:io' show Platform;
//
//
// class DashboardScreen extends StatefulWidget {
//   const DashboardScreen({super.key, required String deviceID});
//
//   @override
//   State<DashboardScreen> createState() => _DashboardScreenState();
// }
//
// class _DashboardScreenState extends State<DashboardScreen> {
//   //final HealthDataController _healthDatacontroller = HealthDataController();
//   List<Map<String, dynamic>> minuteDataList = [];
//   //late MinuteDataController _minuteDatacontroller;
//   final _advancedDrawerController = AdvancedDrawerController();
//   final NotificationsController _notifycontroller = NotificationsController();
//   final DashboardController _dashboardcontroller = DashboardController();
//   final AdminController _toggleController = AdminController();
//   String t1 = "";
//   String t2 = "";
//   String datetime = "";
//   String heartRate = "";
//   String spo2 = "";
//   String steps = "";
//   int weight = 0;
//   String sleep = "";
//   String bps = "";
//   var profilephoto ;
//   String bpd = "";
//   String sys = "";
//   String Dia = "";
//   String weekdate = "";
//   bool isLoggedIn = false;
//   var user_id;
//   var name;
//   var mobile_no;
//   var email;
//   var pofileimage;
//   var noti_count;
//   String? deepPercentage;
//   String? lightPercentage;
//   String? middlePercentage;
//   String oxygen = "";
//   String formattedDateTime = " ";
//   bool isLoading = true;
//   List title = ["Blood Pressure", "Heart Rate", "Avg Daily Steps", "Sleep", "Weight"];
//   static const platform = MethodChannel('cling_sdk');
//   String notificationMessage = "Waiting for data...";
//   Map<String, dynamic>? dailyData;
//   Timer? _syncTimer;
//   /// Controller to handle bottom nav bar and also handles initial page
//   final NotchBottomBarController _controller = NotchBottomBarController(index: 0);
//   late SyncService _syncService;
//   Map<String, dynamic>? _dailyData;
//   bool _hasNavigated = false;
//   bool _hasLoadedOnce = false;
//   Timer? _toggleRefreshTimer;
//   bool _loading = true;
//   bool _isNudgeCalled = false;
//   int _connectionState = 0; // 0=Disconnected, 1=Connecting, 3=Connected
//   String currentDeviceId = "";
//   Timer? _connectionTimer;
//   bool _isSyncing = false;
//   bool _isInitialSyncing = false;
//   //int _chartRefreshKey = 0;
//   String lastSyncedTime = "Never";
//   bool _hasSyncedOnce = false;
//   bool _syncProgressCompleted = false;
//   bool _isPopupVisible = false;
//   Timer? _popupTimer;
//
//   final GlobalKey<BloodPressureChartState> _bpChartKey = GlobalKey();
//   final GlobalKey<HeartRateChartPageState> _hrChartKey = GlobalKey();
//   final GlobalKey<StepsChartState> _stepsChartKey = GlobalKey();
//   final GlobalKey<SleepChartState> _sleepChartKey = GlobalKey();
//   final GlobalKey<BloodOxygenChartPageState> _spo2ChartKey = GlobalKey();
//   final GlobalKey<WeightChartPageState> _weightChartKey = GlobalKey();
//   List<TodayMedicine> todayMedicines = [];
//   Future<void> _loadLastSyncedTime() async {
//     final prefs = await SharedPreferences.getInstance();
//     if (mounted) {
//       setState(() {
//         lastSyncedTime = prefs.getString('lastSyncedTime') ?? "Never";
//       });
//     }
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     _loadLastSyncedTime();
//     final clingHandler = ClingChannelHandler();
//     clingHandler.initialize();
//     clingHandler.onConnectionStateChanged = (state) {
//       if (mounted) {
//         setState(() {
//           _connectionState = state;
//           if (state == 3 && !_hasSyncedOnce) {
//             _isSyncing = true;
//             _isInitialSyncing = true;
//             _syncProgressCompleted = false;
//           }
//         });
//         if (state == 3 && !_hasSyncedOnce) {
//           _hasSyncedOnce = true;
//           _syncService.startSync();
//         }
//       }
//     };
//     clingHandler.onSyncProgress = (progress) {
//       print("🔔 Dashboard received onSyncProgress: $progress");
//       int total = int.tryParse(progress['total']?.toString() ?? '0') ?? 0;
//       int current = int.tryParse(progress['current']?.toString() ?? '0') ?? 0;
//       if (mounted) {
//         if (total > 0 && current < total) {
//           setState(() {
//             _isSyncing = true;
//             _syncProgressCompleted = false;
//           });
//         } else if (total > 0 && current >= total) {
//           print("✅ Sync progress is complete! Updating lastSyncedTime...");
//           String newTime = DateFormat('MMM dd, yyyy HH:mm').format(DateTime.now());
//           SharedPreferences.getInstance().then((prefs) {
//             prefs.setString('lastSyncedTime', newTime);
//           });
//           setState(() {
//             lastSyncedTime = newTime;
//             _isSyncing = false;
//             _isInitialSyncing = false;
//             _syncProgressCompleted = true;
//           });
//         }
//       }
//     };
//     _syncService = SyncService(
//       updateMessage: (msg) {
//         print("📝 Message: $msg");
//         // ✅ Guard: only call setState if widget is still in the tree
//         if (!mounted) return;
//         setState(() => notificationMessage = msg);
//       },
//       onDailyDataReceived: (data) {
//         // ✅ Guard: only call setState if widget is still in the tree
//         if (!mounted) return;
//         setState(() => _dailyData = data);
//       },
//       onDashboardRefresh: () {
//         print("🔄 Refreshing dashboard after sync");
//         // ✅ Guard: only refresh if widget is still alive
//         if (!mounted) return;
//         loadDashboardData();
//       },
//       onSyncComplete: () {
//         print("✅ Sync complete from API");
//         if (mounted) {
//           String newTime = DateFormat('MMM dd, yyyy HH:mm').format(DateTime.now());
//           SharedPreferences.getInstance().then((prefs) {
//             prefs.setString('lastSyncedTime', newTime);
//           });
//           setState(() {
//             lastSyncedTime = newTime;
//             _isSyncing = false;
//             _isInitialSyncing = false;
//             _syncProgressCompleted = true;
//           });
//         }
//       },
//       shouldSync: true,
//       onSyncStateChanged: (isSyncing) {
//         if (mounted) {
//           setState(() {
//             _isSyncing = isSyncing;
//           });
//         }
//       },
//     );
//     // Initial sync is now triggered by the connection state becoming 3.
//     _initializeAllData();
//     _startToggleAutoRefresh();
//     // _initHealthKit();
//     _showMedicalDisclaimer();
//
//     _connectionTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
//       int state = await ClingBleService.getConnectionState();
//
//       final prefs = await SharedPreferences.getInstance();
//       String deviceId = prefs.getString('DeviceId') ?? "";
//
//       if (mounted && (_connectionState != state || currentDeviceId != deviceId)) {
//         bool reconnected = (_connectionState == 0 || _connectionState == 1) && state == 3;
//         setState(() {
//           _connectionState = state;
//           currentDeviceId = deviceId;
//         });
//
//         // if (state == 3 && !_hasSyncedOnce) {
//         //   setState(() { _isSyncing = true; });
//         //   _hasSyncedOnce = true;
//         //   _syncService.startSync();
//         // }
//         if (state == 3 && !_hasSyncedOnce) {
//           setState(() {
//             _isSyncing = true;
//             _isInitialSyncing = true;
//             _syncProgressCompleted = false;
//           });
//
//           _hasSyncedOnce = true;
//           _syncService.startSync();
//         }
//         else if (reconnected) {
//           print("🔄 Device reconnected, fetching latest data...");
//           loadDashboardData();
//         }
//       }
//     });
//
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       if (!kIsWeb && Theme.of(context).platform == TargetPlatform.iOS) {
//         final status = await AppTrackingTransparency.trackingAuthorizationStatus;
//         if (status == TrackingStatus.notDetermined) {
//           await AppTrackingTransparency.requestTrackingAuthorization();
//         }
//         await HealthConnectService().requestFirstTimeAuthorizationIfNeeded();
//       }
//     });
//     print("Hello1");
//     // WidgetsBinding.instance.addPostFrameCallback((_) async {
//     //   print("Hello2");
//     //   if (!mounted) return;
//     //   print("Hello3");
//     //   // Wait until the page is visible
//     //   await Future.delayed(const Duration(seconds: 2));
//     //   print("Hello4");
//     //   if (!mounted) return;
//     //   print("Hello5");
//     //   await _initHealthKit();
//     // });
//   }
//
//   Future<void> _showMedicalDisclaimer() async {
//     final SharedPreferences prefs = await SharedPreferences.getInstance();
//     bool hasSeenDisclaimer = prefs.getBool('hasSeenMedicalDisclaimer') ?? false;
//
//     if (!hasSeenDisclaimer && mounted) {
//       await Future.delayed(Duration(seconds: 1)); // Wait for build
//       showDialog(
//         context: context,
//         barrierDismissible: false,
//         builder: (context) => MedicalDisclaimerDialog(),
//       );
//       await prefs.setBool('hasSeenMedicalDisclaimer', true);
//     }
//   }
//   // Future<void> _initHealthKit() async {
//   //   print("Hello6");
//   //   if (!mounted) return;
//   //   print("Hello7");
//   //   try {
//   //     print("Hello8");
//   //     // Wait until the screen is completely rendered
//   //     await Future.delayed(const Duration(seconds: 1));
//   //     print("Hello9");
//   //     if (!mounted) return;
//   //     print("Hello10");
//   //     final hk = HealthKitService();
//   //     print("Hello11");
//   //     debugPrint("Requesting HealthKit Permission...");
//   //     print("Hello12");
//   //     await hk.requestAuthorization();
//   //     print("Hello13");
//   //     if (!mounted) return;
//   //     print("Hello14");
//   //     debugPrint("HealthKit Permission Granted");
//   //     print("Hello15");
//   //     final List<Map<String, dynamic>> hr =
//   //     await hk.fetchHeartRate();
//   //     print("Hello16");
//   //     if (!mounted) return;
//   //     print("Hello1");
//   //     debugPrint("Heart Rate: $hr");
//   //     print("Hello17");
//   //     if (hr.isNotEmpty) {
//   //       print("Hello18");
//   //       setState(() {
//   //         heartRate = hr.toString();
//   //       });
//   //     }
//   //   } catch (e, stackTrace) {
//   //     print("Hello19");
//   //     debugPrint("HealthKit Error: $e");
//   //     debugPrint(stackTrace.toString());
//   //   }
//   // }
//
//   // Future<void> _initHealthKit() async {
//   //   try {
//   //     final hk = HealthKitService();
//   //     print("Fetching Heart Rate...");
//   //     final List<Map<String, dynamic>> hr = await hk.fetchHeartRate();
//   //     print("Heart Rate from HealthKit: $hr");
//   //     if (mounted) {
//   //       setState(() {
//   //         heartRate = hr.toString();
//   //       });
//   //     }
//   //   } catch (e) {
//   //     print("HealthKit error: $e");
//   //   }
//   // }
//
//   // void _handleDailyDataReceived(Map<String, dynamic> dailyData) {
//   //   setState(() {
//   //     notificationMessage = "Received daily data";
//   //     this.dailyData = dailyData;
//   //   });
//   //
//   //   if (dailyData.containsKey('heartRate')) {
//   //     int heartRate = dailyData['heartRate'];
//   //     int totalSteps = dailyData['totalSteps'];
//   //     int systolicBP = dailyData['systolicBP'];
//   //     int diastolicBP = dailyData['diastolicBP'];
//   //     int totalSleep = dailyData['totalSleep'];
//   //     _healthDatacontroller.sendHeartRateToAPI(heartRate, totalSteps, systolicBP, diastolicBP, totalSleep);
//   //   } else {
//   //     print("Heart rate key not found in dailyData!");
//   //   }
//   // }
//
//   String? _formatPercentage(dynamic value) {
//     if (value is String) {
//       final stripped = value.replaceAll('%', '');
//       final parsed = double.tryParse(stripped);
//       return parsed != null ? '${parsed.toStringAsFixed(1)}%' : null;
//     } else if (value is num) {
//       return '${value.toDouble().toStringAsFixed(1)}%';
//     }
//     return null;
//   }
//
//   @override
//   void dispose() {
//     // Cancel timers FIRST so they cannot fire any callback during or after disposal
//     _toggleRefreshTimer?.cancel();
//     _toggleRefreshTimer = null;
//     _connectionTimer?.cancel();
//     _connectionTimer = null;
//     _syncTimer?.cancel();
//     _syncTimer = null;
//     // Dispose SyncService so its internal periodic timers also stop
//     _syncService.dispose();
//     super.dispose();
//   }
//
//   Future<void> loadDashboardData() async {
//     // ✅ Guard before async work begins
//     if (!mounted) return;
//     final SharedPreferences prefs = await SharedPreferences.getInstance();
//     var user_id = prefs.getString('user_id') ?? "";
//     print("user_id:$user_id");
//     // String deviceId = prefs.getString('DeviceId') ?? "";
//     // print("Stored DeviceId: $deviceId");
//
//     final data = await _dashboardcontroller.fetchDashboardload(user_id);
//     // ✅ Guard after await — widget may have been disposed while waiting
//     if (!mounted) return;
//     if (data != null) {
//
//       DateTime originalDateTime = DateFormat('yyyy-MM-dd hh:mm:ss a').parse(data['collection_date']);
//       String formattedDateTime = DateFormat('MMMM d, yyyy, HH:mm').format(originalDateTime);
//
//       // Initialize defaults
//       String deep = '';
//       String middle = '';
//       String light = '';
//
//       // Extract sleep_list
//       List<dynamic> rawSleepList = data['sleep_list'] ?? [];
//
//       for (var item in rawSleepList) {
//         switch (item['sleep_value']) {
//         // case 4:
//         //   deep = item['percentage'];
//         //   break;
//         // case 3:
//         //   middle = item['percentage'];
//         //   break;
//         // case 2:
//         //   light = item['percentage'];
//         //   break;
//
//           case 3:
//             deep = item['percentage'];
//             break;
//           case 4:
//             middle = item['percentage'];
//             break;
//           case 2:
//             light = item['percentage'];
//             break;
//         }
//       }
//       // -----------------------------
//       // TODAY MEDICINES
//       // -----------------------------
//
//       List<dynamic> rawTodayMedicines =
//           data['today_medicines'] ?? [];
//
//       List<TodayMedicine> medicines =
//       rawTodayMedicines
//           .map(
//             (item) => TodayMedicine.fromJson(
//           Map<String, dynamic>.from(item),
//         ),
//       )
//           .toList();
//
//       print("Today medicines: ${medicines.length}");
//
//       for (var medicine in medicines) {
//         print(
//           "Medicine: ${medicine.medicineName}, "
//               "Times: ${medicine.times}",
//         );
//       }
//       if (mounted) {
//         setState(() {
//           profilephoto = data['profile_image'].toString();
//           bps = data['blood_pressure_systolic'].toString();
//           bpd = data['blood_pressure_diastolic'].toString();
//           heartRate = data['heart_rate'].toString();
//           steps = data['daily_steps'].toString();
//           weight = data['weight'] ?? 0; // weight as int
//           sleep = data['sleep'].toString();
//           oxygen = "${data['oxygen'] ?? 0}%";
//           datetime = formattedDateTime;
//           weekdate = data['week_range'].toString();
//           deepPercentage = deep;
//           middlePercentage = middle;
//           lightPercentage = light;
//           // ⭐ STORE TODAY MEDICINES
//           todayMedicines =
//               medicines;
//         });
//
//         // 🔄 Silently refresh chart graphs without showing shimmer
//         _bpChartKey.currentState?.Day_Chart(isSilent: true);
//         _hrChartKey.currentState?.Day_Chart(isSilent: true);
//         _stepsChartKey.currentState?.Day_Chart(isSilent: true);
//         _sleepChartKey.currentState?.Day_Chart(isSilent: true);
//         _spo2ChartKey.currentState?.Day_Chart(isSilent: true);
//         //_weightChartKey.currentState?.Day_chart(isSilent: true);
//       }
//
//       // // Call only once after first successful dashboard load
//       // if (!_isNudgeCalled) {
//       //   _isNudgeCalled = true;
//       //
//       //   final nudgeResponse = await _dashboardcontroller.submitNudge();
//       //
//       //   if (nudgeResponse != null) {
//       //     print("Nudge: ${nudgeResponse['nudge_text']}");
//       //
//       //     // Optional: save it in a variable if you want to display it
//       //     // setState(() {
//       //     //   nudgeText = nudgeResponse['nudge_text'];
//       //     // });
//       //   }
//       // }
//
//     }
//   }
//
//   Future<void> loadNudges() async {
//     if (_isNudgeCalled) return;
//
//     _isNudgeCalled = true;
//
//     final response = await _dashboardcontroller.submitNudge();
//
//     if (!mounted) return;
//
//     if (response != null) {
//       print("Nudge: ${response['nudge_text']}");
//     }
//   }
//
//
//   Future<void> _loadNotificationCount() async {
//     final SharedPreferences prefs = await SharedPreferences.getInstance();
//     var user_id = prefs.getString('user_id') ?? "";
//     final count = await _notifycontroller.getNotificationCount(user_id);
//     if (mounted) {
//       setState(() {
//         noti_count = count;
//       });
//     }
//   }
//
//   Future<void> checkSession() async {
//     final SharedPreferences prefs = await SharedPreferences.getInstance();
//     if (mounted) {
//       setState(() {
//         isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
//       });
//     }
//     print("isLoggedIn$isLoggedIn");
//   }
//
//   // Future<void> _initializeAllData() async {
//   //   setState(() { isLoading = true; });
//   //   await Future.wait([
//   //     loaddata(),
//   //     loadDashboardData(),
//   //     _loadFromAPI(),
//   //     _loadNotificationCount(),
//   //     checkSession(),
//   //   ]);
//   //   if (mounted) {
//   //     setState(() { isLoading = false; });
//   //   }
//   //   loadNudges(); // fire and forget
//   // }
//
//   Future<void> _initializeAllData() async {
//     if (!mounted) return;
//
//     setState(() {
//       isLoading = true;
//     });
//
//     await Future.wait([
//       loaddata(),
//       loadDashboardData(),
//       _loadFromAPI(),
//       _loadNotificationCount(),
//       checkSession(),
//     ]);
//
//     if (mounted) {
//       setState(() {
//         isLoading = false;
//       });
//     }
//
//     loadNudges();
//   }
//
//   Future<void> loaddata() async {
//     final SharedPreferences prefs = await SharedPreferences.getInstance();
//     if (mounted) {
//       setState(() {
//         user_id = prefs.getString('user_id');
//         name = prefs.getString('name');
//         mobile_no = prefs.getString('mobile_no');
//         email = prefs.getString('email');
//         pofileimage = prefs.getString('pofile');
//       });
//     }
//
//     if (prefs.getString("name") != null) {
//       await prefs.setString("username", prefs.getString("name")!);
//     }
//
//   }
//
//   void _startToggleAutoRefresh() {
//     _toggleRefreshTimer = Timer.periodic(const Duration(seconds: 10), (Timer timer) {
//       // ✅ Self-cancel if the widget was disposed between ticks
//       if (!mounted) {
//         timer.cancel();
//         return;
//       }
//       _loadFromAPI();
//     });
//   }
//
//   Future<void> _loadFromAPI() async {
//     // ✅ Guard: widget may have been disposed before the async result returns
//     if (!mounted) return;
//     setState(() => _loading = true);
//
//     final result = await _toggleController.fetchAllToggles();
//
//     // ✅ Guard again after await — widget could have been disposed while waiting
//     if (!mounted) return;
//
//     if (result != null && result.data.isNotEmpty) {
//       // Get ToggleService and update it — safe because mounted is true
//       final toggleService = Provider.of<ToggleService>(context, listen: false);
//
//       // Create a map to store new values
//       Map<String, bool> newValues = {
//         'BloodPressure': false,
//         'HeartRate': false,
//         'Steps': false,
//         'Sleep': false,
//         'Spo2': false,
//         'Weight': false,
//       };
//
//       // Update based on API response
//       for (final toggle in result.data) {
//         final isOn = toggle.toggleStatus.toUpperCase() == "ON";
//         switch (toggle.tableType) {
//           case "BloodPressure":
//             newValues['BloodPressure'] = isOn;
//             break;
//           case "HeartRate":
//             newValues['HeartRate'] = isOn;
//             break;
//           case "Steps":
//             newValues['Steps'] = isOn;
//             break;
//           case "Sleep":
//             newValues['Sleep'] = isOn;
//             break;
//           case "Spo2":
//             newValues['Spo2'] = isOn;
//             break;
//           case "Weight":
//             newValues['Weight'] = isOn;
//             break;
//         }
//       }
//
//       // Update the ToggleService with all values
//       toggleService.updateToggleStates(
//         bloodPressure: newValues['BloodPressure'],
//         heartRate: newValues['HeartRate'],
//         steps: newValues['Steps'],
//         sleep: newValues['Sleep'],
//         spo2: newValues['Spo2'],
//         weight: newValues['Weight'],
//       );
//     }
//
//     if (mounted) setState(() => _loading = false);
//   }
//
//
//
//
//   ExitAppDialog(){}
//
//   void _showConnectionPopup(BuildContext context) {
//     setState(() {
//       _isPopupVisible = !_isPopupVisible;
//     });
//
//     _popupTimer?.cancel();
//     if (_isPopupVisible) {
//       _popupTimer = Timer(const Duration(seconds: 5), () {
//         if (mounted && _isPopupVisible) {
//           setState(() {
//             _isPopupVisible = false;
//           });
//         }
//       });
//     }
//   }
//
//   Widget _buildHeaderRow() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.deepPurple.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Icon(Icons.calendar_month, color: Colors.deepPurple, size: 28),
//               ),
//               const SizedBox(width: 10),
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     "Daily Dashboard:",
//                     style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
//                   ),
//                   Text(
//                     weekdate,
//                     style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.green),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           GestureDetector(
//             onTap: () => _showConnectionPopup(context),
//             child: Container(
//               padding: const EdgeInsets.all(10),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 // color: _connectionState == 3
//                 //     ? Colors.green.shade50
//                 //     : Colors.orange.shade50,
//                 shape: BoxShape.circle,
//                 border: Border.all(
//                   color: _connectionState == 3
//                       ? Colors.green.shade100
//                       : Colors.orange.shade100,
//                   width: 2,
//                 ),
//                 // boxShadow: [
//                 //   BoxShadow(
//                 //     //color: (_connectionState == 3 ? Colors.green : Colors.orange).withOpacity(0.5),
//                 //     //   color: _connectionState == 3
//                 //     //       ? Colors.green.shade200
//                 //     //       : Colors.orange.shade200,
//                 //       color: _connectionState == 3 ? Colors.green : Colors.orange,
//                 //     blurRadius: 6,
//                 //     offset: const Offset(0, 3)
//                 //   ),
//                 // ],
//               ),
//               child: Image.asset(
//                 _isSyncing ? Appimages.sync : (_connectionState == 3 ? Appimages.watch_coonect : Appimages.watch_connecting),
//                 width: 48,
//                 height: 48,
//                 fit: BoxFit.contain,
//                 color: _isSyncing ? AppColors.others : (_connectionState == 3 ? Colors.green : Colors.orange),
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
//     double screenWidth = MediaQuery.of(context).size.width;
//     return WillPopScope(
//       // onWillPop: () async {
//       //   ExitAppDialog();
//       //   return true;
//       // },
//         onWillPop: () async {
//           bool shouldExit = await showExitConfirmationDialog(context);
//           return shouldExit;
//         },
//         child: Container(
//             width: kIsWeb ? 250 : MediaQuery.of(context).size.width * 0.7,
//             child: AdvancedDrawer(
//                 controller: _advancedDrawerController,
//                 backdropColor: Colors.grey.shade100,
//                 drawer: NavMenu(name: name, email: email, profile: profilephoto, noti_count: noti_count),
//                 child: Scaffold(
//                   backgroundColor: AppColors.White,
//                   appBar: AppBar(
//                     automaticallyImplyLeading: false,
//                     backgroundColor: AppColors.White,
//                     title: isLoading
//                         ? ShimmerLoadingItem()
//                         : Row(
//                       mainAxisAlignment: MainAxisAlignment.start,
//                       children: [
//                         GestureDetector(
//                           onTap: (){
//                             Get.to(()=>Profile());
//                           },
//                           child: profilephoto != null ? CircleAvatar(
//                             backgroundImage: NetworkImage(profilephoto),
//                             radius: 20,
//                           ) : CircleAvatar(
//                             backgroundImage: AssetImage(Appimages.profilelogo),
//                             radius: 20,
//                           ),
//                         ),
//                         SizedBox(width: 20),
//                         TextTitle1(
//                           title: "Hi, ${name.toString().capitalizeFirst}",
//                           color: Colors.black,
//                         ),
//                         Spacer(),
//                         IconButton(
//                           onPressed: () {
//                             _advancedDrawerController.showDrawer();
//                           },
//                           icon: Icon(
//                             Icons.menu,
//                             color: Colors.black,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   body: Stack(
//                     children: [
//                       Column(
//                         children: [
//                           _buildHeaderRow(),
//                           Expanded(
//                             child: Consumer<ToggleService>(
//                               builder: (context, toggleService, child) {
//                                 return Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Expanded(
//                                       child: ListView(
//                                         physics: BouncingScrollPhysics(),
//                                         padding: EdgeInsets.symmetric(horizontal: 15),
//                                         children: [
//                                           Column(
//                                             crossAxisAlignment: CrossAxisAlignment.start,
//                                             children: [
//                                               SizedBox(height: 10),
//                                               if (toggleService.showBloodPressure)
//                                                 CustomCard1(
//                                                   title: AppText.bp,
//                                                   t1: bps,
//                                                   t2: '$bpd',
//                                                   Bps: AppText.SYS,
//                                                   Bpd: AppText.DIA,
//                                                   bpunit: AppText.bp_unit,
//                                                   t2fontsize: 24,
//                                                   datetime: AppText.avg_bp,
//                                                   chart: BloodPressureChart(key: _bpChartKey),
//                                                   press: () async {
//                                                     await Get.to(() => BloodPressureChartPage(name: name, email: email, profile: profilephoto, noti_count: noti_count));
//                                                     if (mounted) {
//                                                       loadDashboardData();
//                                                       _loadNotificationCount();
//                                                     }
//                                                   },
//                                                   color1: AppColors.color1,
//                                                   color2: AppColors.color2,
//                                                 ),
//                                               if (toggleService.showHeartRate)
//                                                 CustomCard(
//                                                   title: AppText.HR,
//                                                   t1: heartRate,
//                                                   t2: AppText.HR_unit,
//                                                   t2fontsize: 15,
//                                                   datetime: AppText.avg_hr,
//                                                   chart: HeartRateChartPage(key: _hrChartKey),
//                                                   press: () async {
//                                                     await Get.to(() => HeartRateChart(name: name, email: email, profile: profilephoto, noti_count: noti_count));
//                                                     if (mounted) {
//                                                       loadDashboardData();
//                                                       _loadNotificationCount();
//                                                     }
//                                                   },
//                                                   color: Color(0xFFe13b4a),
//                                                   heading: 'heart',
//                                                 ),
//                                               if (toggleService.showSteps)
//                                                 CustomCard(
//                                                   title: AppText.dailysteps,
//                                                   t1: NumberFormat.decimalPattern('en_US').format(int.tryParse(steps) ?? 0),
//                                                   t2: AppText.D_Steps,
//                                                   t2fontsize: 15,
//                                                   datetime: AppText.avg_steps,
//                                                   chart: StepsChart(key: _stepsChartKey),
//                                                   press: () async {
//                                                     await Get.to(() => StepsChartPage(name: name, email: email, profile: profilephoto, noti_count: noti_count));
//                                                     if (mounted) {
//                                                       loadDashboardData();
//                                                       _loadNotificationCount();
//                                                     }
//                                                   },
//                                                   color: Color(0xFF9C53C7),
//                                                   heading: 'steps',
//                                                 ),
//                                               if (toggleService.showSleep)
//                                                 CustomCardsleep(
//                                                   title: AppText.dailysleep,
//                                                   t1: sleep,
//                                                   t2: "",
//                                                   t2fontsize: 15,
//                                                   datetime: AppText.avg_sleep,
//                                                   chart: SleepChart(key: _sleepChartKey),
//                                                   press: () async {
//                                                     await Get.to(() => SleepChartPage(name: name, email: email, profile: profilephoto, noti_count: noti_count));
//                                                     if (mounted) {
//                                                       loadDashboardData();
//                                                       _loadNotificationCount();
//                                                     }
//                                                   },
//                                                   color: AppColors.color3,
//                                                   deepPercentage: _formatPercentage(deepPercentage),
//                                                   middlePercentage: _formatPercentage(middlePercentage),
//                                                   lightPercentage: _formatPercentage(lightPercentage),
//                                                 ),
//                                               if (toggleService.showSpo2)
//                                                 CustomCardspo2(
//                                                   title: AppText.blood_oxygen,
//                                                   t1: oxygen,
//                                                   t2: "",
//                                                   t2fontsize: 15,
//                                                   datetime: AppText.avg,
//                                                   chart: BloodOxygenChartPage(key: _spo2ChartKey),
//                                                   press: () async {
//                                                     await Get.to(() => BloodoxygenPressureChartPage(name: name, email: email, profile: profilephoto, noti_count: noti_count));
//                                                     if (mounted) {
//                                                       loadDashboardData();
//                                                       _loadNotificationCount();
//                                                     }
//                                                   },
//                                                   color: AppColors.color4,
//                                                 ),
//                                               if (toggleService.showWeight)
//                                                 CustomCard(
//                                                   title: AppText.weight,
//                                                   t1: weight.toString(),
//                                                   t2: AppText.pounds,
//                                                   t2fontsize: 15,
//                                                   datetime: AppText.avg,
//                                                   chart: WeightChartPage(key: _weightChartKey),
//                                                   press: () async {
//                                                     await Get.to(() => WeightChart(name: name, email: email, profile: profilephoto, noti_count: noti_count));
//                                                     if (mounted) {
//                                                       loadDashboardData();
//                                                       _loadNotificationCount();
//                                                     }
//                                                   },
//                                                   color: Color(0xffF5B849),
//                                                   heading: 'weight',
//                                                 ),
//
//                                               CustommedicineCard(
//                                                 title: "Today's Medicine",
//                                                 heading: "medicine",
//
//                                                 t2fontsize: 12,
//                                                 color: Colors.blue,
//
//
//                                                 todayMedicines: todayMedicines,
//                                               ),
//                                               DisclaimerFooter(),
//                                             ],
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 );
//                               },
//                             ),
//
//                           ),
//                         ],
//                       ),
//                       // if (_isSyncing)
//                       //   Positioned(
//                       //     bottom: 16,
//                       //     left: 24,
//                       //     right: 24,
//                       //     child: Container(
//                       //       height: 12,
//                       //       decoration: BoxDecoration(
//                       //         borderRadius: BorderRadius.circular(10),
//                       //         boxShadow: [
//                       //           BoxShadow(
//                       //             color: Colors.black.withOpacity(0.1),
//                       //             blurRadius: 2,
//                       //             offset:  Offset(0, 2),
//                       //           ),
//                       //         ],
//                       //       ),
//                       //       child: ClipRRect(
//                       //         borderRadius: BorderRadius.circular(10),
//                       //         child: LinearProgressIndicator(
//                       //           backgroundColor: Colors.grey.shade300,
//                       //           valueColor: AlwaysStoppedAnimation<Color>(AppColors.others),
//                       //         ),
//                       //       ),
//                       //     ),
//                       //   ),
//                       if (_isPopupVisible)
//                         GestureDetector(
//                           onTap: () => setState(() => _isPopupVisible = false),
//                           child: Container(
//                             color: Colors.transparent, // transparent barrier to close popup on tap outside
//                             width: double.infinity,
//                             height: double.infinity,
//                           ),
//                         ),
//                       if (_isPopupVisible)
//                         Positioned(
//                           top: 65,
//                           right: 16,
//                           child: Material(
//                             color: Colors.transparent,
//                             child: Container(
//                               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(30),
//                                 border: Border.all(
//                                   color: _connectionState == 3 ? Colors.green : Colors.orange,
//                                   width: 1.5,
//                                 ),
//                                 boxShadow: const [
//                                   BoxShadow(
//                                     color: Colors.black12,
//                                     blurRadius: 4,
//                                     offset: Offset(0, 2),
//                                   ),
//                                 ],
//                               ),
//                               child: Row(
//                                 mainAxisSize: MainAxisSize.min,
//                                 crossAxisAlignment: CrossAxisAlignment.center,
//                                 children: [
//                                   Column(
//                                     mainAxisSize: MainAxisSize.min,
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Row(
//                                         crossAxisAlignment: CrossAxisAlignment.center,
//                                         children: [
//                                           Text(
//                                             _connectionState == 3
//                                                 ? "Connected to $currentDeviceId"
//                                                 : "Connecting",
//                                             style: TextStyle(
//                                               fontSize: 12,
//                                               color: _connectionState == 3
//                                                   ? Colors.green
//                                                   : Colors.orange,
//                                               fontWeight: FontWeight.bold,
//                                               height: 1.2,
//                                             ),
//                                           ),
//
//                                           if (_connectionState != 3) ...[
//                                             const SizedBox(width: 2),
//                                             // Lottie loading animation
//                                             Lottie.asset(
//                                               'assets/animations/loading.json',
//                                               width: 20,
//                                               height: 20,
//                                             ),
//                                           ],
//
//                                           // Show thumbs-up only when connected
//                                           if (_connectionState == 3) ...[
//                                             const SizedBox(width: 4),
//                                             const Icon(
//                                               Icons.thumb_up_alt,
//                                               size: 14,
//                                               color: Colors.green,
//                                             ),
//                                           ],
//
//                                         ],
//
//                                       ),
//
//                                       if (_connectionState == 3)
//                                         Padding(
//                                           padding: const EdgeInsets.only(top: 4),
//                                           child: Row(
//                                             mainAxisSize: MainAxisSize.min,
//                                             crossAxisAlignment: CrossAxisAlignment.start,
//                                             children: [
//                                               if (_isSyncing) ...[
//                                                 SizedBox(
//                                                   width: 14,
//                                                   height: 14,
//                                                   child: Image.asset(
//                                                     Appimages.sync,
//                                                     color: AppColors.others,
//                                                   ),
//                                                 ),
//                                                 const SizedBox(width: 4),
//                                                 const Text(
//                                                   "Syncing...",
//                                                   style: TextStyle(fontSize: 10, color: Colors.black, fontWeight: FontWeight.w500),
//                                                 ),
//                                               ] else if (lastSyncedTime.isNotEmpty && lastSyncedTime != "Never") ...[
//                                                 const Icon(Icons.refresh, size: 14, color: Colors.grey),
//                                                 const SizedBox(width: 4),
//                                                 Text(
//                                                   "Last Synced: $lastSyncedTime",
//                                                   style: const TextStyle(fontSize: 10, color: Colors.black, fontWeight: FontWeight.w500),
//                                                 ),
//                                               ],
//                                             ],
//                                           ),
//                                         ),
//                                     ],
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ),
//
//                     ],
//                   ),
//                   bottomNavigationBar: (!kIsWeb && (Platform.isAndroid || Platform.isIOS))
//                       ? CustomBottomNavBar(controller: _controller)
//                       : null,
//                 )
//             )
//         )
//     );
//   }
// }
//
// /// Shows a confirmation dialog when the user presses the back button.
// Future<bool> showExitConfirmationDialog(BuildContext context) async {
//   bool exit = false;
//   await showDialog(
//     context: context,
//     builder: (BuildContext context) {
//       return AlertDialog(
//         backgroundColor: Colors.white,
//         title: Text(AppText.exitapp, style: Apptextstyle.s15wbcothers,),
//         content: Text(AppText.sure_exit, style: Apptextstyle.s13wbcgrey,),
//         actions: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               InkWell(
//                 onTap: () {
//                   Navigator.of(context).pop(); // Dismiss dialog
//                 },
//                 child: Container(
//                   decoration: BoxDecoration(
//                     color: Colors.red,
//                     borderRadius: BorderRadius.circular(5.0),
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
//                     child: Row(
//                       children: [
//                         Text(
//                             AppText.cancel,
//                             style: Apptextstyle.s15wbcW
//                         ),
//                         SizedBox(width: 5,),
//                         Icon(Icons.logout,color: Colors.white,)
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//               InkWell(
//                 onTap: () {
//                   exit = true;
//                   SystemNavigator.pop();
//                   //Navigator.of(context).pop(); // Dismiss dialog
//                 },
//                 child: Container(
//                   decoration: BoxDecoration(
//                     color: Colors.red,
//                     borderRadius: BorderRadius.circular(5.0),
//                   ),
//                   child: const Padding(
//                     padding: EdgeInsets.fromLTRB(25, 4, 20, 4),
//                     child: Center(
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         crossAxisAlignment: CrossAxisAlignment.center,// 👈 THIS is required
//                         mainAxisSize: MainAxisSize.max,
//                         children: [
//                           Center(
//                             child: Text(
//                               AppText.exit,
//                               style: Apptextstyle.s15wbcW,
//                             ),
//                           ),
//                           const SizedBox(width: 5),
//                           const Icon(
//                             Icons.arrow_right_alt_sharp,
//                             color: Colors.white,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           )
//         ],
//       );
//     },
//   );
//   return exit;
// }