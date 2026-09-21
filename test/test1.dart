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
//   int _chartRefreshKey = 0;
//   String lastSyncedTime = "Never";
//
//
//   @override
//   void initState() {
//     super.initState();
//     final clingHandler = ClingChannelHandler();
//     clingHandler.initialize();
//     clingHandler.onConnectionStateChanged = (state) {
//       if (mounted) {
//         setState(() {
//           _connectionState = state;
//         });
//       }
//     };
//     clingHandler.onSyncProgress = (progress) {
//       print("🔔 Dashboard received onSyncProgress: $progress");
//       int total = int.tryParse(progress['total']?.toString() ?? '0') ?? 0;
//       int current = int.tryParse(progress['current']?.toString() ?? '0') ?? 0;
//       if (mounted) {
//         if (total > 0 && current >= total) {
//           print("✅ Sync progress is complete! Updating lastSyncedTime...");
//           setState(() {
//             lastSyncedTime = DateFormat('MMM dd, yyyy HH:mm').format(DateTime.now());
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
//           setState(() {
//             lastSyncedTime = DateFormat('MMM dd, yyyy HH:mm').format(DateTime.now());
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
//     _syncService.startSync();
//     loadDashboardData();
//     loadNudges();
//     checkSession();
//     loaddata();
//     _loadNotificationCount();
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
//         if (reconnected) {
//           print("🔄 Device reconnected, fetching latest data...");
//           loadDashboardData();
//           _syncService.startSync();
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
//
//       if (mounted)
//         setState(() {
//           _chartRefreshKey++;
//           profilephoto = data['profile_image'].toString();
//           bps = data['blood_pressure_systolic'].toString();
//           bpd = data['blood_pressure_diastolic'].toString();
//           heartRate = data['heart_rate'].toString();
//           steps = data['daily_steps'].toString();
//           //weight = data['weight'].toString();
//           weight = data['weight'] ?? 0; // weight as int
//           sleep = data['sleep'].toString();
//           oxygen = "${data['oxygen'] ?? 0}%";
//           datetime = formattedDateTime;
//           weekdate = data['week_range'].toString();
//           deepPercentage = deep;
//           middlePercentage = middle;
//           lightPercentage = light;
//         });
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
//   Future<void> loaddata() async {
//     final SharedPreferences prefs = await SharedPreferences.getInstance();
//     await Future.delayed(Duration(seconds: 2));
//     if (mounted) {
//       setState(() {
//         user_id = prefs.getString('user_id');
//         name = prefs.getString('name');
//         mobile_no = prefs.getString('mobile_no');
//         email = prefs.getString('email');
//         pofileimage = prefs.getString('pofile');
//         isLoading = false;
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
//                           Container(
//                             width: double.infinity,
//                             padding: const EdgeInsets.symmetric(
//                               vertical: 8,
//                               horizontal: 16,
//                             ),
//                             color: _connectionState == 3
//                                 ? Colors.green.withOpacity(0.1)
//                                 : Colors.orange.withOpacity(0.1),
//                             child: Column(
//                               children: [
//                                 // Connected to Wearable centered + Syncing at right
//                                 Stack(
//                                   alignment: Alignment.center,
//                                   children: [
//                                     Center(
//                                       child: Row(
//                                         mainAxisSize: MainAxisSize.min,
//                                         children: [
//                                           Text(
//                                             _connectionState == 3
//                                                 ? "Connected to"
//                                                 : "Connecting...",
//                                             style: TextStyle(
//                                               fontSize: 14,
//                                               color: _connectionState == 3
//                                                   ? Colors.green
//                                                   : Colors.orange,
//                                               fontWeight: FontWeight.bold,
//                                             ),
//                                           ),
//
//                                           if (_connectionState == 3 &&
//                                               currentDeviceId.isNotEmpty) ...[
//                                             const SizedBox(width: 5),
//
//                                             Text(
//                                               "Wearable $currentDeviceId",
//                                               style: const TextStyle(
//                                                 fontSize: 13,
//                                                 color: Colors.black,
//                                                 fontWeight: FontWeight.w500,
//                                               ),
//                                             ),
//
//                                             const SizedBox(width: 5),
//
//                                             const Icon(
//                                               Icons.thumb_up_alt,
//                                               size: 18,
//                                               color: Colors.green,
//                                             ),
//                                           ],
//                                         ],
//                                       ),
//                                     ),
//
//                                     // Syncing at far right
//                                     if (_isSyncing)
//                                       Positioned(
//                                         right: 0,
//                                         child: SizedBox(
//                                           width: 32,
//                                           height: 32,
//                                           child: Image.asset(
//                                             Appimages.sync,
//                                             fit: BoxFit.contain,
//                                           ),
//                                         ),
//                                       ),
//                                   ],
//                                 ),
//
//                                 // Last Synced centered
//                                 if (lastSyncedTime.isNotEmpty &&
//                                     lastSyncedTime != "Never")
//                                   Padding(
//                                     padding: const EdgeInsets.only(top: 4),
//                                     child: Center(
//                                       child: Text(
//                                         "Last Synced: $lastSyncedTime",
//                                         textAlign: TextAlign.center,
//                                         style: const TextStyle(
//                                           fontSize: 14,
//                                           color: Colors.black,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                               ],
//                             ),
//                           ),
//                           // Container(
//                           //   width: double.infinity,
//                           //   padding: const EdgeInsets.symmetric(vertical: 8),
//                           //   color: _connectionState == 3
//                           //       ? Colors.green.withOpacity(0.1)
//                           //       : Colors.orange.withOpacity(0.1),
//                           //   child: Column(
//                           //     mainAxisAlignment: MainAxisAlignment.center,
//                           //     children: [
//                           //       Row(
//                           //         mainAxisAlignment: MainAxisAlignment.center,
//                           //         children: [
//                           //           const SizedBox(width: 8),
//                           //           Text(
//                           //             _connectionState == 3
//                           //                 ? (currentDeviceId.isNotEmpty ? "Connected - $currentDeviceId" : "Connected")
//                           //                 : "Connecting...", // It only says Connecting or Connected!
//                           //             style: TextStyle(
//                           //               fontSize: 14,
//                           //               color: _connectionState == 3
//                           //                   ? Colors.green
//                           //                   : Colors.orange,
//                           //               fontWeight: FontWeight.bold,
//                           //             ),
//                           //           ),
//                           //         ],
//                           //       ),
//                           //       if (lastSyncedTime.isNotEmpty && lastSyncedTime != "Never")
//                           //         Padding(
//                           //           padding: const EdgeInsets.only(top: 4.0),
//                           //           child: Text(
//                           //             "Last Synced: $lastSyncedTime",
//                           //             style: TextStyle(
//                           //               fontSize: 14,
//                           //               color: Colors.black,
//                           //             ),
//                           //           ),
//                           //         ),
//                           //     ],
//                           //   ),
//                           // ),
//                           //     if (_isSyncing)
//                           //       LinearProgressIndicator(
//                           //         minHeight: 6,
//                           //         backgroundColor: Colors.grey.shade300,
//                           //         valueColor: AlwaysStoppedAnimation<Color>(AppColors.others),
//                           //       ),
//                           Expanded(
//                             child: Consumer<ToggleService>(
//                               builder: (context, toggleService, child) {
//                                 return isLoading
//                                     ? Padding(
//                                   padding: const EdgeInsets.symmetric(horizontal: 15),
//                                   child: ListView(
//                                     physics: BouncingScrollPhysics(),
//                                     children: [
//                                       Padding(
//                                         padding: EdgeInsets.symmetric(horizontal: 10),
//                                         child: Shimmer.fromColors(
//                                           baseColor: Colors.grey[300]!,
//                                           highlightColor: Colors.grey[100]!,
//                                           child: Container(
//                                             height: 24,
//                                             width: 100,
//                                             color: Colors.grey[300],
//                                           ),
//                                         ),
//                                       ),
//                                       SizedBox(height: 20),
//                                       for (int i = 0; i < 4; i++)
//                                         Padding(
//                                           padding: const EdgeInsets.only(bottom: 10),
//                                           child: Shimmer.fromColors(
//                                             baseColor: Colors.grey[300]!,
//                                             highlightColor: Colors.grey[100]!,
//                                             child: Container(
//                                               height: 120,
//                                               decoration: BoxDecoration(
//                                                 color: Colors.grey[300],
//                                                 borderRadius: BorderRadius.circular(8),
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                     ],
//                                   ),
//                                 )
//                                     : Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Container(
//                                       child: Row(
//                                         mainAxisAlignment: MainAxisAlignment.center,
//                                         children: [
//                                           Text(
//                                             'Daily Dashboard: $weekdate',
//                                             style: Apptextstyle.s18wbcB,
//                                           ),
//                                         ],
//                                       ),
//                                     ),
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
//                                                   chart: KeyedSubtree(key: ValueKey(_chartRefreshKey), child: BloodPressureChart()),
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
//                                                   chart: KeyedSubtree(key: ValueKey(_chartRefreshKey), child: HeartRateChartPage()),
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
//                                                   chart: KeyedSubtree(key: ValueKey(_chartRefreshKey), child: StepsChart()),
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
//                                                   chart: KeyedSubtree(key: ValueKey(_chartRefreshKey), child: SleepChart()),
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
//                                                   chart: KeyedSubtree(key: ValueKey(_chartRefreshKey), child: BloodOxygenChartPage()),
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
//                                                   chart: KeyedSubtree(key: ValueKey(_chartRefreshKey), child: WeightChartPage()),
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
