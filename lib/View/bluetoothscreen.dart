import 'dart:async';
import 'package:azpire_new/Controller/pairedevice_controller.dart';
import 'package:azpire_new/View/Dashboard_screen.dart';
import 'package:azpire_new/cling_ble_service.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/utils/apptext.dart';
import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:azpire_new/local_storage/dashboard_launch_state_service.dart';
import '../web_app/platform_utils_io.dart';
import 'syncing data screen.dart';
import 'package:oktoast/oktoast.dart';
import 'package:flutter/foundation.dart'; // for kIsWeb
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';


class BluetoothPair extends StatefulWidget {

  @override
  _BluetoothPairState createState() => _BluetoothPairState();
}

class _BluetoothPairState extends State<BluetoothPair>  with WidgetsBindingObserver {
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  List<dynamic> _devices = [];
  String? _registeredDevice;
  String? _pairingDevice;
  Map<String, String> _pairingStatus = {}; // Map to store pairing status
  StreamSubscription? _scanSub;
  StreamSubscription? _pairSub;
  StreamSubscription? _minuteSub;
  StreamSubscription? _syncSub;
  bool _hasNavigated = false;
  bool isLoading = false;
  bool _isDialogOpen = false;
  late final MethodChannel platform;
  Timer? _btStateTimer;
  bool _lastBtState = true;
  bool _isScanning = false;
  var user_id1;

  // QR Scanning State
  MobileScannerController? _qrController;
  bool _isProcessingQr = false;
  bool _cameraPermissionGranted = true;
  bool _isTorchOn = false;

  @override
  void initState() {
    super.initState();
    _listenForuserid();
    if (kIsWeb) {
      print("Running on Web - Bluetooth logic skipped");
      return;
    }


    if (isAndroid) {
      platform = const MethodChannel('cling/methods');

    } else if (isIOS) {
      platform = const MethodChannel('cling_sdk');
    }
    _hasNavigated = false;
    platform.setMethodCallHandler(_methodCallHandler);
    _listenForPairEvents();
    _checkBluetoothOnEntry();
    _startBluetoothMonitoring();
    WidgetsBinding.instance.addObserver(this);

    if (!kIsWeb) {
      _qrController = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
        facing: CameraFacing.back,
        torchEnabled: false,
      );
      _checkCameraPermission();
    }

    _scanSub?.cancel();
    if (isAndroid) {
      _scanSub = ClingBleService.scanResults().listen((results) {

        final devices = results.map((d) {
          return {
            "name": d['name'].toString(),
            "mac": d['mac'].toString(),
          };
        }).toList();
        print("📱 Final Devices List: $devices");

        setState(() {
          _devices = devices;
          _isScanning = false;
        });
      });
    }

  }



  void _startBluetoothMonitoring() {

    if (kIsWeb) return;


    _btStateTimer?.cancel();

    _btStateTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final isOn = await platform.invokeMethod("isBluetoothOn");

      // 🔴 Bluetooth turned OFF
      if (_lastBtState == true && isOn == false) {
        await ClingBleService.stopScan();

        if (mounted) {
          setState(() {
            _devices.clear();
          });
        }

        _showBluetoothPopup();
      }

      // 🟢 Bluetooth turned ON
      if (_lastBtState == false && isOn == true) {

        // ✅ CLOSE POPUP
        if (_isDialogOpen && mounted) {
          Navigator.of(context, rootNavigator: true).pop();
          _isDialogOpen = false;
        }

        // ✅ Start scanning again
        await Future.delayed(const Duration(milliseconds: 300));
        //_startScanning();
        _startScanning(showLoader: false);
      }

      _lastBtState = isOn;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _onReturnFromSettings();
    }
  }

  Future<void> _onReturnFromSettings() async {
    // On iOS the CBCentralManager state is asynchronous.
    // Give it a moment to settle before querying.
    if (isIOS) {
      await Future.delayed(const Duration(milliseconds: 600));
    }

    final isOn = await platform.invokeMethod("isBluetoothOn");

    if (isOn == true) {
      // Sync state tracker so the periodic timer doesn't get confused.
      _lastBtState = true;

      // Dismiss the popup if it is showing.
      if (_isDialogOpen && mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        _isDialogOpen = false;
      }

      // Start scanning here in case the native bluetoothOn event was fired
      // while the app was in the background and was never received by Flutter.
      await Future.delayed(const Duration(milliseconds: 300));
      //_startScanning();
      _startScanning(showLoader: false);
    } else {
      _lastBtState = false;
      _showBluetoothPopup();
    }
  }

  Future<void> _checkBluetoothOnEntry() async {

    if (kIsWeb) return;

    try {
      if (isIOS) {
        await Future.delayed(const Duration(milliseconds: 800));
      }

      final isOn = await platform.invokeMethod("isBluetoothOn");

      _lastBtState = isOn; // 👈 track initial state

      if (isOn == false) {
        _showBluetoothPopup();
      } else {
        //_startScanning();
        _startScanning(showLoader: false);
      }
    } catch (e) {
      print("BT check error: $e");
    }
  }

  void _showBluetoothPopup() {

    if (kIsWeb) return;

    if (!mounted) return;
    if (_isDialogOpen) return;

    _isDialogOpen = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text("Turn on Bluetooth"),
          content: const Text(
              "Bluetooth is required to scan for and connect to nearby devices. Please enable Bluetooth to continue"
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            Center(
              child: TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  _isDialogOpen = false;
                  await _openBluetoothSettings();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.others,
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                  child: const Text(
                    "OK",
                    style: Apptextstyle.s15wbcW,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ).then((_) {
      // ✅ Ensures state resets even if dialog dismissed unexpectedly
      _isDialogOpen = false;
    });
  }

  Future<void> _openBluetoothSettings() async {
    if (kIsWeb) return;
    if (isAndroid) {
      try {
        await const MethodChannel('cling/methods')
            .invokeMethod("openBluetoothSettings");
      } catch (e) {
        print("Error opening Bluetooth: $e");
      }
    } else if (isIOS) {
      try {
        await platform.invokeMethod("openBluetoothSettings");
      } catch (e) {
        print("Error opening Bluetooth settings: $e");
      }
    }
  }
  Future<void> _listenForuserid() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    print("user_id:$user_id");
    if (!mounted) return;
    setState(() {
      user_id1 = prefs.getString('user_id') ?? "";
    });
  }


  Future<void> _listenForPairEvents() async {
    print("print9");
    if (isAndroid) return;
    print("print10");

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    print("user_id:$user_id");

    _pairSub = ClingBleService.pairStatusStream().listen((connectedId) {

      if (!mounted) return;

      final deviceName = _pairingDevice ?? connectedId;


      setState(() {
        user_id1 = prefs.getString('user_id') ?? "";

        _pairingStatus[deviceName] = AppText.paired; // ✅ correct key
        _registeredDevice = deviceName;
      });

      // show paired UI briefly
      Future.delayed(const Duration(milliseconds: 800), () {
        if (!mounted) return;

        setState(() {
          isLoading = false;
          _pairingDevice = null;
        });

        _navigateToSyncScreen();
      });
    });

  }


  void onDeviceConnected() async {
    try {
      await platform.invokeMethod("setDeviceConfig");
      print("Device config updated successfully.");
    } catch (e) {
      print("Error setting device config: $e");
    }
  }

  Future<void> _methodCallHandler(MethodCall call) async {
    // if (call.method == "onDevicesDiscovered") {
    //   setState(() {
    //     _devices = List<String>.from(call.arguments);
    //     _isScanning = false;
    //   });
    // }

    if (call.method == "onDevicesDiscovered") {
      setState(() {
        _devices = List<String>.from(call.arguments);
      });

      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;

        setState(() {
          _isScanning = false;
        });
      });
    }

    else if (call.method == "bluetoothOff") {

      if (isAndroid) {
        await ClingBleService.stopScan();
      }
      if (mounted) {
        setState(() {
          _devices.clear();
        });
      }
      _showBluetoothPopup();
    } else if (call.method == "bluetoothOn") {
      if (_isDialogOpen && mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        _isDialogOpen = false;
      }
      await Future.delayed(const Duration(milliseconds: 200));
      //_startScanning();
      _startScanning(showLoader: false);
    }
  }

  Future<void>  _startScanning({bool showLoader = true}) async {

    if (kIsWeb) {
      print("Web does not support Cling BLE scanning");
      return;
    }

    //  if (showLoader) {
    //    setState(() {
    //   _isScanning = true;
    //   _devices.clear();
    //     });
    // }

    if (showLoader) {
      print("A Before setState");

      setState(() {
        _isScanning = true;
        // _devices.clear();
      });

      print("B After setState: $_isScanning");
    }


    if (isAndroid) {



      final isOn = await platform.invokeMethod("isBluetoothOn");

      if (isOn == false) {
        _showBluetoothPopup();
        return;
      }


      await ClingBleService.stopScan(); // 🔥 IMPORTANT
      await Future.delayed(Duration(milliseconds: 300));


      try {
        await ClingBleService.startScan();
      } on PlatformException catch (e) {
        if (e.code == "NO_PERMISSION") {
          _scaffoldMessengerKey.currentState?.showSnackBar(
            SnackBar(content: Text("Bluetooth/Location permission is required to scan.")),
          );
        } else if (e.code == "LOCATION_DISABLED") {
          _scaffoldMessengerKey.currentState?.showSnackBar(
            SnackBar(content: Text("Please turn on your phone's Location (GPS) to find nearby devices.")),
          );
        }
      }

      // setState(() {
      //   _isScanning = false;
      // });
    }
    else if (isIOS) {

      // iOS scan
      try {
        await platform.invokeMethod('startScanning');
        print("C After invokeMethod");
      } on PlatformException catch (e) {
        print("Failed to start scanning: ${e.message}");
      }

    } else {
      print("Scanning not supported on this platform");
    }
  }

  Future<void> _registerDevice(String deviceID) async {
    print("print1");

    if (isAndroid) {
      try {
        setState(() {
          _pairingDevice = deviceID;
          _pairingStatus[deviceID] = "Pairing...";
          isLoading = true;
        });

        final prefs = await SharedPreferences.getInstance();
        var user_id = prefs.getString('user_id') ?? "";


        final response = await pairDevice(user_id, deviceID);



        if (response == null) {
          throw Exception("No response from API");
        }

        int statusCode = response['statusCode'] ?? 0;
        String status = response['status'] ?? "";
        String message = response['message'] ?? "";
        String apiDeviceId =
        (response['device_id'] ?? "").toString().trim();

        // ✅ ADDED (user_id from API)
        String apiUserId =
        (response['user_id'] ?? "").toString().trim();

        print("HTTP: $statusCode | API: $status | Msg: $message");
        print("Local Device: $deviceID | API Device: $apiDeviceId");

        // ❌ FAILED (HTTP fail OR API fail OR Device mismatch)
        if (statusCode != 200 ||
            status != "SUCCESS" ||
            apiDeviceId != deviceID.trim()) {
          showCustomToast(message);

          setState(() {
            _pairingStatus[deviceID] = AppText.failed;
            _pairingDevice = null;
            isLoading = false;
          });

          return;
        }

        await prefs.setString('DeviceId', deviceID);
        print("DEVICE_ID (Android): $deviceID");

        showCustomToast(message);
        await DashboardLaunchStateService.setSplashShown(false);

        setState(() {
          _pairingStatus[deviceID] = AppText.paired;
        });

        await ClingBleService.connectToDevice(deviceID);
        print("Android_Deviceid:$deviceID");

        await Future.delayed(const Duration(seconds: 2));

        _registeredDevice = deviceID;

        if (!_hasNavigated && mounted) {
          _hasNavigated = true;
          _navigateToSyncScreen();
        }

        if (mounted) {
          setState(() {
            _pairingDevice = null;
            isLoading = false;
          });
        }

      } catch (e) {
        print("Error: $e");

        setState(() {
          _pairingStatus[deviceID] = AppText.failed;
          _pairingDevice = null;
          isLoading = false;
        });

        showCustomToast("Something went wrong");
      }
    }

    else if (isIOS) {
      try {
        setState(() {
          _pairingDevice = deviceID;
          _pairingStatus[deviceID] = "Pairing...";
          isLoading = true;
        });

        print("Ble_DeviceId:$deviceID");

        final prefs = await SharedPreferences.getInstance();
        var user_id = prefs.getString('user_id') ?? "";
        await prefs.setString('DeviceId', deviceID);

        print("DEVICE_ID (iOS): $deviceID");

        final response = await pairDevice(user_id, deviceID);

        if (response == null) {
          throw Exception("No response from API");
        }

        int statusCode = response['statusCode'] ?? 0;
        String status = response['status'] ?? "";
        String message = response['message'] ?? "";
        String apiDeviceId =
        (response['device_id'] ?? "").toString().trim();
        if (statusCode != 200 ||
            status != "SUCCESS" ||
            apiDeviceId != deviceID.trim()) {

          showCustomToast(message);

          setState(() {
            _pairingStatus[deviceID] = AppText.failed;
            _pairingDevice = null;
            isLoading = false;
          });

          return;
        }
        print("iOS → calling registerDevice (handles both new and already-paired devices correctly)");
        await platform.invokeMethod('registerDevice', {
          "deviceID": deviceID
        });

        await Future.delayed(const Duration(seconds: 2));
        // ✅ SUCCESS CASE UI UPDATE
        showCustomToast(message);
        await DashboardLaunchStateService.setSplashShown(false);

        setState(() {
          _pairingStatus[deviceID] = AppText.paired;
          _registeredDevice = deviceID;
          _pairingDevice = null;
          isLoading = false;
        });

        // 🚀 NAVIGATE ONLY AFTER SUCCESS
        if (!_hasNavigated && mounted) {
          _hasNavigated = true;
          await Future.delayed(const Duration(milliseconds: 800));
          _navigateToSyncScreen();
        }

      } catch (e) {
        print("iOS Error: $e");

        setState(() {
          _pairingStatus[deviceID] = AppText.failed;
          _pairingDevice = null;
          isLoading = false;
        });

        showCustomToast("Something went wrong");
      }
    }

  }

  void _navigateToSyncScreen() {
    if (_registeredDevice != null) {
      print("print12");
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (context) => SyncDataScreen(deviceID: _registeredDevice!,)));
    }
  }

  void _navigateToSkip() {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => DashboardScreen(deviceID: '')));
  }

  @override
  void dispose() {
    _scanSub?.cancel();
    _pairSub?.cancel();
    _minuteSub?.cancel();
    _syncSub?.cancel();
    _btStateTimer?.cancel();
    _qrController?.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _checkCameraPermission() async {
    if (kIsWeb) return;
    final status = await Permission.camera.status;
    if (mounted) {
      setState(() {
        _cameraPermissionGranted = status.isGranted;
      });
    }
  }

  Future<void> _requestCameraPermission() async {
    final status = await Permission.camera.request();
    if (mounted) {
      setState(() {
        _cameraPermissionGranted = status.isGranted;
      });
    }
    if (status.isPermanentlyDenied) {
      openAppSettings();
    }
  }

  Future<void> _handleQrCodeScanned(BarcodeCapture capture) async {
    if (_isProcessingQr || isLoading || _hasNavigated) return;

    final barcode = capture.barcodes.firstOrNull;
    final rawCode = barcode?.rawValue?.trim();
    if (rawCode == null || rawCode.isEmpty) return;

    setState(() {
      _isProcessingQr = true;
      isLoading = true;
    });

    _qrController?.stop();

    // Debug logging for raw QR string
    print("[QR_DEBUG] Raw QR result:\n$rawCode");

    await _registerQrDevice(rawCode);
  }

  Future<void> _registerQrDevice(String scanCode) async {
    try {
      // Extract device ID and expected BLE name from scanCode
      String extractedId = "";
      try {
        if (scanCode.contains("?c=") || scanCode.contains("&c=")) {
          final uri = Uri.parse(scanCode);
          extractedId = uri.queryParameters['c'] ?? '';
        } else if (scanCode.contains(",")) {
          final parts = scanCode.split(",");
          if (parts.isNotEmpty) extractedId = parts[0];
        }
      } catch (_) {}

      String expectedName = "";
      if (extractedId.length >= 4) {
        final suffix = extractedId.substring(extractedId.length - 4);
        expectedName = "GE $suffix";
      }

      // Pass the raw decoded QR string to native Cling SDK
      await ClingBleService.registerDeviceByQr(scanCode: scanCode);

      // Poll up to 10 seconds for native SDK to register and establish bond
      String bondedClingId = "";
      for (int i = 0; i < 20; i++) {
        await Future.delayed(const Duration(milliseconds: 500));
        try {
          final bondInfo = await ClingBleService.checkBondStatus();
          final bId = (bondInfo['clingId'] ?? '').toString();
          final isBonded = bondInfo['isBonded'] == true;
          if (isBonded && bId.isNotEmpty && bId != 'Cling Watch') {
            bondedClingId = bId;
            break;
          }
        } catch (_) {}
      }

      final targetId = bondedClingId.isNotEmpty
          ? bondedClingId
          : (expectedName.isNotEmpty
              ? expectedName
              : (extractedId.isNotEmpty ? extractedId : 'GE 19FF'));

      showCustomToast("Device registered successfully");

      final prefs = await SharedPreferences.getInstance();
      var userId = prefs.getString('user_id') ?? "";

      await prefs.setString('DeviceId', targetId);
      await DashboardLaunchStateService.setSplashShown(false);

      if (userId.isNotEmpty) {
        try {
          await pairDevice(userId, targetId);
        } catch (e) {
          print("pairDevice API background error: $e");
        }
      }

      _registeredDevice = targetId;

      if (!_hasNavigated && mounted) {
        _hasNavigated = true;
        _navigateToSyncScreen();
      }

      if (mounted) {
        setState(() {
          isLoading = false;
          _isProcessingQr = false;
        });
      }
    } on PlatformException catch (e) {
      print("[CLING_QR] QR Registration Error: $e");
      String errorMsg = "Invalid or unsupported Cling QR code";
      if (e.code == "INVALID_CLING_QR" && e.message != null && e.message!.isNotEmpty) {
        errorMsg = e.message!;
      }
      showCustomToast(errorMsg);

      if (mounted) {
        setState(() {
          isLoading = false;
          _isProcessingQr = false;
        });
      }
      _qrController?.start();
    } catch (e) {
      print("[CLING_QR] QR General Error: $e");
      showCustomToast("Unable to register watch. Please try again.");

      if (mounted) {
        setState(() {
          isLoading = false;
          _isProcessingQr = false;
        });
      }
      _qrController?.start();
    }
  }


  @override
  Widget build(BuildContext context) {
    print("BUILD _isScanning=$_isScanning");
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _scaffoldMessengerKey,
      home: DefaultTabController(
        length: 2,
        child: WillPopScope(
          onWillPop: () async {
            bool shouldExit = await showExitConfirmationDialog(context);
            return shouldExit;
          },
          child: Scaffold(
            backgroundColor: AppColors.updatedcolor,
            appBar: AppBar(
              centerTitle: true,
              title: Text(AppText.SDK_headings,
                  style: Apptextstyle.s18wbap.copyWith(color: AppColors.White)),
              backgroundColor: AppColors.updatedcolor,
              // leading: IconButton(
              //   onPressed: () {
              //     SystemNavigator.pop();
              //   },
              //   icon: const Icon(Icons.arrow_back_ios, color: AppColors.White),
              // ),
              bottom: const TabBar(
                indicatorColor: AppColors.updatedbuttoncolor,
                indicatorWeight: 3,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                labelStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                tabs: [
                  Tab(
                    icon: Icon(Icons.bluetooth),
                    text: "Bluetooth",
                  ),
                  Tab(
                    icon: Icon(Icons.qr_code_scanner),
                    text: "QR Scan",
                  ),
                ],
              ),
            ),
            body: Stack(
              children: [
                TabBarView(
                  children: [
                    _buildBluetoothTab(),
                    _buildQrScanTab(),
                  ],
                ),

                // 🔥 FULL SCREEN CENTER LOADER
                if (isLoading)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        color: Colors.black26,
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.updatedbuttoncolor,
                            strokeWidth: 3,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBluetoothTab() {
    return Column(
      children: [
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => _startScanning(showLoader: true),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              gradient: AppColors.button,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              AppText.scandevice,
              style: Apptextstyle.s16wbcW,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Align(
              alignment: Alignment.centerLeft,
              child:

          Text(AppText.clickonthenamelistedbelow, style: Apptextstyle.s16wbcW,textAlign: TextAlign.left,)),
        ),
        if (user_id1 == "102" && user_id1 != "")
          ElevatedButton(
            onPressed: _navigateToSkip,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.others,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(AppText.demo_mode),
          ),
        const SizedBox(height: 20),
        Expanded(
          child: _isScanning
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.updatedbuttoncolor,
                    strokeWidth: 3,
                  ),
                )
              : _devices.isEmpty
                  ? const Center(
                      child: Text(
                        AppText.nodevices,
                        style: Apptextstyle.s16wbcW,
                      ),
                    )
                  : ListView.builder(
                      itemCount: _devices.length,
                      itemBuilder: (context, index) {
                        String deviceName;
                        String deviceMac = "";

                        final device = _devices[index];

                        if ((!kIsWeb && isAndroid && device is Map<String, String>)) {
                          deviceName = device['name'] ?? "";
                          deviceMac = device['mac'] ?? "";
                        } else if (!kIsWeb && isIOS && device is String) {
                          deviceName = device;
                        } else {
                          deviceName = "";
                        }

                        return Padding(
                          padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.White,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              children: [
                                ListTile(
                                  title: Text(deviceName),
                                  subtitle: Text(
                                    _pairingStatus[deviceName] ?? AppText.readytopair,
                                    style: _pairingStatus[deviceName] == AppText.paired
                                        ? Apptextstyle.s16wncGreen
                                        : _pairingStatus[deviceName] == AppText.failed
                                            ? Apptextstyle.s16wncR
                                            : Apptextstyle.s16wncB,
                                  ),
                                  onTap: isLoading ? null : () => _registerDevice(deviceName),
                                  trailing: Icon(
                                    Icons.bluetooth,
                                    color: _pairingStatus[deviceName] == AppText.paired
                                        ? AppColors.others
                                        : _pairingStatus[deviceName] == AppText.failed
                                            ? AppColors.Red
                                            : AppColors.Grey,
                                  ),
                                ),
                                const Divider(height: 0.5, thickness: 0.5),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
        if (_lastBtState == true) _buildBottomUnpairCard(),
      ],
    );
  }

  Widget _buildQrScanTab() {
    if (kIsWeb) {
      return const Center(
        child: Text("QR scanning is not supported on web", style: Apptextstyle.s16wbcW),
      );
    }

    if (!_cameraPermissionGranted) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.camera_alt_outlined, size: 64, color: AppColors.White),
              const SizedBox(height: 16),
              const Text(
                "Camera Permission Required",
                style: Apptextstyle.s18wbap,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                "Please enable camera permission to scan your watch QR code.",
                style: Apptextstyle.s15wbcW,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _requestCameraPermission,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.updatedbuttoncolor,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text("Grant Permission", style: Apptextstyle.s16wbcW),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        if (_qrController != null)
          MobileScanner(
            controller: _qrController!,
            onDetect: _handleQrCodeScanned,
          ),

        // Scanning Viewfinder Overlay
        Center(
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.updatedbuttoncolor, width: 2.5),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Stack(
              children: [
                // Corner markers
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Colors.white, width: 4),
                        left: BorderSide(color: Colors.white, width: 4),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Colors.white, width: 4),
                        right: BorderSide(color: Colors.white, width: 4),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.white, width: 4),
                        left: BorderSide(color: Colors.white, width: 4),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.white, width: 4),
                        right: BorderSide(color: Colors.white, width: 4),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Guidance & Control Overlay
        Positioned(
          top: 24,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              "Point your camera at the QR code displayed on your watch",
              style: TextStyle(color: Colors.white, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ),
        ),

        // Flashlight & Camera Flip Controls
        Positioned(
          bottom: 30,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () async {
                  await _qrController?.toggleTorch();
                  setState(() {
                    _isTorchOn = !_isTorchOn;
                  });
                },
                icon: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _isTorchOn ? AppColors.updatedbuttoncolor : Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isTorchOn ? Icons.flash_on : Icons.flash_off,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 32),
              IconButton(
                onPressed: () async {
                  await _qrController?.switchCamera();
                },
                icon: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.flip_camera_ios,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomUnpairCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.others, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppText.unpair_notice_title,
                    style: Apptextstyle.s15wbcothers,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              AppText.unpair_notice_subtitle,
              style: Apptextstyle.s13wbcgrey,
            ),
            const SizedBox(height: 8),
            Text(
              AppText.unpair_steps_title,
              style: Apptextstyle.s13wbcgrey.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(AppText.unpair_step_1, style: Apptextstyle.s13wbcgrey),
            const SizedBox(height: 2),
            Text(AppText.unpair_step_2, style: Apptextstyle.s13wbcgrey),
            const SizedBox(height: 2),
            Text(AppText.unpair_step_3, style: Apptextstyle.s13wbcgrey),
            const SizedBox(height: 2),
            Text(AppText.unpair_step_4, style: Apptextstyle.s13wbcgrey),
            const SizedBox(height: 12),
            Center(
              child: ElevatedButton.icon(
                onPressed: _openBluetoothSettings,
                icon: const Icon(Icons.settings_bluetooth, color: Colors.white, size: 18),
                label: const Text(
                  AppText.open_bt_settings,
                  style: Apptextstyle.s15wbcW,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.others,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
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
        backgroundColor: Colors.white,
        title: Text(AppText.exitapp, style: Apptextstyle.s15wbcothers,),
        content: Text(AppText.sure_exit, style: Apptextstyle.s13wbcgrey,),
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
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(5.0),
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
                        Icon(Icons.logout,color: Colors.white,)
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
                    color: Colors.red,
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
                          const Icon(
                            Icons.arrow_right_alt_sharp,
                            color: Colors.white,
                          ),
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

void showCustomToast(String msg) {
  showToast(
    msg,
    duration: Duration(seconds: 2),
    position: kIsWeb ? ToastPosition.top : ToastPosition.bottom,
    backgroundColor: Colors.black,
    radius: 8.0,
    textPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
    textStyle: TextStyle(
      fontSize: 16.0,
      color: Colors.white,
    ),
    textAlign: TextAlign.center,
    animationCurve: kIsWeb ? Curves.easeInOut : Curves.easeIn,
    animationDuration: const Duration(milliseconds: 400),
    animationBuilder: kIsWeb ? _slideFromRight : null,
  );
}

Widget _slideFromRight(
    BuildContext context,
    Widget child,
    AnimationController controller,
    double percent,
    ) {
  return SlideTransition(
    position: Tween<Offset>(
      begin: Offset(1.2, 0.0), // far right
      end: Offset(-1.2, 0.0),  // f // Slide to original position
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Curves.easeInOut,
    )),
    child: child,
  );
}
