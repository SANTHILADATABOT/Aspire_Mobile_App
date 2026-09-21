import '../web_app/platform_utils_io.dart';
import 'package:health/health.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HealthConnectService {
  static final HealthConnectService _instance = HealthConnectService._internal();
  factory HealthConnectService() => _instance;
  HealthConnectService._internal();

  final Health _health = Health();

  bool _isRequestingPermissions = false;

  /// Request HealthKit authorization ONLY ONCE on first app launch
  Future<bool> requestFirstTimeAuthorizationIfNeeded() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      bool hasAsked = prefs.getBool('hasAskedHealthKitPermission') ?? false;

      if (!hasAsked) {
        await prefs.setBool('hasAskedHealthKitPermission', true);
        print("📋 Prompting HealthKit permissions for first time launch...");
        return await promptAuthorization();
      } else {
        print("ℹ️ HealthKit permission prompt already requested previously, skipping popup.");
        return false;
      }
    } catch (e) {
      print("❌ Error in requestFirstTimeAuthorizationIfNeeded: $e");
      return false;
    }
  }

  /// Explicitly prompt for user authorization (to be called manually or during onboarding)
  Future<bool> promptAuthorization({List<HealthDataType>? customTypes}) async {
    if (_isRequestingPermissions) return false;

    final typesToRequest = customTypes ?? [
      HealthDataType.STEPS,
      HealthDataType.HEART_RATE,
      HealthDataType.BLOOD_PRESSURE_SYSTOLIC,
      HealthDataType.BLOOD_PRESSURE_DIASTOLIC,
      HealthDataType.BLOOD_OXYGEN,
    ];

    try {
      _isRequestingPermissions = true;

      bool granted = await _health.requestAuthorization(
        typesToRequest,
        permissions: typesToRequest.map((e) => HealthDataAccess.WRITE).toList(),
      );

      return granted;
    } catch (e) {
      print("❌ Error requesting health permissions: $e");
      return false;
    } finally {
      _isRequestingPermissions = false;
    }
  }

  /// Core method to mirror Cling data into Health Connect with toggle respect.
  /// Runs completely silently in background without triggering UI popups.
  Future<void> syncToHealthConnect(Map<String, dynamic> data, {Map<String, bool>? toggles}) async {
    if (isAndroid) return;

    // Use default 'true' if toggles are not provided
    final bool showBP = toggles?['BloodPressure'] ?? true;
    final bool showHR = toggles?['HeartRate'] ?? true;
    final bool showSteps = toggles?['Steps'] ?? true;
    final bool showSpo2 = toggles?['Spo2'] ?? true;

    try {
      final List<HealthDataType> activeTypes = [];
      if (showHR) activeTypes.add(HealthDataType.HEART_RATE);
      if (showSteps) activeTypes.add(HealthDataType.STEPS);
      if (showBP) {
        activeTypes.add(HealthDataType.BLOOD_PRESSURE_SYSTOLIC);
        activeTypes.add(HealthDataType.BLOOD_PRESSURE_DIASTOLIC);
      }
      if (showSpo2) activeTypes.add(HealthDataType.BLOOD_OXYGEN);

      if (activeTypes.isEmpty) return;

      await _writeData(data, showHR: showHR, showSteps: showSteps, showBP: showBP, showSpo2: showSpo2);

      print("✅ Successfully mirrored enabled data to Health Connect");
    } catch (e) {
      print("❌ Health Connect Sync Error: $e");
    }
  }

  /// Write health data fields
  Future<void> _writeData(
    Map<String, dynamic> data, {
    required bool showHR,
    required bool showSteps,
    required bool showBP,
    required bool showSpo2,
  }) async {
    final now = DateTime.now();
    final startTime = now.subtract(const Duration(seconds: 1)); 

    if (showHR && data.containsKey('heartRate') && data['heartRate'] > 0) {
      await _health.writeHealthData(
        value: data['heartRate'].toDouble(),
        type: HealthDataType.HEART_RATE,
        startTime: startTime,
        endTime: now,
      );
    }

    if (showSteps && data.containsKey('totalSteps') && data['totalSteps'] > 0) {
      await _health.writeHealthData(
        value: data['totalSteps'].toDouble(),
        type: HealthDataType.STEPS,
        startTime: startTime,
        endTime: now,
      );
    }

    if (showBP && data.containsKey('iBPHigh') && data['iBPHigh'] > 0) {
      await _health.writeHealthData(
        value: data['iBPHigh'].toDouble(),
        type: HealthDataType.BLOOD_PRESSURE_SYSTOLIC,
        startTime: startTime,
        endTime: now,
      );
    }

    if (showBP && data.containsKey('iBPLow') && data['iBPLow'] > 0) {
      await _health.writeHealthData(
        value: data['iBPLow'].toDouble(),
        type: HealthDataType.BLOOD_PRESSURE_DIASTOLIC,
        startTime: startTime,
        endTime: now,
      );
    }

    if (showSpo2 && data.containsKey('spo2') && data['spo2'] > 0) {
      await _health.writeHealthData(
        value: data['spo2'].toDouble(),
        type: HealthDataType.BLOOD_OXYGEN,
        startTime: startTime,
        endTime: now,
      );
    }
  }

  /// Bulk sync with toggle respect.
  /// Runs completely silently in background without triggering UI popups.
  Future<void> syncBulkToHealthConnect(List<Map<String, dynamic>> rawList, {Map<String, bool>? toggles}) async {
    if (isAndroid || rawList.isEmpty) return;

    final bool showBP = toggles?['BloodPressure'] ?? true;
    final bool showHR = toggles?['HeartRate'] ?? true;
    final bool showSteps = toggles?['Steps'] ?? true;
    final bool showSpo2 = toggles?['Spo2'] ?? true;

    final List<HealthDataType> activeTypes = [];
    if (showHR) activeTypes.add(HealthDataType.HEART_RATE);
    if (showSteps) activeTypes.add(HealthDataType.STEPS);
    if (showBP) {
      activeTypes.add(HealthDataType.BLOOD_PRESSURE_SYSTOLIC);
      activeTypes.add(HealthDataType.BLOOD_PRESSURE_DIASTOLIC);
    }
    if (showSpo2) activeTypes.add(HealthDataType.BLOOD_OXYGEN);

    if (activeTypes.isEmpty) return;

    for (var data in rawList) {
      await _writeData(data, showHR: showHR, showSteps: showSteps, showBP: showBP, showSpo2: showSpo2);
    }
    print("✅ Successfully mirrored bulk data (${rawList.length} items) to Health Connect");
  }
}


