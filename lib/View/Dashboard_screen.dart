

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'dart:async';
import 'package:animated_notch_bottom_bar/animated_notch_bottom_bar/animated_notch_bottom_bar.dart';
import 'package:azpire_new/Cling%20Connections/sync_data.dart';
import 'package:azpire_new/Controller/AdminController.dart';
import 'package:azpire_new/Controller/notifications_controller.dart';
import 'package:azpire_new/Model/Today_medicine_model.dart';
import 'package:azpire_new/View/Notifications.dart';
import 'package:azpire_new/local_storage/dashboard_launch_state_service.dart';
import 'package:azpire_new/widgets/dashboard_splash_content.dart';
import 'package:azpire_new/widgets/dashboard_splash_bottom_sheet.dart';
import 'package:azpire_new/View/AdminScreen.dart';
import 'package:azpire_new/Cling%20Connections/clingchannelHandler.dart';
import 'package:azpire_new/Cling%20Connections/minute_data.dart';
import 'package:azpire_new/Cling%20Connections/sync_data.dart';
import 'package:azpire_new/Controller/dashboard_controller.dart';
import 'package:azpire_new/View/Dialy_steps.dart';
import 'package:azpire_new/View/Heart_rate.dart';
import 'package:azpire_new/View/Sleep_chart.dart';
import 'package:azpire_new/View/blood_oxygenpressure.dart';
import 'package:azpire_new/View/blood_pressure.dart';
import 'package:azpire_new/View/profile.dart';
import 'package:azpire_new/View/weight.dart';
import 'package:azpire_new/cling_ble_service.dart';
import 'package:azpire_new/healthkit/HealthKit.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/utils/appimages.dart';
import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:azpire_new/widgets/CustomBottomNavBar.dart';
import 'package:azpire_new/widgets/charts/dashboard_blood_pressure.dart';
import 'package:azpire_new/widgets/charts/dashboard_daily_steps.dart';
import 'package:azpire_new/widgets/charts/dashboard_heart_rate.dart';
import 'package:azpire_new/widgets/charts/dashboard_sleep.dart';
import 'package:azpire_new/widgets/charts/dashboard_bloodoxygen.dart';
import 'package:azpire_new/widgets/charts/dashboard_weight_chart.dart';
import 'package:azpire_new/widgets/shimmer_effects.dart';
import 'package:azpire_new/widgets/text_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart'; // Import shimmer
import '../Cling Connections/health_connect_service.dart';
import '../Cling Connections/health_data.dart';
import '../Controller/ToggleController.dart';
import '../menu/NavMneu.dart';
import '../utils/apptext.dart';
import '../widgets/custom_card.dart';
import '../widgets/disclaimers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;


class DashboardScreen extends StatefulWidget {
  final String? deviceID;
  const DashboardScreen({super.key, this.deviceID});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  //final HealthDataController _healthDatacontroller = HealthDataController();
  List<Map<String, dynamic>> minuteDataList = [];
  //late MinuteDataController _minuteDatacontroller;
  final _advancedDrawerController = AdvancedDrawerController();
  final NotificationsController _notifycontroller = NotificationsController();
  final DashboardController _dashboardcontroller = DashboardController();
  final AdminController _toggleController = AdminController();
  String t1 = "";
  String t2 = "";
  String datetime = "";
  String heartRate = "";
  String spo2 = "";
  String steps = "";
  int weight = 0;
  String sleep = "";
  String bps = "";
  var profilephoto ;
  String bpd = "";
  String sys = "";
  String Dia = "";
  String weekdate = "";
  bool isLoggedIn = false;
  var user_id;
  var name;
  var mobile_no;
  var email;
  var pofileimage;
  var noti_count;
  String? deepPercentage;
  String? lightPercentage;
  String? middlePercentage;
  String oxygen = "";
  String formattedDateTime = " ";
  bool isLoading = true;
  List title = ["Blood Pressure", "Heart Rate", "Avg Daily Steps", "Sleep", "Weight"];
  static const platform = MethodChannel('cling_sdk');
  String notificationMessage = "Waiting for data...";
  Map<String, dynamic>? dailyData;
  Timer? _syncTimer;
  /// Controller to handle bottom nav bar and also handles initial page
  final NotchBottomBarController _controller = NotchBottomBarController(index: 0);
  late SyncService _syncService;
  Map<String, dynamic>? _dailyData;
  bool _hasNavigated = false;
  bool _hasLoadedOnce = false;
  Timer? _toggleRefreshTimer;
  bool _loading = true;
  bool _isNudgeCalled = false;
  int _connectionState = ClingChannelHandler().lastKnownConnectionState; // 0=Disconnected, 1=Connecting, 3=Connected
  String currentDeviceId = "";
  Timer? _connectionTimer;
  bool _isSyncing = false;
  bool _isInitialSyncing = false;
  //int _chartRefreshKey = 0;
  String lastSyncedTime = "Never";
  bool _hasSyncedOnce = false;
  bool _syncProgressCompleted = false;
  bool _isPopupVisible = false;
  Timer? _popupTimer;
  int? _watchBatteryPercentage;
  Timer? _disconnectDebounceTimer;
  int _syncPercentage = 0;
  Timer? _syncProgressTimer;
  String? nudgeText;
  String? nudgeTimeText;
  bool _isNudgeExpanded = true;
  bool _isAutoReconnecting = false;
  DateTime? _lastReconnectAttempt;

  void _startSyncProgressTimer() {
    _syncProgressTimer?.cancel();
    if (mounted) {
      setState(() {
        _isSyncing = true;
        _syncPercentage = 0;
        _syncProgressCompleted = false;
      });
    }

    int secondsAtNinety = 0;
    _syncProgressTimer = Timer.periodic(const Duration(milliseconds: 1000), (timer) {
      if (!mounted || !_isSyncing) {
        timer.cancel();
        return;
      }
      if (_syncPercentage < 90) {
        setState(() {
          _syncPercentage = (_syncPercentage + 10).clamp(0, 90);
        });
      } else {
        secondsAtNinety++;
        // If sync has reached 90% and native data is finished/idle for 5 seconds, finish to 100%
        if (secondsAtNinety >= 5) {
          timer.cancel();
          _completeSyncProgress();
        }
      }
    });
  }

  String _formatDeviceDisplayName(String raw) {
    if (raw.isEmpty) return "";
    String clean = raw.trim();
    if (clean.startsWith("Cling_")) {
      clean = clean.replaceFirst("Cling_", "");
    }
    if (clean.length > 8 && !clean.contains(" ")) {
      return "GE ${clean.substring(clean.length - 4)}";
    }
    return clean;
  }

  void _stopSyncProgress() {
    _syncProgressTimer?.cancel();
    _syncProgressTimer = null;
    if (mounted) {
      setState(() {
        _isSyncing = false;
        _syncPercentage = 0;
      });
    }
  }

  void _completeSyncProgress() async {
    _syncProgressTimer?.cancel();
    _syncProgressTimer = null;
    String newTime = DateFormat('MMM dd, yyyy HH:mm').format(DateTime.now());
    SharedPreferences.getInstance().then((prefs) {
      prefs.setString('lastSyncedTime', newTime);
    });
    if (mounted) {
      setState(() {
        _syncPercentage = 100;
        _isSyncing = false;
        _isInitialSyncing = false;
        _syncProgressCompleted = true;
        lastSyncedTime = newTime;
      });
      await _syncService.flushPendingDataAndRefresh();
      await loadDashboardData(isSilent: true);
      _loadRecentRecords();
      if (mounted && isLoading) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  final GlobalKey<BloodPressureChartState> _bpChartKey = GlobalKey();
  final GlobalKey<HeartRateChartPageState> _hrChartKey = GlobalKey();
  final GlobalKey<StepsChartState> _stepsChartKey = GlobalKey();
  final GlobalKey<SleepChartState> _sleepChartKey = GlobalKey();
  final GlobalKey<BloodOxygenChartPageState> _spo2ChartKey = GlobalKey();
  final GlobalKey<WeightChartPageState> _weightChartKey = GlobalKey();
  List<TodayMedicine> todayMedicines = [];

  final DraggableScrollableController _splashSheetController = DraggableScrollableController();
  bool _dashboardSplashShown = false;
  bool _isSplashSheetVisible = false;
  bool _hasCheckedLaunchState = false;
  Map<String, dynamic>? _recentRecordsData;

  Future<void> _checkSplashLaunchState() async {
    bool splashShown = await DashboardLaunchStateService.isSplashShown();
    if (!mounted) return;
    setState(() {
      _dashboardSplashShown = splashShown;
      _hasCheckedLaunchState = true;
      _isSplashSheetVisible = true;
    });

    if (!splashShown) {
      await DashboardLaunchStateService.setSplashShown(true);
    }
  }


  Future<void> _loadRecentRecords() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var currentUserId = prefs.getString('user_id') ?? "102";
    final data = await _dashboardcontroller.fetchRecentRecords(currentUserId);
    if (mounted && data != null) {
      setState(() {
        _recentRecordsData = data;
      });
    }
  }




  void _collapseSplashSheet() {
    if (_splashSheetController.isAttached) {
      _splashSheetController.animateTo(
        DashboardSplashBottomSheet.collapsedSize,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _loadLastSyncedTime() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        lastSyncedTime = prefs.getString('lastSyncedTime') ?? "Never";
      });
    }
  }

  Future<void> _attemptAutoReconnect(String rawId) async {
    if (kIsWeb || !Platform.isAndroid || rawId.isEmpty) return;
    if (_connectionState == 3 || _isAutoReconnecting) return;

    final prefs = await SharedPreferences.getInstance();
    String currentSavedId = prefs.getString('DeviceId') ?? "";
    if (currentSavedId.isEmpty) {
      print("[Dashboard] No registered device in prefs, skipping auto reconnect.");
      return;
    }

    final now = DateTime.now();
    if (_lastReconnectAttempt != null &&
        now.difference(_lastReconnectAttempt!).inSeconds < 12) {
      return;
    }

    _lastReconnectAttempt = now;
    _isAutoReconnecting = true;
    print("[Dashboard] Registered device ID: $currentSavedId");
    print("[Dashboard] Checking existing Bluetooth connection (state: $_connectionState)");
    print("[Dashboard] Requesting auto reconnect for: $currentSavedId");

    ClingBleService.autoReconnect(currentSavedId).then((_) {
      Future.delayed(const Duration(seconds: 12), () {
        if (mounted) {
          _isAutoReconnecting = false;
        }
      });
    }).catchError((e) {
      print("❌ Auto reconnect error: $e");
      if (mounted) {
        _isAutoReconnecting = false;
      }
    });
  }

  Future<void> _checkInitialConnection() async {
    final prefs = await SharedPreferences.getInstance();
    String savedName = prefs.getString('DeviceId') ?? "";
    String rawId = savedName;
    String deviceId = _formatDeviceDisplayName(rawId);
    int state = await ClingBleService.getConnectionState();

    if (mounted) {
      setState(() {
        _connectionState = state;
        if (deviceId.isNotEmpty) {
          currentDeviceId = deviceId;
        } else {
          currentDeviceId = "";
        }
      });
      if (state == 3) {
        _updateWatchBattery();
        _syncService.startSync();
      } else if (Platform.isAndroid && rawId.isNotEmpty && state == 0) {
        _attemptAutoReconnect(rawId);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.deviceID != null && widget.deviceID!.isNotEmpty) {
      currentDeviceId = _formatDeviceDisplayName(widget.deviceID!);
    }
    _loadLastSyncedTime();
    final clingHandler = ClingChannelHandler();
    clingHandler.initialize();
    clingHandler.onConnectionStateChanged = (state) {
      if (mounted) {
        setState(() {
          _connectionState = state;
          if (state == 3 && !_hasSyncedOnce) {
            _isSyncing = true;
            _isInitialSyncing = true;
            _syncProgressCompleted = false;
            isLoading = true;
          }
        });
        if (state == 3 && !_hasSyncedOnce) {
          _hasSyncedOnce = true;
          _startSyncProgressTimer();
          _syncService.startSync();
        }
      }
    };
    clingHandler.onSyncProgress = (progress) {
      print("🔔 Dashboard received onSyncProgress: $progress");
      int percentage = int.tryParse(progress['percentage']?.toString() ?? '0') ?? 0;
      double ratio = double.tryParse(progress['progress']?.toString() ?? '0') ?? 0.0;
      int total = int.tryParse(progress['total']?.toString() ?? '0') ?? 0;
      int current = int.tryParse(progress['current']?.toString() ?? '0') ?? 0;
      String status = progress['status']?.toString() ?? '';

      if (percentage == 0 && ratio > 0) {
        percentage = (ratio * 100).round();
      }
      if (percentage == 0 && total > 0) {
        percentage = ((current / total) * 100).round();
      }

      if (mounted) {
        if (status == 'completed' || percentage >= 100 || (total > 0 && current >= total)) {
          _completeSyncProgress();
        } else if (percentage > _syncPercentage && percentage < 90) {
          setState(() {
            _syncPercentage = percentage;
            _isSyncing = true;
          });
        }
      }
    };
    _syncService = SyncService(
      updateMessage: (msg) {
        print("📝 Message: $msg");
        // ✅ Guard: only call setState if widget is still in the tree
        if (!mounted) return;
        setState(() => notificationMessage = msg);
      },
      onDailyDataReceived: (data) {
        // ✅ Guard: only call setState if widget is still in the tree
        if (!mounted) return;
        setState(() => _dailyData = data);
      },
      onDashboardRefresh: () {
        print("🔄 Refreshing dashboard after sync");
        // ✅ Guard: only refresh if widget is still alive
        if (!mounted) return;
        loadDashboardData(isSilent: true);
        _loadRecentRecords();
        _loadLastSyncedTime();
        if (mounted && isLoading) {
          setState(() {
            isLoading = false;
          });
        }
      },
      onSyncComplete: () {
        print("✅ Sync complete from API");
        if (mounted) {
          _completeSyncProgress();
        }
      },
      shouldSync: true,
      onSyncStateChanged: (isSyncing) {
        if (mounted) {
          if (isSyncing) {
            _startSyncProgressTimer();
          } else {
            _stopSyncProgress();
          }
        }
      },
    );
    _checkInitialConnection();
    // Initial sync is now triggered by the connection state becoming 3.
    _initializeAllData();
    _startToggleAutoRefresh();
    // _initHealthKit();
    _showMedicalDisclaimer();

    _connectionTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      int state = await ClingBleService.getConnectionState();

      final prefs = await SharedPreferences.getInstance();
      String savedName = prefs.getString('DeviceId') ?? "";
      String rawId = savedName;
      String deviceId = _formatDeviceDisplayName(rawId);

      if (rawId.isEmpty) {
        if (mounted && (_connectionState != 0 || currentDeviceId.isNotEmpty)) {
          setState(() {
            _connectionState = 0;
            currentDeviceId = "";
          });
        }
        return;
      }

      if (state == 3) {
        _disconnectDebounceTimer?.cancel();
        _disconnectDebounceTimer = null;
        _updateWatchBattery();

        if (mounted && (_connectionState != 3 || currentDeviceId != deviceId)) {
          bool reconnected = (_connectionState == 0 || _connectionState == 1);
          setState(() {
            _connectionState = 3;
            if (deviceId.isNotEmpty) {
              currentDeviceId = deviceId;
            }
          });

          if (!_hasSyncedOnce) {
            _hasSyncedOnce = true;
            _startSyncProgressTimer();
            _syncService.startSync();
          }
          else if (reconnected) {
            print("🔄 Device reconnected, fetching latest data...");
            loadDashboardData();
          }
        }
      } else {
        // If connection dropped from 3 to 0 or 1, start a 4.5 second grace debounce
        if (_connectionState == 3 && _disconnectDebounceTimer == null) {
          _disconnectDebounceTimer = Timer(const Duration(milliseconds: 4500), () {
            if (mounted) {
              setState(() {
                _connectionState = state;
                if (deviceId.isNotEmpty) {
                  currentDeviceId = deviceId;
                }
              });
            }
          });
        } else if (_connectionState != 3) {
          if (mounted && (_connectionState != state || (deviceId.isNotEmpty && currentDeviceId != deviceId))) {
            setState(() {
              _connectionState = state;
              if (deviceId.isNotEmpty) {
                currentDeviceId = deviceId;
              }
            });
          }
          if (Platform.isAndroid && state == 0 && rawId.isNotEmpty) {
            _attemptAutoReconnect(rawId);
          }
        }
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      _checkSplashLaunchState();
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        final status = await AppTrackingTransparency.trackingAuthorizationStatus;
        if (status == TrackingStatus.notDetermined) {
          await AppTrackingTransparency.requestTrackingAuthorization();
        }
        if(user_id == "102")
        await HealthConnectService().requestFirstTimeAuthorizationIfNeeded();
      }
    });
    print("Hello1");
    // WidgetsBinding.instance.addPostFrameCallback((_) async {
    //   print("Hello2");
    //   if (!mounted) return;
    //   print("Hello3");
    //   // Wait until the page is visible
    //   await Future.delayed(const Duration(seconds: 2));
    //   print("Hello4");
    //   if (!mounted) return;
    //   print("Hello5");
    //   await _initHealthKit();
    // });
  }

  Future<void> _showMedicalDisclaimer() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    bool hasSeenDisclaimer = prefs.getBool('hasSeenMedicalDisclaimer') ?? false;

    if (!hasSeenDisclaimer && mounted) {
      await Future.delayed(Duration(seconds: 1)); // Wait for build
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => MedicalDisclaimerDialog(),
      );
      await prefs.setBool('hasSeenMedicalDisclaimer', true);
    }
  }


  String? _formatPercentage(dynamic value) {
    if (value is String) {
      final stripped = value.replaceAll('%', '');
      final parsed = double.tryParse(stripped);
      return parsed != null ? '${parsed.toStringAsFixed(1)}%' : null;
    } else if (value is num) {
      return '${value.toDouble().toStringAsFixed(1)}%';
    }
    return null;
  }

  @override
  void dispose() {
    // Cancel timers FIRST so they cannot fire any callback during or after disposal
    _toggleRefreshTimer?.cancel();
    _toggleRefreshTimer = null;
    _connectionTimer?.cancel();
    _connectionTimer = null;
    _disconnectDebounceTimer?.cancel();
    _disconnectDebounceTimer = null;
    _syncProgressTimer?.cancel();
    _syncProgressTimer = null;
    _syncTimer?.cancel();
    _syncTimer = null;
    // Dispose SyncService so its internal periodic timers also stop
    _syncService.dispose();
    _splashSheetController.dispose();
    super.dispose();
  }

  Future<void> loadDashboardData({bool isSilent = true}) async {
    // ✅ Guard before async work begins
    if (!mounted) return;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    print("user_id:$user_id");
    // String deviceId = prefs.getString('DeviceId') ?? "";
    // print("Stored DeviceId: $deviceId");

    if (!isSilent && mounted) {
      setState(() => isLoading = true);
    }

    final data = await _dashboardcontroller.fetchDashboardload(user_id);
    // ✅ Guard after await — widget may have been disposed while waiting
    if (!mounted) return;
    if (data != null) {

      DateTime originalDateTime = DateFormat('yyyy-MM-dd hh:mm:ss a').parse(data['collection_date']);
      String formattedDateTime = DateFormat('MMMM d, yyyy, HH:mm').format(originalDateTime);

      // Initialize defaults
      String deep = '';
      String middle = '';
      String light = '';

      // Extract sleep_list
      List<dynamic> rawSleepList = data['sleep_list'] ?? [];

      for (var item in rawSleepList) {
        switch (item['sleep_value']) {
        // case 4:
        //   deep = item['percentage'];
        //   break;
        // case 3:
        //   middle = item['percentage'];
        //   break;
        // case 2:
        //   light = item['percentage'];
        //   break;

          case 3:
            deep = item['percentage'];
            break;
          case 4:
            middle = item['percentage'];
            break;
          case 2:
            light = item['percentage'];
            break;
        }
      }

      // -----------------------------
      // TODAY MEDICINES
      // -----------------------------

      List<dynamic> rawTodayMedicines =
          data['today_medicines'] ?? [];

      List<TodayMedicine> medicines =
      rawTodayMedicines
          .map(
            (item) => TodayMedicine.fromJson(
          Map<String, dynamic>.from(item),
        ),
      )
          .toList();

      print("Today medicines: ${medicines.length}");

      for (var medicine in medicines) {
        print(
          "Medicine: ${medicine.medicineName}, "
              "Times: ${medicine.times}",
        );
      }

      if (mounted) {
        setState(() {
          profilephoto = data['profile_image'].toString();
          bps = data['blood_pressure_systolic'].toString();
          bpd = data['blood_pressure_diastolic'].toString();
          heartRate = data['heart_rate'].toString();
          steps = data['daily_steps'].toString();
          weight = data['weight'] ?? 0; // weight as int
          sleep = data['sleep'].toString();
          oxygen = "${data['oxygen'] ?? 0}%";
          datetime = formattedDateTime;
          weekdate = data['week_range'].toString();
          deepPercentage = deep;
          middlePercentage = middle;
          lightPercentage = light;
          todayMedicines =
              medicines;
          nudgeText = data['nudge']?.toString();
          nudgeTimeText = data['nudge_time']?.toString();
          if (!isSilent) {
            isLoading = false;
          }
        });

        // 🔄 Silently refresh chart graphs without showing shimmer
        _bpChartKey.currentState?.Day_Chart(isSilent: true);
        _hrChartKey.currentState?.Day_Chart(isSilent: true);
        _stepsChartKey.currentState?.Day_Chart(isSilent: true);
        _sleepChartKey.currentState?.Day_Chart(isSilent: true);
        _spo2ChartKey.currentState?.Day_Chart(isSilent: true);
        _weightChartKey.currentState?.Day_Chart(isSilent: true);
      }
    } else {
      if (!isSilent && mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> loadNudges() async {
    if (_isNudgeCalled) return;

    _isNudgeCalled = true;

    final response = await _dashboardcontroller.submitNudge();

    if (!mounted) return;

    if (response != null) {
      print("Nudge: ${response['nudge_text']}");
    }
  }



  Widget _buildDashboardCardShimmer() {
    final screenSize = MediaQuery.of(context).size;
    final double portraitHeight = screenSize.height > screenSize.width
        ? screenSize.height
        : screenSize.width;

    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 75,
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          ...List.generate(
            3,
            (index) => Container(
              height: portraitHeight * 0.45,
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentNudgesWidget() {
    if (nudgeText == null || nudgeText!.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    String formattedTime = "";
    if (nudgeTimeText != null && nudgeTimeText!.trim().isNotEmpty) {
      try {
        DateTime parsedDate = DateFormat("yyyy-MM-dd hh:mm:ss a").parse(nudgeTimeText!.trim());
        formattedTime = DateFormat("MMM d, yyyy - hh:mm a").format(parsedDate);
      } catch (e) {
        try {
          DateTime parsedDate = DateTime.parse(nudgeTimeText!.trim());
          formattedTime = DateFormat("MMM d, yyyy - hh:mm a").format(parsedDate);
        } catch (_) {
          formattedTime = nudgeTimeText!.trim();
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap:() => Get.to(() => Notifications_Screen()),
          child: Container(
            margin: EdgeInsets.only(bottom: 10),
            width: double.infinity,
            //margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.fromLTRB(
              12,
              0,
              12,
              18,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFf0f3f8),
              //color: Color(0xFFffffff),
              //color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                // color: const Color(0xFFE2E8F0),
                color: Colors.grey.shade300,
                width: 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isNudgeExpanded = !_isNudgeExpanded;
                    });
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Row(
                          children:  [
                            Icon(
                              Icons.auto_awesome,
                              //color: Color(0xFF0D9488),
                              color: AppColors.updatedcolor,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text(
                              "Recent Nudge",
                              style: TextStyle(
                                fontFamily: "Inter",
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                                color: AppColors.updatedblack,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AnimatedRotation(
                        duration: const Duration(milliseconds: 200),
                        turns: _isNudgeExpanded ? 0.5 : 0,
                        child: const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColors.updatedcolor,
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 250),
                  crossFadeState: _isNudgeExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: const SizedBox.shrink(),
                  secondChild: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      Text(
                        nudgeText!,
                        style: const TextStyle(
                          fontFamily: "Inter",
                          fontSize: 13.5,
                          height: 1.45,
                          fontWeight: FontWeight.w400,
                          color: AppColors.updatedblack,
                        ),
                      ),
                      if (formattedTime.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          formattedTime,
                          style: const TextStyle(
                            fontFamily: "Inter",
                            fontSize: 11.5,
                            fontWeight: FontWeight.w400,
                            color: AppColors.updatedblack,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _openDashboardSplashSheet() {
    if (!mounted) return;

    if (_splashSheetController.isAttached) {
      _splashSheetController.animateTo(
        1.0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _loadNotificationCount() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    final count = await _notifycontroller.getNotificationCount(user_id);
    if (mounted) {
      setState(() {
        noti_count = count;
      });
    }
  }

  Future<void> checkSession() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
      });
    }
    print("isLoggedIn$isLoggedIn");
  }

  Future<void> _initializeAllData() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    await Future.wait([
      loaddata(),
      loadDashboardData(isSilent: false),
      _loadRecentRecords(),
      _loadFromAPI(),
      _loadNotificationCount(),
      checkSession(),
    ]);

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }

    loadNudges();
  }

  Future<void> loaddata() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        user_id = prefs.getString('user_id');
        name = prefs.getString('name');
        mobile_no = prefs.getString('mobile_no');
        email = prefs.getString('email');
        pofileimage = prefs.getString('pofile');
      });
    }

    if (prefs.getString("name") != null) {
      await prefs.setString("username", prefs.getString("name")!);
    }

  }

  void _startToggleAutoRefresh() {
    _toggleRefreshTimer = Timer.periodic(const Duration(seconds: 10), (Timer timer) {
      // ✅ Self-cancel if the widget was disposed between ticks
      if (!mounted) {
        timer.cancel();
        return;
      }
      _loadFromAPI();
    });
  }

  Future<void> _loadFromAPI() async {
    // ✅ Guard: widget may have been disposed before the async result returns
    if (!mounted) return;
    setState(() => _loading = true);

    final result = await _toggleController.fetchAllToggles();

    // ✅ Guard again after await — widget could have been disposed while waiting
    if (!mounted) return;

    if (result != null && result.data.isNotEmpty) {
      // Get ToggleService and update it — safe because mounted is true
      final toggleService = Provider.of<ToggleService>(context, listen: false);

      // Create a map to store new values
      Map<String, bool> newValues = {
        'BloodPressure': false,
        'HeartRate': false,
        'Steps': false,
        'Sleep': false,
        'Spo2': false,
        'Weight': false,
      };

      // Update based on API response
      for (final toggle in result.data) {
        final isOn = toggle.toggleStatus.toUpperCase() == "ON";
        switch (toggle.tableType) {
          case "BloodPressure":
            newValues['BloodPressure'] = isOn;
            break;
          case "HeartRate":
            newValues['HeartRate'] = isOn;
            break;
          case "Steps":
            newValues['Steps'] = isOn;
            break;
          case "Sleep":
            newValues['Sleep'] = isOn;
            break;
          case "Spo2":
            newValues['Spo2'] = isOn;
            break;
          case "Weight":
            newValues['Weight'] = isOn;
            break;
        }
      }

      // Update the ToggleService with all values
      toggleService.updateToggleStates(
        bloodPressure: newValues['BloodPressure'],
        heartRate: newValues['HeartRate'],
        steps: newValues['Steps'],
        sleep: newValues['Sleep'],
        spo2: newValues['Spo2'],
        weight: newValues['Weight'],
      );
    }

    if (mounted) setState(() => _loading = false);
  }




  ExitAppDialog(){}

  Future<void> _updateWatchBattery() async {
    if (_connectionState == 3) {
      final battery = await ClingBleService.getWatchBattery();
      print("battery_percent:$battery");
      if (mounted && battery != null) {
        setState(() {
          _watchBatteryPercentage = battery;
        });

      }
    }
  }

  void _showConnectionPopup(BuildContext context) {
    _updateWatchBattery();
    setState(() {
      _isPopupVisible = !_isPopupVisible;
    });

    _popupTimer?.cancel();
    if (_isPopupVisible) {
      _popupTimer = Timer(const Duration(seconds: 5), () {
        if (mounted && _isPopupVisible) {
          setState(() {
            _isPopupVisible = false;
          });
        }
      });
    }
  }

  Widget _buildHeaderRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(15),),color: AppColors.White
        ),
        child: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                children: [
                  Container(
                    padding:  EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      //color: Colors.deepPurple.withOpacity(0.1),
                      color: Color(0xFFecf3f9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child:  Icon(Icons.calendar_month, color: AppColors.updatedcolor, size: 28),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       Text(
                        "Daily Dashboard:",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                      ),
                      Text(
                        weekdate,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.updatedcolor),
                      ),
                    ],
                  ),
                ],
              ),
              // GestureDetector(
              //   onTap: () => _showConnectionPopup(context),
              //   child: Container(
              //     padding: const EdgeInsets.all(10),
              //     decoration: BoxDecoration(
              //       color: Colors.white,
              //       // color: _connectionState == 3
              //       //     ? Colors.green.shade50
              //       //     : Colors.orange.shade50,
              //       shape: BoxShape.circle,
              //       border: Border.all(
              //         color: _connectionState == 3
              //             ? Colors.green.shade100
              //             : Colors.orange.shade100,
              //         width: 2,
              //       ),
              //       // boxShadow: [
              //       //   BoxShadow(
              //       //     //color: (_connectionState == 3 ? Colors.green : Colors.orange).withOpacity(0.5),
              //       //     //   color: _connectionState == 3
              //       //     //       ? Colors.green.shade200
              //       //     //       : Colors.orange.shade200,
              //       //       color: _connectionState == 3 ? Colors.green : Colors.orange,
              //       //     blurRadius: 6,
              //       //     offset: const Offset(0, 3)
              //       //   ),
              //       // ],
              //     ),
              //     child: Image.asset(
              //       _isSyncing ? Appimages.sync : (_connectionState == 3 ? Appimages.watch_coonect : Appimages.watch_connecting),
              //       width: 48,
              //       height: 48,
              //       fit: BoxFit.contain,
              //       color: _isSyncing ? AppColors.others : (_connectionState == 3 ? Colors.green : Colors.orange),
              //     ),
              //
              //   ),
              // ),
              GestureDetector(
                onTap: () => _showConnectionPopup(context),
                child: _isSyncing
                    ? SizedBox(
                        width: 58,
                        height: 58,
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              child: CircularProgressIndicator(
                                value: _syncPercentage > 0 ? _syncPercentage / 100.0 : null,
                                strokeWidth: 3.0,
                                backgroundColor: AppColors.updatedcolor.withOpacity(0.15),
                                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.updatedcolor),
                              ),
                            ),
                            Center(
                              child: Image.asset(
                                Appimages.watch_icon,
                                width: 26,
                                height: 26,
                                fit: BoxFit.contain,
                                color:  AppColors.updatedcolor,
                              ),
                            ),
                            Positioned(
                              bottom: -2,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppColors.updatedcolor, width: 1.2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.06),
                                      blurRadius: 3,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  "$_syncPercentage%",
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.updatedcolor,
                                    height: 1.1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _connectionState == 3
                                    ? Colors.green.shade100
                                    : Colors.purple.shade100,
                                width: 2,
                              ),
                            ),
                            child: Image.asset(
                              _connectionState == 3
                                  ? Appimages.watch_connect
                                  : Appimages.watch_connecting,
                              width: 48,
                              height: 48,
                              fit: BoxFit.contain,
                              color: _connectionState == 3
                                  ? Colors.green
                                  : Color(0xffd9e6f2),
                            ),
                          ),

                          if (_connectionState != 3)
                            Positioned.fill(
                              child: Image.asset(
                                Appimages.watch_connecting_animation,
                                fit: BoxFit.cover,
                              ),
                            ),

                          // ✅ Connected tick symbol
                          // if (_connectionState == 3)
                          //   Positioned(
                          //     right: 4,
                          //     top: 4,
                          //     child: Container(
                          //       width: 17,
                          //       height: 17,
                          //       decoration: const BoxDecoration(
                          //         color: Colors.green,
                          //         shape: BoxShape.circle,
                          //       ),
                          //       child: const Icon(
                          //         Icons.check,
                          //         color: Colors.white,
                          //         size: 12,
                          //       ),
                          //     ),
                          //   ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    return WillPopScope(
      // onWillPop: () async {
      //   ExitAppDialog();
      //   return true;
      // },
        onWillPop: () async {
          bool shouldExit = await showExitConfirmationDialog(context);
          return shouldExit;
        },
        child: Container(
            width: kIsWeb ? 250 : MediaQuery.of(context).size.width * 0.7,
            child: AdvancedDrawer(
                controller: _advancedDrawerController,
               // backdropColor: Colors.grey.shade100,
                backdropColor: AppColors.updatedcolor,
                drawer: NavMenu(name: name, email: email, profile: profilephoto, noti_count: noti_count),
                child: Scaffold(
                  backgroundColor: AppColors.updatedcolor,
                  appBar: AppBar(
                    automaticallyImplyLeading: false,
                    backgroundColor: AppColors.updatedcolor,
                    title:
                    // isLoading
                    //     ? ShimmerLoadingItem()
                    //     :
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: (){
                            Get.to(()=>Profile());
                          },
                          child: profilephoto != null ? CircleAvatar(
                            backgroundImage: NetworkImage(profilephoto),
                            radius: 20,
                          ) : CircleAvatar(
                            backgroundImage: AssetImage(Appimages.profilelogo),
                            radius: 20,
                          ),
                        ),
                        SizedBox(width: 20),
                        TextTitle1(
                          title: "Hi, ${name.toString().capitalizeFirst}",
                          color: AppColors.White,
                        ),
                        Spacer(),
                        IconButton(
                          onPressed: () {
                            _advancedDrawerController.showDrawer();
                          },
                          icon: Icon(
                            Icons.menu,
                            color: AppColors.White,
                          ),
                        ),
                      ],
                    ),
                  ),
                  body: Stack(
                    children: [
                      Column(
                        children: [
                          _buildHeaderRow(),
                          Expanded(
                            child: Consumer<ToggleService>(
                              builder: (context, toggleService, child) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: ListView(
                                        physics: BouncingScrollPhysics(),
                                        padding: EdgeInsets.symmetric(horizontal: 15),
                                        children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                               // SizedBox(height: 10),
                                                _buildRecentNudgesWidget(),
                                                if (toggleService.showBloodPressure && user_id != "102")
                                                  CustomCard1(
                                                    title: AppText.bp,
                                                    t1: bps,
                                                    t2: '$bpd',
                                                    Bps: AppText.SYS,
                                                    Bpd: AppText.DIA,
                                                    bpunit: AppText.bp_unit,
                                                    t2fontsize: 24,
                                                    datetime: AppText.avg_bp,
                                                    chart: BloodPressureChart(key: _bpChartKey),
                                                    press: () async {
                                                      await Get.to(() => BloodPressureChartPage(name: name, email: email, profile: profilephoto, noti_count: noti_count));
                                                      if (mounted) {
                                                        loadDashboardData();
                                                        _loadNotificationCount();
                                                      }
                                                    },
                                                    color1: AppColors.color1,
                                                    color2: AppColors.color2,
                                                    ),
                                                if (toggleService.showHeartRate)
                                                  CustomCard(
                                                    title: AppText.HR,
                                                    t1: heartRate,
                                                    t2: AppText.HR_unit,
                                                    t2fontsize: 15,
                                                    datetime: AppText.avg_hr,
                                                    chart: HeartRateChartPage(key: _hrChartKey),
                                                    press: () async {
                                                      await Get.to(() => HeartRateChart(name: name, email: email, profile: profilephoto, noti_count: noti_count));
                                                      if (mounted) {
                                                        loadDashboardData();
                                                        _loadNotificationCount();
                                                      }
                                                    },
                                                    color: Color(0xFFe13b4a),
                                                    heading: 'heart',
                                                  ),
                                                if (toggleService.showSteps)
                                                  CustomCard(
                                                    title: AppText.dailysteps,
                                                    t1: NumberFormat.decimalPattern('en_US').format(int.tryParse(steps) ?? 0),
                                                    t2: AppText.D_Steps,
                                                    t2fontsize: 15,
                                                    datetime: AppText.avg_steps,
                                                    chart: StepsChart(key: _stepsChartKey),
                                                    press: () async {
                                                      await Get.to(() => StepsChartPage(name: name, email: email, profile: profilephoto, noti_count: noti_count));
                                                      if (mounted) {
                                                        loadDashboardData();
                                                        _loadNotificationCount();
                                                      }
                                                    },
                                                    color: Color(0xFF9C53C7),
                                                    heading: 'steps',
                                                  ),
                                                if (toggleService.showSleep)
                                                  CustomCardsleep(
                                                    title: AppText.dailysleep,
                                                    t1: sleep,
                                                    t2: "",
                                                    t2fontsize: 15,
                                                    datetime: AppText.avg_sleep,
                                                    chart: SleepChart(key: _sleepChartKey),
                                                    press: () async {
                                                      await Get.to(() => SleepChartPage(name: name, email: email, profile: profilephoto, noti_count: noti_count));
                                                      if (mounted) {
                                                        loadDashboardData();
                                                        _loadNotificationCount();
                                                      }
                                                    },
                                                    color: AppColors.color3,
                                                    deepPercentage: _formatPercentage(deepPercentage),
                                                    middlePercentage: _formatPercentage(middlePercentage),
                                                    lightPercentage: _formatPercentage(lightPercentage),
                                                  ),
                                                if (toggleService.showSpo2 && user_id != "102")
                                                  CustomCardspo2(
                                                    title: AppText.blood_oxygen,
                                                    t1: oxygen,
                                                    t2: "",
                                                    t2fontsize: 15,
                                                    datetime: AppText.avg,
                                                    chart: BloodOxygenChartPage(key: _spo2ChartKey),
                                                    press: () async {
                                                      await Get.to(() => BloodoxygenPressureChartPage(name: name, email: email, profile: profilephoto, noti_count: noti_count));
                                                      if (mounted) {
                                                        loadDashboardData();
                                                        _loadNotificationCount();
                                                      }
                                                    },
                                                    color: AppColors.color4,
                                                  ),
                                                if (toggleService.showWeight)
                                                  CustomCard(
                                                    title: AppText.weight,
                                                    t1: weight.toString(),
                                                    t2: AppText.pounds,
                                                    t2fontsize: 15,
                                                    datetime: AppText.avg,
                                                    chart: WeightChartPage(key: _weightChartKey),
                                                    press: () async {
                                                      await Get.to(() => WeightChart(name: name, email: email, profile: profilephoto, noti_count: noti_count));
                                                      if (mounted) {
                                                        loadDashboardData();
                                                        _loadNotificationCount();
                                                      }
                                                    },
                                                    color: Color(0xffF5B849),
                                                    heading: 'weight',
                                                  ),
                                                if(user_id != "102")
                                                CustommedicineCard(
                                                  title: "Today's Medicine",
                                                  heading: "MEDICATION",
                                                  t2fontsize: 12,
                                                  color: Color(0xff365C7F),
                                                  todayMedicines: todayMedicines,
                                                ),
                                                DisclaimerFooter(),
                                                //DisclaimerFooter2(),
                                                const SizedBox(height: 70,)
                                              ],
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),

                          ),
                        ],
                      ),
                      // if (_isSyncing)
                      //   Positioned(
                      //     bottom: 16,
                      //     left: 24,
                      //     right: 24,
                      //     child: Container(
                      //       height: 12,
                      //       decoration: BoxDecoration(
                      //         borderRadius: BorderRadius.circular(10),
                      //         boxShadow: [
                      //           BoxShadow(
                      //             color: Colors.black.withOpacity(0.1),
                      //             blurRadius: 2,
                      //             offset:  Offset(0, 2),
                      //           ),
                      //         ],
                      //       ),
                      //       child: ClipRRect(
                      //         borderRadius: BorderRadius.circular(10),
                      //         child: LinearProgressIndicator(
                      //           backgroundColor: Colors.grey.shade300,
                      //           valueColor: AlwaysStoppedAnimation<Color>(AppColors.others),
                      //         ),
                      //       ),
                      //     ),
                      //   ),
                      if (_isPopupVisible)
                        GestureDetector(
                          onTap: () => setState(() => _isPopupVisible = false),
                          child: Container(
                            color: Colors.transparent, // transparent barrier to close popup on tap outside
                            width: double.infinity,
                            height: double.infinity,
                          ),
                        ),
                      // if (_isPopupVisible)
                      //   Positioned(
                      //     top: 92,
                      //     right: 0,
                      //     left: 0,
                      //     child: FractionallySizedBox(
                      //      widthFactor: 0.75,
                      //       child: Material(
                      //         color: Colors.transparent,
                      //         child: Container(
                      //           width: double.infinity,
                      //           padding: const EdgeInsets.all(16),
                      //           // width: 220,
                      //           // padding: const EdgeInsets.all(16),
                      //           decoration: BoxDecoration(
                      //             color: Colors.white,
                      //             borderRadius: BorderRadius.circular(10),
                      //             border: Border.all(
                      //               color: const Color(0xFFEAECF0),
                      //               width: 1.0,
                      //             ),
                      //             boxShadow: const [
                      //               BoxShadow(
                      //                 color: Color(0x14000000),
                      //                 blurRadius: 16,
                      //                 offset: Offset(0, 6),
                      //               ),
                      //             ],
                      //           ),
                      //           child: Column(
                      //             mainAxisSize: MainAxisSize.min,
                      //             crossAxisAlignment: CrossAxisAlignment.center,
                      //             children: [
                      //               // Top handle notch
                      //               Container(
                      //                 width: 36,
                      //                 height: 4,
                      //                 decoration: BoxDecoration(
                      //                   color: const Color(0xFFEAECF0),
                      //                   borderRadius: BorderRadius.circular(2),
                      //                 ),
                      //               ),
                      //               const SizedBox(height: 12),
                      //               const Text(
                      //                 "Wearable Status",
                      //                 style: TextStyle(
                      //                   fontSize: 16,
                      //                   fontWeight: FontWeight.bold,
                      //                   color: Color(0xFF1D2939),
                      //                 ),
                      //               ),
                      //               const SizedBox(height: 14),
                      //               // Inner 5-row status card container
                      //               Container(
                      //                 decoration: BoxDecoration(
                      //                   color: Colors.white,
                      //                   borderRadius: BorderRadius.circular(16),
                      //                   border: Border.all(
                      //                     color: const Color(0xFFF2F4F7),
                      //                     width: 1.0,
                      //                   ),
                      //                 ),
                      //                 child: Column(
                      //                   children: [
                      //                     Padding(
                      //                       padding:  EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      //                       child: Row(
                      //                         children: [
                      //                           Container(
                      //                             width: 32,
                      //                             height: 32,
                      //                             decoration:  BoxDecoration(
                      //                               //color: Color(0xFFF4F3FF),
                      //                               color: Color(0xFFecf3f9),
                      //                               shape: BoxShape.circle,
                      //                             ),
                      //                             child: Icon(
                      //                               Icons.watch_outlined,
                      //                               size: 16,
                      //                              // color: Color(0xFF4A4EED),
                      //                               color: AppColors.updatedcolor,
                      //                             ),
                      //                           ),
                      //                           // const SizedBox(width: 12),
                      //                           // const Text(
                      //                           //   "Connection",
                      //                           //   style: TextStyle(
                      //                           //     fontSize: 13,
                      //                           //     fontWeight: FontWeight.w500,
                      //                           //     color: Color(0xFF344054),
                      //                           //   ),
                      //                           // ),
                      //                           // const Spacer(),
                      //                           SizedBox(width: 10,),
                      //                           Text(
                      //                             _connectionState == 3 ? "Connected to $currentDeviceId" : "Connecting",
                      //                             style: TextStyle(
                      //                               fontSize: 13,
                      //                               fontWeight: FontWeight.w500,
                      //                               color: Colors.black
                      //                               // color: _connectionState == 3
                      //                               //     ? const Color(0xFF12B76A)
                      //                               //     : const Color(0xFF4A4EED),
                      //                             ),
                      //                           ),
                      //                         ],
                      //                       ),
                      //                     ),
                      //                     if (_connectionState == 3) ...[
                      //                       const Divider(height: 1, thickness: 1, color: Color(0xFFF2F4F7)),
                      //
                      //                       // Row 3: Last Sync
                      //                       Padding(
                      //                         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      //                         child: Row(
                      //                           children: [
                      //                             Container(
                      //                               width: 32,
                      //                               height: 32,
                      //                               decoration: const BoxDecoration(
                      //                                 //color: Color(0xFFF4F3FF),
                      //                                 color: Color(0xFFecf3f9),
                      //                                 shape: BoxShape.circle,
                      //                               ),
                      //                               child: const Icon(
                      //                                 Icons.timer_outlined,
                      //                                 size: 16,
                      //                                 //color: Color(0xFF4A4EED),
                      //                                 color: AppColors.updatedcolor,
                      //                               ),
                      //                             ),
                      //                             const SizedBox(width: 12),
                      //                             // const Text(
                      //                             //   "Last Sync",
                      //                             //   style: TextStyle(
                      //                             //     fontSize: 13,
                      //                             //     fontWeight: FontWeight.w500,
                      //                             //     color: Color(0xFF344054),
                      //                             //   ),
                      //                             // ),
                      //                             // const Spacer(),
                      //                             // Text(
                      //                             //   _isSyncing ? "..." : (lastSyncedTime.isNotEmpty ? lastSyncedTime : "Just now"),
                      //                             //   style: const TextStyle(
                      //                             //     fontSize: 13,
                      //                             //     fontWeight: FontWeight.w500,
                      //                             //     color: Colors.black
                      //                             //     //color: Color(0xFF667085),
                      //                             //   ),
                      //                             // ),
                      //                             Expanded(
                      //                               child: Text(
                      //                                 "Last Synced On : ${_isSyncing ? "..." : (lastSyncedTime.isNotEmpty ? lastSyncedTime : "Just now")}",
                      //                                 style: const TextStyle(
                      //                                   fontSize: 13,
                      //                                   fontWeight: FontWeight.w500,
                      //                                   color: Colors.black,
                      //                                 ),
                      //                               ),
                      //                             ),
                      //                           ],
                      //                         ),
                      //                       ),
                      //                       // const Divider(height: 1, thickness: 1, color: Color(0xFFF2F4F7)),
                      //                       // // Row 5: Data Sync
                      //                       // Padding(
                      //                       //   padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      //                       //   child: Row(
                      //                       //     children: [
                      //                       //       Container(
                      //                       //         width: 32,
                      //                       //         height: 32,
                      //                       //         decoration: const BoxDecoration(
                      //                       //           color: Color(0xFFF4F3FF),
                      //                       //           shape: BoxShape.circle,
                      //                       //         ),
                      //                       //         child: const Icon(
                      //                       //           Icons.timer_outlined,
                      //                       //           size: 16,
                      //                       //           color: Color(0xFF4A4EED),
                      //                       //         ),
                      //                       //       ),
                      //                       //       const SizedBox(width: 12),
                      //                       //       const Text(
                      //                       //         "Data Sync",
                      //                       //         style: TextStyle(
                      //                       //           fontSize: 13,
                      //                       //           fontWeight: FontWeight.w500,
                      //                       //           color: Color(0xFF344054),
                      //                       //         ),
                      //                       //       ),
                      //                       //       const Spacer(),
                      //                       //       Text(
                      //                       //         _isSyncing ? "Syncing" : "Complete",
                      //                       //         style: TextStyle(
                      //                       //           fontSize: 13,
                      //                       //           fontWeight: FontWeight.w500,
                      //                       //           color: Colors.black
                      //                       //           // color: _isSyncing
                      //                       //           //     ? const Color(0xFF4A4EED)
                      //                       //           //     : const Color(0xFF12B76A),
                      //                       //         ),
                      //                       //       ),
                      //                       //     ],
                      //                       //   ),
                      //                       // ),
                      //                       const Divider(height: 1, thickness: 1, color: Color(0xFFF2F4F7)),
                      //                       // Row 4: Battery
                      //                       Padding(
                      //                         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      //                         child: Row(
                      //                           children: [
                      //                             Container(
                      //                               width: 32,
                      //                               height: 32,
                      //                               decoration: const BoxDecoration(
                      //                                 //color: Color(0xFFF4F3FF),
                      //                                 color: Color(0xFFecf3f9),
                      //                                 shape: BoxShape.circle,
                      //                               ),
                      //                               child:  Icon(
                      //                                 _watchBatteryPercentage == null ? Icons.battery_0_bar :
                      //                                 _watchBatteryPercentage! < 10 ? Icons.battery_1_bar :
                      //                                 _watchBatteryPercentage! < 30 ?  Icons.battery_2_bar :
                      //                                 _watchBatteryPercentage! < 50 ?  Icons.battery_3_bar :
                      //                                 _watchBatteryPercentage! < 70 ?  Icons.battery_4_bar:
                      //                                 _watchBatteryPercentage! < 90 ?  Icons.battery_6_bar:
                      //                                 _watchBatteryPercentage! < 100 ?  Icons.battery_full:
                      //                                 Icons.battery_0_bar,
                      //                                 size: 16,
                      //                                 //color: Color(0xFF4A4EED),
                      //                                 color: AppColors.updatedcolor,
                      //                               ),
                      //                             ),
                      //                             const SizedBox(width: 12),
                      //                             // const Text(
                      //                             //   "Battery",
                      //                             //   style: TextStyle(
                      //                             //     fontSize: 13,
                      //                             //     fontWeight: FontWeight.w500,
                      //                             //     color: Color(0xFF344054),
                      //                             //   ),
                      //                             // ),
                      //                             // const Spacer(),
                      //                             // Text(
                      //                             //   _watchBatteryPercentage != null ? "$_watchBatteryPercentage%" : "--%",
                      //                             //   style: const TextStyle(
                      //                             //     fontSize: 13,
                      //                             //     fontWeight: FontWeight.w500,
                      //                             //       color: Colors.black
                      //                             //     //color: Color(0xFF667085),
                      //                             //   ),
                      //                             // ),
                      //                             Text(
                      //                               "Watch Battery is ${_watchBatteryPercentage != null ? "$_watchBatteryPercentage%" : "--%"}",
                      //                               style: const TextStyle(
                      //                                 fontSize: 13,
                      //                                 fontWeight: FontWeight.w500,
                      //                                 color: Colors.black,
                      //                               ),
                      //                             ),
                      //                           ],
                      //                         ),
                      //                       ),
                      //                     ],
                      //                   ],
                      //                 ),
                      //               ),
                      //             ],
                      //           ),
                      //         ),
                      //       ),
                      //     ),
                      //
                      //   ),
                      if (_isPopupVisible)
                        Positioned(
                          top: 92,
                          right: 0,
                          left: 0,
                          child: FractionallySizedBox(
                            widthFactor: 0.75,
                            child: Material(
                              color: Colors.transparent,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                // width: 220,
                                // padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFFEAECF0),
                                    width: 1.0,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x14000000),
                                      blurRadius: 16,
                                      offset: Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    // Top handle notch
                                    Container(
                                      width: 36,
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEAECF0),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      "Wearable Status",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1D2939),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    // Inner 5-row status card container
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: const Color(0xFFF2F4F7),
                                          width: 1.0,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Padding(
                                            padding:  EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 32,
                                                  height: 32,
                                                  decoration:  BoxDecoration(
                                                    //color: Color(0xFFF4F3FF),
                                                    color: Color(0xFFecf3f9),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Icon(
                                                    Icons.watch_outlined,
                                                    size: 16,
                                                    // color: Color(0xFF4A4EED),
                                                    color: AppColors.updatedcolor,
                                                  ),
                                                ),
                                                // const SizedBox(width: 12),
                                                // const Text(
                                                //   "Connection",
                                                //   style: TextStyle(
                                                //     fontSize: 13,
                                                //     fontWeight: FontWeight.w500,
                                                //     color: Color(0xFF344054),
                                                //   ),
                                                // ),
                                                // const Spacer(),
                                                SizedBox(width: 10,),
                                                Text(
                                                  _connectionState == 3 ? "Connected to $currentDeviceId" : "Connecting",
                                                  style: TextStyle(
                                                      fontSize: 13,
                                                      fontWeight: FontWeight.w500,
                                                      color: Colors.black
                                                    // color: _connectionState == 3
                                                    //     ? const Color(0xFF12B76A)
                                                    //     : const Color(0xFF4A4EED),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (_connectionState == 3) ...[
                                            const Divider(height: 1, thickness: 1, color: Color(0xFFF2F4F7)),
                                            // Row 3: Last Sync
                                            Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    width: 32,
                                                    height: 32,
                                                    decoration: const BoxDecoration(
                                                      //color: Color(0xFFF4F3FF),
                                                      color: Color(0xFFecf3f9),
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: const Icon(
                                                      Icons.timer_outlined,
                                                      size: 16,
                                                      //color: Color(0xFF4A4EED),
                                                      color: AppColors.updatedcolor,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  // const Text(
                                                  //   "Last Sync",
                                                  //   style: TextStyle(
                                                  //     fontSize: 13,
                                                  //     fontWeight: FontWeight.w500,
                                                  //     color: Color(0xFF344054),
                                                  //   ),
                                                  // ),
                                                  // const Spacer(),
                                                  // Text(
                                                  //   _isSyncing ? "..." : (lastSyncedTime.isNotEmpty ? lastSyncedTime : "Just now"),
                                                  //   style: const TextStyle(
                                                  //     fontSize: 13,
                                                  //     fontWeight: FontWeight.w500,
                                                  //     color: Colors.black
                                                  //     //color: Color(0xFF667085),
                                                  //   ),
                                                  // ),
                                                  Expanded(
                                                    child: Text(
                                                      "Last Synced On ${_isSyncing ? "..." : (lastSyncedTime.isNotEmpty ? lastSyncedTime : "Just now")}",
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                        fontWeight: FontWeight.w500,
                                                        color: Colors.black,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const Divider(height: 1, thickness: 1, color: Color(0xFFF2F4F7)),
                                            // Row 4: Battery
                                            Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    width: 32,
                                                    height: 32,
                                                    decoration: const BoxDecoration(
                                                      //color: Color(0xFFF4F3FF),
                                                      color: Color(0xFFecf3f9),
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child:  Icon(
                                                      _watchBatteryPercentage == null ? Icons.battery_0_bar :
                                                      _watchBatteryPercentage! < 10 ? Icons.battery_1_bar :
                                                      _watchBatteryPercentage! < 30 ?  Icons.battery_2_bar :
                                                      _watchBatteryPercentage! < 50 ?  Icons.battery_3_bar :
                                                      _watchBatteryPercentage! < 70 ?  Icons.battery_4_bar:
                                                      _watchBatteryPercentage! < 90 ?  Icons.battery_6_bar:
                                                      _watchBatteryPercentage! < 100 ?  Icons.battery_full:
                                                      Icons.battery_0_bar,
                                                      size: 16,
                                                      //color: Color(0xFF4A4EED),
                                                      color: AppColors.updatedcolor,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  // const Text(
                                                  //   "Battery",
                                                  //   style: TextStyle(
                                                  //     fontSize: 13,
                                                  //     fontWeight: FontWeight.w500,
                                                  //     color: Color(0xFF344054),
                                                  //   ),
                                                  // ),
                                                  // const Spacer(),
                                                  // Text(
                                                  //   _watchBatteryPercentage != null ? "$_watchBatteryPercentage%" : "--%",
                                                  //   style: const TextStyle(
                                                  //     fontSize: 13,
                                                  //     fontWeight: FontWeight.w500,
                                                  //       color: Colors.black
                                                  //     //color: Color(0xFF667085),
                                                  //   ),
                                                  // ),
                                                  Text(
                                                    "Watch Battery is at ${_watchBatteryPercentage != null ? "$_watchBatteryPercentage%" : "--%"}",
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      fontWeight: FontWeight.w500,
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                        ),
                      if (_hasCheckedLaunchState && _isSplashSheetVisible && user_id != "102")
                        // Positioned.fill(
                        //   bottom: 15,
                        //   child: DashboardSplashBottomSheet(
                        //     controller: _splashSheetController,
                        //     initialChildSize: _dashboardSplashShown ? null : 1.0,
                        //     onClose: _collapseSplashSheet,
                        //     recentData: _recentRecordsData,
                        //   ),
                        // ),
                        Positioned.fill(
                          child: DashboardSplashBottomSheet(
                            controller: _splashSheetController,
                            initialChildSize: _dashboardSplashShown ? null : 1.0,
                            onClose: _collapseSplashSheet,
                            recentData: _recentRecordsData,
                              name: name, email: email, profile: profilephoto, noti_count: noti_count

                          ),
                        ),

                    ],
                  ),

                  // bottomNavigationBar: (!kIsWeb && (Platform.isAndroid || Platform.isIOS))
                  //     ? CustomBottomNavBar(controller: _controller)
                  //     : null,
                )
            )
        )
    );
  }
}

/// Shows a confirmation dialog when the user presses the back button.
Future<bool> showExitConfirmationDialog(BuildContext context) async {
  bool exit = false;
  await showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        backgroundColor: AppColors.updatedcolor,
        title: Text(AppText.exitapp, style: Apptextstyle.s15wbcothers.copyWith(color: Colors.white),),
        content: Text(AppText.sure_exit, style: Apptextstyle.s13wbcgrey.copyWith(color: Colors.white,)),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () {
                  Navigator.of(context).pop(); // Dismiss dialog
                },
                child: Container(
                  decoration: BoxDecoration(
                    // color: Colors.white,
                      borderRadius: BorderRadius.circular(5.0),
                      border: Border.all( color: Colors.white)
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                    child: Row(
                      children: [
                        Text(
                            AppText.cancel,
                            style: Apptextstyle.s15wbcW
                        ),
                        SizedBox(width: 5,),
                      ],
                    ),
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  exit = true;
                  SystemNavigator.pop();
                  //Navigator.of(context).pop(); // Dismiss dialog
                },
                child: Container(
                  decoration: BoxDecoration(
                    // color: Colors.red,
                    gradient: AppColors.button,
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.fromLTRB(25, 4, 20, 4),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,// 👈 THIS is required
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Center(
                            child: Text(
                              AppText.exit,
                              style: Apptextstyle.s15wbcW,
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(Icons.logout,color: Colors.white,)

                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          )
        ],
      );
    },
  );
  return exit;
}