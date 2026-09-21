import 'dart:async';
import 'dart:convert';
import '../web_app/platform_utils_io.dart';
import 'package:azpire_new/Cling%20Connections/clingchannelHandler.dart';
import 'package:azpire_new/Cling%20Connections/health_connect_service.dart';
import 'package:azpire_new/Cling%20Connections/hive_model.dart';
import 'package:azpire_new/cling_ble_service.dart';
import 'package:azpire_new/root/root.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:hive/hive.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:azpire_new/Controller/AdminController.dart';



class SyncService {
  static Timer? _periodicSyncTimer; // 2-minute periodic sync timer
  static DateTime? _lastSyncTime;
  static const Duration periodicSyncDuration = Duration(minutes: 2);

  final SyncManager _syncManager = SyncManager();

  final Function(String) updateMessage;
  final Function(Map<String, dynamic>) onDailyDataReceived;
  final VoidCallback onSyncComplete;
  final bool shouldSync;

  static const platform = MethodChannel('cling_sdk');
// 🤖 Android
  static const MethodChannel _androidChannel = MethodChannel('cling/methods');

  StreamSubscription? _minuteSub;
  StreamSubscription? _dailySub;
  static const _minuteChannel = EventChannel('cling/minute_data');
  static const _dailyChannel = EventChannel('cling/daily_total');
  final VoidCallback onDashboardRefresh;
  final Function(bool)? onSyncStateChanged;

  SyncService({
    required this.updateMessage,
    required this.onDailyDataReceived,
    required this.onSyncComplete,
    required this.shouldSync,
    required this.onDashboardRefresh,
    this.onSyncStateChanged,
  });

  final HiveDailySyncRepository _dailyRepository = HiveDailySyncRepository();

  // 🔹 ENTRY POINT
  void startSync() async {
    if (!shouldSync) return;

    final clingHandler = ClingChannelHandler();

    // ---------------- DAILY DATA ----------------
    clingHandler.onDailyData = (data) async {
      updateMessage("📥 Received daily data");

      onDailyDataReceived(data);

      await _processDailyData(data);

      // 🔗 Mirror to Health Connect (Android compliance) - NON-BLOCKING
      _syncToHealthConnectBackground(data);

      onDashboardRefresh();
    };

    // ---------------- MINUTE DATA ----------------
    clingHandler.onMinuteData = (List<dynamic> list) async {
      if (list.isEmpty) return;

      await _syncManager.processIncomingBatch(list, _apiUploaderWrapper);

      // 🔗 Mirror bulk data to Health Connect - NON-BLOCKING
      final newItemsList = list.map((e) => Map<String, dynamic>.from(e)).toList();
      _syncBulkToHealthConnectBackground(newItemsList);
    };

    // 🔥 Trigger immediate sync ONLY if never synced or >2 mins (120s) since last sync
    final now = DateTime.now();
    final bool shouldTriggerImmediate = _lastSyncTime == null ||
        now.difference(_lastSyncTime!).inSeconds >= 120;

    if (shouldTriggerImmediate) {
      print("🚀 Initializing sync (last sync: ${_lastSyncTime != null ? '${now.difference(_lastSyncTime!).inSeconds}s ago' : 'never'})");
      _lastSyncTime = now;
      await syncDeviceData();
    } else {
      print("⏳ Skipping immediate sync; last sync was only ${now.difference(_lastSyncTime!).inSeconds}s ago. Standing 2-min timer active.");
    }
    _startTwoMinuteTimerOnce();
  }

  // 🔹 NON-BLOCKING Sync to Health Connect
  void _syncToHealthConnectBackground(Map<String, dynamic> data) async {
    try {
      final toggles = await _fetchToggles();
      await HealthConnectService().syncToHealthConnect(data, toggles: toggles);
    } catch (e) {
      print("⚠️ Health Connect Background Sync Error: $e");
    }
  }

  // 🔹 NON-BLOCKING Bulk Sync to Health Connect
  void _syncBulkToHealthConnectBackground(
      List<Map<String, dynamic>> rawList) async {
    try {
      final toggles = await _fetchToggles();
      await HealthConnectService()
          .syncBulkToHealthConnect(rawList, toggles: toggles);
    } catch (e) {
      print("⚠️ Health Connect Background Bulk Sync Error: $e");
    }
  }

  // Helper to fetch toggles for Health Connect sync logic
  Future<Map<String, bool>?> _fetchToggles() async {
    try {
      final result = await AdminController().fetchAllToggles();
      if (result != null && result.data.isNotEmpty) {
        Map<String, bool> toggles = {};
        for (final toggle in result.data) {
          toggles[toggle.tableType] = toggle.toggleStatus.toUpperCase() == "ON";
        }
        return toggles;
      }
    } catch (e) {
      print("Error fetching toggles for sync: $e");
    }
    return null;
  }

  Future<void> syncDeviceData() async {
    try {
      onSyncStateChanged?.call(true);

      // 🔁 Retry any pending Daily Data records stored in Hive
      await retryPendingDailyData();

      if (isIOS) {
        print("🍎 iOS → syncDeviceData()");
        await platform.invokeMethod('syncDeviceData');
      } else if (isAndroid) {
        print("🤖 Android → loadDeviceData()");
        await ClingBleService.syncdata();
      }
    } on PlatformException catch (e) {
      print("Failed to sync data: ${e.message}");
      onSyncStateChanged?.call(false);
    }
  }

  Future<bool> _apiUploaderWrapper(List<Map<String, dynamic>> dataList) async {
    final success = await sendBulkMinuteDataToApi(dataList);
    if (success) {
      _lastSyncTime = DateTime.now();
      onSyncComplete();
      onDashboardRefresh();
    }
    return success;
  }

  Future<void> flushPendingDataAndRefresh() async {
    print("🚀 Flushing any pending data from Hive and refreshing dashboard");
    await _syncManager.uploadPendingBatches(_apiUploaderWrapper);
    onDashboardRefresh();
  }

  // 🔹 START 2-MIN TIMER (ONLY ONCE)
  void _startTwoMinuteTimerOnce() {
    if (_periodicSyncTimer != null && _periodicSyncTimer!.isActive) return;

    print("⏱️ Started standing 2-minute periodic sync timer");

    _periodicSyncTimer = Timer.periodic(periodicSyncDuration, (timer) async {
      print("⏰ 2-minute periodic sync timer triggered");
      _lastSyncTime = DateTime.now();
      await syncDeviceData();
      await _syncManager.uploadPendingBatches(_apiUploaderWrapper);
    });
  }

  Future<void> _processDailyData(Map<String, dynamic> data) async {
    int heartRate = (data['heartRate'] ?? 0).toInt();
    int totalSteps = (data['totalSteps'] ?? 0).toInt();
    int systolicBP = (data['iBPHigh'] ?? 0).toInt();
    int diastolicBP = (data['iBPLow'] ?? 0).toInt();
    int totalSleep = (data['totalSleep'] ?? 0).toInt();
    int totalspo2 = (data['spo2'] ?? 0).toInt();
    int midSleep = (data['mid_sleep'] ?? 0).toInt();
    String midSleepTime = (data['mid_sleep_time'] ?? "").toString();

    String dateNow = DateFormat('yyyy-MM-dd').format(DateTime.now());
    String dateTime = DateFormat('yyyy-MM-dd hh:mm:ss a').format(DateTime.now());
    String key = dateNow;

    Map<String, dynamic> dailyMap = {
      "heartRate": heartRate,
      "totalSteps": totalSteps,
      "systolicBP": systolicBP,
      "diastolicBP": diastolicBP,
      "totalSleep": totalSleep,
      "midSleep": midSleep,
      "midSleepTime": midSleepTime,
      "totalspo2": totalspo2,
      "datetime": dateTime,
      "datetime_now": dateNow,
    };

    // 1. SAVE to Hive BEFORE API call
    await _dailyRepository.saveDailyDataRecord(key, dailyMap);

    // 2. Call Daily Data API
    bool success = await _sendHeartRateToAPI(
      heartRate: heartRate,
      totalSteps: totalSteps,
      systolicBP: systolicBP,
      diastolicBP: diastolicBP,
      totalSleep: totalSleep,
      midSleep: midSleep,
      midSleepTime: midSleepTime,
      totalspo2: totalspo2,
      customDate: dateTime,
      customDateNow: dateNow,
    );

    // 3. Delete from Hive ONLY after API SUCCESS
    if (success) {
      print("✅ Daily Data API success. Removing record [$key] from Hive.");
      _lastSyncTime = DateTime.now();
      await _dailyRepository.deleteDailyDataRecord(key);
      onSyncComplete();
      onDashboardRefresh();
    } else {
      print("❌ Daily Data API failed. Retaining record [$key] in Hive for retry.");
    }
  }

  Future<void> retryPendingDailyData() async {
    try {
      final pendingMap = await _dailyRepository.getPendingDailyRecords();
      if (pendingMap.isEmpty) {
        print("📭 No pending Daily Data in Hive.");
        return;
      }

      print("📤 Retrying ${pendingMap.length} pending Daily Data records from Hive...");
      for (var entry in pendingMap.entries) {
        final key = entry.key;
        final data = entry.value.data;

        bool success = await _sendHeartRateToAPI(
          heartRate: (data['heartRate'] ?? 0).toInt(),
          totalSteps: (data['totalSteps'] ?? 0).toInt(),
          systolicBP: (data['systolicBP'] ?? 0).toInt(),
          diastolicBP: (data['diastolicBP'] ?? 0).toInt(),
          totalSleep: (data['totalSleep'] ?? 0).toInt(),
          midSleep: (data['midSleep'] ?? 0).toInt(),
          midSleepTime: (data['midSleepTime'] ?? "").toString(),
          totalspo2: (data['totalspo2'] ?? 0).toInt(),
          customDate: data['datetime']?.toString(),
          customDateNow: data['datetime_now']?.toString(),
        );

        if (success) {
          print("✅ Retry SUCCESS for Daily Data record [$key]. Removing from Hive.");
          await _dailyRepository.deleteDailyDataRecord(key);
          onSyncComplete();
          onDashboardRefresh();
        } else {
          print("❌ Retry FAILED for Daily Data record [$key]. Keeping in Hive.");
        }
      }
    } catch (e) {
      print("⚠️ Error retrying pending Daily Data: $e");
    }
  }

  // 🔹 DAILY DATA API
  Future<bool> _sendHeartRateToAPI({
    required int heartRate,
    required int totalSteps,
    required int systolicBP,
    required int diastolicBP,
    required int totalSleep,
    required int totalspo2,
    int midSleep = 0,
    String midSleepTime = "",
    String? customDate,
    String? customDateNow,
  }) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";

    print("heart_Rate:$heartRate");
    print("total_Steps:$totalSteps");
    print("systolic_BP:$systolicBP");
    print("diastolic_BP:$diastolicBP");
    print("total_Sleep:$totalSleep");
    print("mid_Sleep:$midSleep");
    print("mid_Sleep_Time:$midSleepTime");
    print("total_spo2:$totalspo2");
    print("Userid:$user_id");

    final url = Uri.parse("$root/health_variable/add");

    print("Daily_URL:$url");

    try {
      print("daily");
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "heart_rate": heartRate,
          "user_id": user_id,
          "datetime": customDate ?? DateFormat('yyyy-MM-dd hh:mm:ss a').format(DateTime.now()),
          "blood_pressure_systolic": systolicBP,
          "blood_pressure_diastolic": diastolicBP,
          "no_of_steps": totalSteps,
          "sleep": totalSleep,
          "mid_sleep": midSleep,
          "mid_sleep_time": midSleepTime,
          "oxygen": totalspo2,
          "weight": 50,
          "datetime_now": customDateNow ?? DateFormat('yyyy-MM-dd').format(DateTime.now()),
        }),
      );

      print("daily1");
      print("Total_data:$response");

      print("Status Code: ${response.statusCode}");
      print("Raw Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("DailyData API response: ${response.body}");
        return true;
      } else {
        print(
            "❌ DailyData Error ${response.statusCode}: ${response.body} :${response.statusCode}");
        return false;
      }
    } catch (e) {
      print("Error sending DailyData: $e");
      return false;
    }
  }

  // 🔹 BULK MINUTE API (UNCHANGED)
  Future<bool> sendBulkMinuteDataToApi(
      List<Map<String, dynamic>> dataList) async {
    print("sendBulkMinuteDataToApi");

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    String deviceId = prefs.getString('DeviceId') ?? "";
    print("Stored DeviceId: $deviceId");

    final url = Uri.parse('$root/minute_health_variable/add');
    print("minuteurl:$url");

    try {
      print("minutedata123456");
      print("userid: $user_id");
      print("data: $dataList");


      // final response = await http.post(
      //   url,
      //   headers: {"Content-Type": "application/json"},
      //   body: jsonEncode({"user_id": user_id, "data": dataList}),
      // );
      final response = await http
          .post(
            url,
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "user_id": user_id,
              "data": dataList,
              "device_id":deviceId
            }),
          )
          .timeout(Duration(minutes: 5));
      print("Minute data API response: ${response.body}");
      //print("Minute_data: $response");
      if (response.statusCode == 200 || response.statusCode == 201) {
        print("Minute_Data_list:${response.body}");
        final jsonResponse = jsonDecode(response.body);
        return jsonResponse['status'] == "SUCCESS";
      } else {
        print("❌ MinuteData Error ${response.statusCode}: ${response.body}");
        return false; // ✅ FIX
      }
    } catch (e) {
      print("Error sending minute data: $e");
      return false;
    }
  }

  void dispose() {
    _minuteSub?.cancel();
    _dailySub?.cancel();
    print("🧹 SyncService instance disposed (standing 2-min sync timer preserved)");
  }
}

// -----------------------------------------------------------------------------
// NEW SYNC MANAGEMENT CLASSES
// -----------------------------------------------------------------------------

class HiveSyncRepository {
  static const String boxName = 'minute_data_box';

  // Future<void> saveBatch(List<Map<String, dynamic>> dataList) async {
  //   final box = await Hive.openBox<MinuteData>(boxName);
  //
  //   // Save items with their timestamp as the key to prevent duplicates
  //   for (var data in dataList) {
  //     if (data['timestamp'] != null) {
  //       final String key = data['timestamp'].toString();
  //       await box.put(key, MinuteData(data: data));
  //     }
  //   }
  //
  //   print("✅ Stored ${dataList.length} minute records in Hive. Total pending in Hive: ${box.length}");
  //
  // }

  Future<void> saveBatch(List<Map<String, dynamic>> dataList) async {
    final box = await Hive.openBox<MinuteData>(boxName);

    int storedCount = 0;

    for (var data in dataList) {
      if (data['timestamp'] != null) {
        final String key = data['timestamp'].toString();

        await box.put(
          key,
          MinuteData(data: data),
        );

        storedCount++;

        print("✅ Stored minute data record");
        print("🔑 Key: $key");

        data.forEach((dataKey, value) {
          print("   $dataKey: $value");
        });

        print("--------------------------------");
      }
    }

    print("📦 Stored minute records in this batch: $storedCount");
    print("📦 Total pending minute records: ${box.length}");
  }

  Future<Map<String, MinuteData>> getPendingBatches() async {
    final box = await Hive.openBox<MinuteData>(boxName);
    final Map<String, MinuteData> pending = {};
    for (var key in box.keys) {
      final value = box.get(key);
      if (value != null) {
        pending[key.toString()] = value;
      }
    }
    return pending;
  }

  Future<void> deleteBatch(List<String> keys) async {
    final box = await Hive.openBox<MinuteData>(boxName);
    await box.deleteAll(keys);
    print("🧹 Cleared ${keys.length} synced records from Hive.");
  }

  Future<void> clear() async {
    final box = await Hive.openBox<MinuteData>(boxName);
    await box.clear();
  }
}

class SyncManager {
  final HiveSyncRepository _repository = HiveSyncRepository();
  bool _isSyncInProgress = false;
  bool _hasPendingUploadRequest = false;

  Future<void> storeBatch(List<dynamic> rawData) async {
    final List<Map<String, dynamic>> newItems = 
        rawData.map((e) => Map<String, dynamic>.from(e)).toList();
    await _repository.saveBatch(newItems);
  }

  Future<void> uploadPendingBatches(
      Future<bool> Function(List<Map<String, dynamic>>) apiUploader) async {
    
    if (_isSyncInProgress) {
      print("⏳ Sync already in progress, queuing next pass.");
      _hasPendingUploadRequest = true;
      return;
    }

    _isSyncInProgress = true;

    try {
      while (true) {
        _hasPendingUploadRequest = false;
        final pendingData = await _repository.getPendingBatches();
        
        if (pendingData.isEmpty) {
          print("📭 No pending minute data available in Hive.");
          break;
        }

        print("📤 Attempting to upload ${pendingData.length} pending minute records to API...");
        
        final List<Map<String, dynamic>> allDataToUpload = 
            pendingData.values.map((e) => e.data).toList();
            
        final success = await apiUploader(allDataToUpload);

        if (success) {
          print("✅ Sync success. Removing uploaded records from Hive.");
          await _repository.deleteBatch(pendingData.keys.toList());
        } else {
          print("❌ Sync failed. Records remain in Hive. Will retry next cycle.");
          break;
        }
      }
    } catch (e) {
      print("❌ Error during uploadPendingBatches: $e");
    } finally {
      _isSyncInProgress = false;
      if (_hasPendingUploadRequest) {
        _hasPendingUploadRequest = false;
        uploadPendingBatches(apiUploader);
      }
    }
  }

  Future<void> processIncomingBatch(
      List<dynamic> rawData, 
      Future<bool> Function(List<Map<String, dynamic>>) apiUploader) async {
    // 1. Immediately store the batch locally
    await storeBatch(rawData);
    
    // 2. Try to upload all pending batches
    await uploadPendingBatches(apiUploader);
  }
}

class HiveDailySyncRepository {
  static const String boxName = 'daily_data_box';

  //   final box = await Hive.openBox<DailyData>(boxName);
  //   await box.put(key, DailyData(data: data));
  //   print("✅ Stored daily data record in Hive [$key]. Total pending daily records: ${box.length}");
  // }

  Future<void> saveDailyDataRecord(
      String key, Map<String, dynamic> data) async {
    final box = await Hive.openBox<DailyData>(boxName);

    await box.put(key, DailyData(data: data));

    print("✅ Stored daily data record");
    print("🔑 Key: $key");

    data.forEach((dataKey, value) {
      print("   $dataKey: $value");
    });

    print(
      "📦 Total pending daily records: ${box.length}",
    );
  }

  Future<Map<String, DailyData>> getPendingDailyRecords() async {
    final box = await Hive.openBox<DailyData>(boxName);
    final Map<String, DailyData> pending = {};
    for (var key in box.keys) {
      final value = box.get(key);
      if (value != null) {
        pending[key.toString()] = value;
      }
    }
    return pending;
  }

  Future<void> deleteDailyDataRecord(String key) async {
    final box = await Hive.openBox<DailyData>(boxName);
    await box.delete(key);
    print("🧹 Cleared daily data record [$key] from Hive.");
  }
}

