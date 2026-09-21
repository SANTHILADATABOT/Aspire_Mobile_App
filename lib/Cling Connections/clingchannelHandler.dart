
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../web_app/platform_utils_io.dart';

class ClingChannelHandler {
  static final ClingChannelHandler _instance =
  ClingChannelHandler._internal();

  factory ClingChannelHandler() => _instance;

  ClingChannelHandler._internal();

  // iOS
  static const platform = MethodChannel('cling_sdk');

  // Android
  static const _minuteChannel = EventChannel('cling/minute_data');
  //static const _dailyChannel = EventChannel('cling/daily_total');
  //static const _dailyChannel = MethodChannel('cling/daily_total');
  //static const MethodChannel _dailyChannel = MethodChannel('cling/daily_total');
  static const  _dailyChannel = EventChannel('cling/daily_total');

  int lastKnownConnectionState = 0;

  StreamSubscription? _minuteSub;
  StreamSubscription? _dailySub;

  Function(Map<String, dynamic>)? onDailyData;
  Function(List<Map<String, dynamic>>)? onMinuteData;
  Function(int)? onConnectionStateChanged;
  Function(Map<String, dynamic>)? onSyncProgress;

  // =================================================
  // INIT (handles BOTH platforms automatically)
  // =================================================
  void initialize() {
    if (isIOS) {
      _setupIOS();
    }

    if (isAndroid) {
      _setupAndroid();
    }
  }


  // =================================================
  // iOS → MethodChannel
  // =================================================
  void _setupIOS() {
    platform.setMethodCallHandler((call) async {
      print("📡 iOS Method: ${call.method}");

      if (call.method == "onDeviceConnecting") {
        lastKnownConnectionState = 1;
        onConnectionStateChanged?.call(1);
      }
      if (call.method == "onDeviceConnected") {
        lastKnownConnectionState = 3;
        onConnectionStateChanged?.call(3);
      }
      if (call.method == "bluetoothOff" || call.method == "onDeviceDisconnected") {
        lastKnownConnectionState = 0;
        onConnectionStateChanged?.call(0);
      }

      if (call.method == "onDailyTotalReceived") {
        final data = Map<String, dynamic>.from(call.arguments);
        onDailyData?.call(data);
      }

      if (call.method == "onSyncProgress") {
        final data = Map<String, dynamic>.from(call.arguments);
        print("📥 Flutter MethodChannel received onSyncProgress: $data");
        onSyncProgress?.call(data);
      }

      // if (call.method == "onSyncDataReceived") {
      //   final args = call.arguments;
      //
      //   List<Map<String, dynamic>> list = [];
      //
      //   if (args is Map) {
      //     list.add(Map<String, dynamic>.from(args));
      //   } else if (args is List) {
      //     list = args.map((e) => Map<String, dynamic>.from(e)).toList();
      //   }
      //
      //   onMinuteData?.call(list);
      // }
      if (call.method == "onSyncDataReceived") {
        final args = call.arguments;

        List<Map<String, dynamic>> list = [];

        if (args is Map) {
          list.add(Map<String, dynamic>.from(args));
        } else if (args is List) {
          list = args.map((e) => Map<String, dynamic>.from(e)).toList();
        }

        // ✅ Convert timestamp to local formattedIST
        for (final data in list) {
          if (data['timestamp'] != null) {
            final int ts = data['timestamp'];

            final utcTime = DateTime.fromMillisecondsSinceEpoch(
              ts * 1000,
              isUtc: true,
            );

            final localTime = utcTime.toLocal();

            data['formattedIST'] =
                DateFormat('yyyy-MM-dd HH:mm:ss').format(localTime);

            print("========== MINUTE DATA ==========");
            print("Raw Timestamp   : $ts");
            print("formattedIST    : ${data['formattedIST']}");
            print("UTC Time        : $utcTime");
            print("Local Time      : $localTime");
            print("Timezone Name   : ${localTime.timeZoneName}");
            print("Timezone Offset : ${localTime.timeZoneOffset}");
            print("=================================");
          }
        }

        onMinuteData?.call(list);
      }
    });
  }

  // =================================================
  // Android → EventChannel
  // =================================================
  void _setupAndroid() {
    print("📡 Android channels attached");

    const androidMethods = MethodChannel('cling/methods');
    androidMethods.setMethodCallHandler((call) async {
      print("📡 Android Method: ${call.method}");
      if (call.method == "onDeviceConnecting") {
        lastKnownConnectionState = 1;
        onConnectionStateChanged?.call(1);
      }
      if (call.method == "onDeviceConnected") {
        lastKnownConnectionState = 3;
        onConnectionStateChanged?.call(3);
      }
      if (call.method == "bluetoothOff" || call.method == "onDeviceDisconnected") {
        lastKnownConnectionState = 0;
        onConnectionStateChanged?.call(0);
      }
      if (call.method == "onSyncProgress") {
        final data = Map<String, dynamic>.from(call.arguments);
        print("📥 ANDROID Flutter MethodChannel received onSyncProgress: $data");
        onSyncProgress?.call(data);
      }
    });

    _minuteSub =
        _minuteChannel.receiveBroadcastStream().listen((event) {

          // final ts = event['formattedIST'];
          //
          // print('Raw Timestamp : $ts');
          //
          // final utc = DateTime.fromMillisecondsSinceEpoch(
          //   ts * 1000,
          //   isUtc: true,
          // );
          //
          // final local = utc.toLocal();
          //
          // print('UTC Time      : $utc');
          // print('Local Time    : $local');
          // print('Timezone Name : ${DateTime.now().timeZoneName}');
          // print('Timezone Offset : ${DateTime.now().timeZoneOffset}');




          print("📥 MINUTE_EVENT: $event");
          print("📥 EVENT TYPE: ${event.runtimeType}");

          if (event is! Map) {
            print("❌ Event is NOT a Map. Ignored.");
            return;
          }
          final data = Map<String, dynamic>.from(event);
          print("🟢 PARSED MINUTE DATA:");
          data.forEach((key, value) {
            print("🔹$key = $value (${value.runtimeType})");
          });

          print("✅ Total fields received: ${data.length}");

          //++final data = Map<String, dynamic>.from(event);

          final int ts = data['timestamp'];

          final localTime = DateTime.fromMillisecondsSinceEpoch(
            ts * 1000,
            isUtc: true,
          ).toLocal();

          final local = localTime.toLocal();

          data['formattedIST'] =
              DateFormat('yyyy-MM-dd HH:mm:ss').format(localTime);

          print("formattedIST: ${data['formattedIST']}");
          print('UTC Time      : $localTime');
          print('Local Time    : $local');
          print('Timezone Name : ${DateTime.now().timeZoneName}');
          print('Timezone Offset : ${DateTime.now().timeZoneOffset}');
          // Forward to callback
          onMinuteData?.call([data]); // SAME AS iOS
        });

    _dailySub = _dailyChannel
        .receiveBroadcastStream()
        .listen((event) {

      print("🟢 ANDROID DAILY DATA :");
      print(event);
      if (event is! Map) return;

      final data = Map<String, dynamic>.from(event);
      onDailyData?.call(data);
    });
  }


  void dispose() {
    _minuteSub?.cancel();
    _dailySub?.cancel();
    print("🧹 ClingChannelHandler disposed and subscriptions cancelled");
  }
}
