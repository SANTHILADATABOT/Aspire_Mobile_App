import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';

class ClingBleService {
  static const _methodChannel = MethodChannel('cling/methods');
  // iOS uses a separate channel registered in AppDelegate.swift
  static const _iosMethodChannel = MethodChannel('cling_sdk');
  static const _scanChannel = EventChannel('cling/scan');
  static const _minuteChannel = EventChannel('cling/minute_data');
  static const _dailyChannel = EventChannel('cling/daily_total');
  static const _syncStatusChannel = EventChannel('cling/sync_status');
  static const _pairChannel = EventChannel('cling/pair_status');

  static Stream<List<Map<String, dynamic>>> scanResults() {
    return _scanChannel.receiveBroadcastStream().map((event) {
      return (event as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    });
  }

  static Stream<Map<String, dynamic>> minuteDataStream() {
    return _minuteChannel.receiveBroadcastStream().map((event) {
      return Map<String, dynamic>.from(event);
    });
  }

  // ---------------- Android / Daily Total Data ----------------
  static Stream<Map<String, dynamic>> dailyDataStream() {
    if (!Platform.isAndroid) return const Stream.empty();

    return _dailyChannel.receiveBroadcastStream().map((event) {
      // Android sends formatted string like "Key: Value\nKey2: Value2"
      if (event is String) {
        final map = <String, dynamic>{};
        final lines = event.split('\n');
        for (var line in lines) {
          final parts = line.split(':');
          if (parts.length >= 2) {
            final key = parts[0].trim();
            final value = parts.sublist(1).join(':').trim();
            map[key] = value;
          }
        }
        return map;
      } else if (event is Map) {
        return Map<String, dynamic>.from(event);
      } else {
        return {};
      }
    });
  }

  // ---------------- Android / Sync Status ----------------
  static Stream<Map<String, dynamic>> syncStatusStream() {
    if (!Platform.isAndroid) return const Stream.empty();

    return _syncStatusChannel.receiveBroadcastStream().map((event) {
      // Android sends JSON string like '{"status":"SYNC_COMPLETED"}'
      if (event is String) {
        try {
          return Map<String, dynamic>.from(jsonDecode(event));
        } catch (e) {
          print('⚠️ Error parsing sync status string: $e');
          return {};
        }
      } else if (event is Map) {
        return Map<String, dynamic>.from(event);
      } else {
        return {};
      }
    });
  }

  static Future<void> startScan() async {
    await _methodChannel.invokeMethod('startScan');
  }

  static Future<void> connectToDevice(String name) async {
    print("📡 connectToDevice() called with name: $name");
    await _methodChannel.invokeMethod('connect', {"name": name});
  }

  static Future<void> autoReconnect(String clingId) async {
    print("🔄 autoReconnect() called with clingId: $clingId");
    if (Platform.isAndroid) {
      try {
        await _methodChannel.invokeMethod('autoReconnect', {"clingId": clingId});
      } catch (e) {
        print("❌ autoReconnect error: $e");
      }
    }
  }

  static Future<dynamic> registerDeviceByQr({required String scanCode}) async {
    print("[CLING_QR] Calling native registerDeviceByQr with raw scanCode");
    if (Platform.isAndroid) {
      return await _methodChannel.invokeMethod('registerDeviceByQr', {
        "scanCode": scanCode,
      });
    } else if (Platform.isIOS) {
      return await _iosMethodChannel.invokeMethod('registerDeviceByQr', {
        "scanCode": scanCode,
      });
    }
  }

  static Future<void> connectQrDevice({
    required String qrPayload,
    required String deviceId,
  }) async {
    print("📡 connectQrDevice() called with payload: $qrPayload, deviceId: $deviceId");
    if (Platform.isAndroid) {
      await _methodChannel.invokeMethod('connectQrDevice', {
        "qrPayload": qrPayload,
        "deviceId": deviceId,
      });
    } else if (Platform.isIOS) {
      await _iosMethodChannel.invokeMethod('registerQrDevice', {
        "qrPayload": qrPayload,
        "deviceID": deviceId,
      });
    }
  }

  static Future<void> deregisterDevice() async {
    await _methodChannel.invokeMethod('deregister');
  }

  static Future<void> syncdata() async {
    await _methodChannel.invokeMethod('loadDeviceData');
  }

  static Future<void> stopScan() async {
    if (Platform.isAndroid) {
      await _methodChannel.invokeMethod('stopScan');
    }
  }

  static Future<void> clearNativeCache() async {
    if (Platform.isAndroid) {
      await _methodChannel.invokeMethod('clearNativeCache');
    } else if (Platform.isIOS) {
      // Routes to AppDelegate.clearNativeCache() on iOS:
      // stops scan + disconnects + updateBondUid(0) + removeAllFoundDevice()
      await _iosMethodChannel.invokeMethod('clearNativeCache');
    }
  }

  // Add this method to check bond status
  static Future<Map<String, dynamic>> checkBondStatus() async {
    try {
      if (Platform.isAndroid) {
        final result =
        await _methodChannel.invokeMethod<Map>('checkBonded');

        return {
          'isBonded': result?['isBonded'] ?? false,
          'clingId': result?['clingId'] ?? '',
        };
      } else if (Platform.isIOS) {
        final result =
        await _iosMethodChannel.invokeMethod<Map>('checkBonded');

        return {
          'isBonded': result?['isBonded'] ?? false,
          'clingId': result?['clingId'] ?? '',
        };
      }
    } catch (e) {
      print('❌ Bond check failed: $e');
      return {'isBonded': false, 'clingId': ''};
    }
    return {'isBonded': false, 'clingId': ''};
  }

  static Future<void> connectByClingId(String id) async {
    await _methodChannel.invokeMethod('connectByClingId', {"clingId": id});
  }

// ---------------- Android / Pair Status ----------------
  static Stream<String> pairStatusStream() {
    if (!Platform.isAndroid) return const Stream.empty();

    return _pairChannel.receiveBroadcastStream().map((event) {
      return event.toString(); // clingId
    });
  }

  static Future<int> getConnectionState() async {
    try {
      if (Platform.isAndroid) {
        final result =
            await _methodChannel.invokeMethod<dynamic>('getConnectionState');
        if (result is Map) {
          final state = result['state'];
          if (state is int) return state;
          if (state != null) return int.tryParse(state.toString()) ?? 0;
        }
        return 0;
      } else if (Platform.isIOS) {
        final result =
            await _iosMethodChannel.invokeMethod<dynamic>('getConnectionState');
        if (result is Map) {
          final state = result['state'];
          if (state is int) return state;
          if (state != null) return int.tryParse(state.toString()) ?? 0;
        }
        return 0;
      }
    } catch (e) {
      print('❌ getConnectionState error: $e');
    }
    return 0;
  }

  static Future<bool> isDeviceConnected() async {
    final state = await getConnectionState();
    return state == 3;
  }

  static Future<int?> getWatchBattery() async {
    try {
      if (Platform.isAndroid) {
        final battery = await _methodChannel.invokeMethod('getWatchBattery');
        if (battery != null) return int.tryParse(battery.toString());
      } else if (Platform.isIOS) {
        final battery = await _iosMethodChannel.invokeMethod('getWatchBattery');
        if (battery != null) return int.tryParse(battery.toString());
      }
    } catch (e) {
      print('❌ Error fetching watch battery: $e');
    }
    return null;
  }

  // ================== SMART ALARM ==================

  static Future<void> addAlarm({
    required int hour,
    required int minute,
    required String name,
    required int weekday,
    required bool repeatDaily,
    required bool enable,
  }) async {
    if (Platform.isAndroid) {
      await _methodChannel.invokeMethod('addAlarm', {
        'hour': hour,
        'minute': minute,
        'name': name,
        'weekday': weekday,
        'repeatDaily': repeatDaily,
        'enable': enable,
      });
    } else if (Platform.isIOS) {
      await _iosMethodChannel.invokeMethod('addAlarm', {
        'hour': hour,
        'minute': minute,
        'name': name,
        'weekday': weekday,
        'repeatDaily': repeatDaily,
        'enable': enable,
      });
    }
  }

  static Future<void> removeAlarm({
    required int hour,
    required int minute,
    required String name,
    required int weekday,
    required bool repeatDaily,
  }) async {
    if (Platform.isAndroid) {
      await _methodChannel.invokeMethod('removeAlarm', {
        'hour': hour,
        'minute': minute,
        'name': name,
        'weekday': weekday,
        'repeatDaily': repeatDaily,
      });
    } else if (Platform.isIOS) {
      await _iosMethodChannel.invokeMethod('removeAlarm', {
        'hour': hour,
        'minute': minute,
        'name': name,
        'weekday': weekday,
        'repeatDaily': repeatDaily,
      });
    }
  }

  static Future<void> clearAllAlarms() async {
    if (Platform.isAndroid) {
      await _methodChannel.invokeMethod('clearAllAlarms');
    } else if (Platform.isIOS) {
      await _iosMethodChannel.invokeMethod('clearAllAlarms');
    }
  }

  static Future<void> saveAlarmsToNative(String alarmsJson) async {
    if (Platform.isAndroid) {
      await _methodChannel.invokeMethod('saveAlarmsToNative', {
        'alarmsJson': alarmsJson,
      });
    } else if (Platform.isIOS) {
      await _iosMethodChannel.invokeMethod('saveAlarmsToNative', {
        'alarmsJson': alarmsJson,
      });
    }
  }

  static Future<String> loadAlarmsFromNative() async {
    if (Platform.isAndroid) {
      final result = await _methodChannel.invokeMethod<String>('loadAlarmsFromNative');
      return result ?? '[]';
    } else if (Platform.isIOS) {
      final result = await _iosMethodChannel.invokeMethod<String>('loadAlarmsFromNative');
      return result ?? '[]';
    }
    return '[]';
  }

  static Future<void> saveMedsAlarmsToNative(String alarmsJson) async {
    if (Platform.isAndroid) {
      await _methodChannel.invokeMethod('saveMedsAlarmsToNative', {
        'alarmsJson': alarmsJson,
      });
    } else if (Platform.isIOS) {
      await _iosMethodChannel.invokeMethod('saveMedsAlarmsToNative', {
        'alarmsJson': alarmsJson,
      });
    }
  }

  static Future<String> loadMedsAlarmsFromNative() async {
    if (Platform.isAndroid) {
      final result = await _methodChannel.invokeMethod<String>('loadMedsAlarmsFromNative');
      return result ?? '[]';
    } else if (Platform.isIOS) {
      final result = await _iosMethodChannel.invokeMethod<String>('loadMedsAlarmsFromNative');
      return result ?? '[]';
    }
    return '[]';
  }

  static Future<void> deleteMedsReminder({
    required int hour,
    required int minute,
  }) async {
    try {
      final jsonStr = await loadMedsAlarmsFromNative();
      List<dynamic> list = jsonDecode(jsonStr);

      list.removeWhere((alarm) =>
      alarm['hour'] == hour &&
          alarm['minute'] == minute);

      await saveMedsAlarmsToNative(jsonEncode(list));

      print("Medication reminder deleted from watch");
    } catch (e) {
      print("Error deleting medication reminder: $e");
    }
  }
  static Future<Map<String, dynamic>> calibrateBloodPressure(
      int systolic, int diastolic) async {
    try {
      if (Platform.isAndroid) {
        final result =
        await _methodChannel.invokeMethod<Map>('calibrateBloodPressure', {
          'systolic': systolic,
          'diastolic': diastolic,
        });
        return Map<String, dynamic>.from(result ?? {});
      } else if (Platform.isIOS) {
        final result = await _iosMethodChannel
            .invokeMethod<Map>('calibrateBloodPressure', {
          'systolic': systolic,
          'diastolic': diastolic,
        });
        return Map<String, dynamic>.from(result ?? {});
      }
      return {
        'success': false,
        'errorCode': 'UNSUPPORTED_PLATFORM',
        'message': 'Platform not supported'
      };
    } catch (e) {
      print('❌ BP Calibration failed: $e');
      return {
        'success': false,
        'errorCode': 'EXCEPTION',
        'message': e.toString()
      };
    }
  }
  // static Future<void> deleteMedsReminder({
  //   required String alarmGroupId,
  // }) async {
  //   try {
  //     final jsonStr = await loadMedsAlarmsFromNative();
  //
  //     List<dynamic> list = jsonDecode(jsonStr);
  //
  //     list.removeWhere(
  //           (alarm) => alarm["alarmGroupId"] == alarmGroupId,
  //     );
  //
  //     await saveMedsAlarmsToNative(jsonEncode(list));
  //
  //     print("Medication reminder deleted from watch");
  //   } catch (e) {
  //     print("Error deleting medication reminder: $e");
  //   }
  // }




}
