
//old code

import  Flutter
import UIKit
import FirebaseCore
import BackgroundTasks
import ObjectiveC

@main
@objc class AppDelegate: FlutterAppDelegate {

let bleModel = ClingBLEModel.sharedInstance()
var methodChannel: FlutterMethodChannel?
var isConnecting = false
var pendingRegistrationDeviceID: String? = nil
var minuteDatasList: [ClingMinuteData] = []
var latestMidSleepSeconds: Int = 0
var latestMidSleepTime: String = ""
override func application(
_ application: UIApplication,
didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
) -> Bool {

// Register Cling SDK
self.registClingSDK()

    
// Abdd Bluetooth data observers
self.addObservers()

// Configure Firebase
FirebaseApp.configure()



if let controller = window?.rootViewController as? FlutterViewController {
methodChannel = FlutterMethodChannel(name: "cling_sdk", binaryMessenger: controller.binaryMessenger)
methodChannel?.setMethodCallHandler { [weak self] (call, result) in
self?.handleMethodCall(call, result: result)
}
}


// Start device discovery after a delay
DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
print("Start discovering Cling devices")
self.bleModel?.setClingDeviceStyle(.GE)
self.bleModel?.startDiscoveryDevice()
ClingBLEModel.reloadDeviceData()
    
self.activeLastDevice()
}

// Set up push notifications
UNUserNotificationCenter.current().delegate = self
let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
UNUserNotificationCenter.current().requestAuthorization(options: authOptions) { _, _ in }
application.registerForRemoteNotifications()

// Register background tasks for iOS 13+
if #available(iOS 13.0, *) {
BGTaskScheduler.shared.register(
forTaskWithIdentifier: "com.example.app.refresh",
using: nil
) { task in
self.handleAppRefresh(task: task as! BGAppRefreshTask)
}
scheduleAppRefresh()
}

GeneratedPluginRegistrant.register(with: self)
return super.application(application, didFinishLaunchingWithOptions: launchOptions)
}

// MARK: - Flutter Method Channel Handler
private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
switch call.method {
case "startScanning":
self.startScanning()
result(nil)
case "stopScanning":
self.stopScanning()
result(nil)
//case "registerDevice":
//if let args = call.arguments as? [String: Any],
//let deviceID = args["deviceID"] as? String {
//print("Device ID received from Flutter: \(deviceID)")
//
//// Extract the last 4 characters of the device ID
//let trimmedDeviceID = String(deviceID.suffix(4))
//
//print("Registering device: \(trimmedDeviceID)")
////self.actionRegisterDevice(deviceID: trimmedDeviceID)
//    if let lastDeviceID = UserDefaults.standard.string(forKey: "clingid"),
//       lastDeviceID == trimmedDeviceID {
//
//        print("Device already registered → connecting instead")
//        self.connectDevice(deviceID: trimmedDeviceID)
//
//    } else {
//        print("New device → registering")
//        self.actionRegisterDevice(deviceID: trimmedDeviceID)
//    }
//result(nil)
//} else {
//result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
//}
    
case "registerDevice":
if let args = call.arguments as? [String: Any],
let deviceID = args["deviceID"] as? String {
print("Device ID received from Flutter: \(deviceID)")

// Extract the last 4 characters of the device ID
let trimmedDeviceID = String(deviceID.suffix(4))

print("Registering device: \(trimmedDeviceID)")

// Get stored device ID and trim to last 4 chars
var storedDeviceID = UserDefaults.standard.string(forKey: "clingid") ?? ""
if storedDeviceID.count > 4 {
    storedDeviceID = String(storedDeviceID.suffix(4))
}

// ALWAYS call connectDevice for already paired devices (don't re-register)
// This prevents the device from being deregistered
if !storedDeviceID.isEmpty && storedDeviceID == trimmedDeviceID {
    print("Device already registered → connecting instead (NO re-registration)")
    self.connectDevice(deviceID: trimmedDeviceID)
} else {
    print("New device or no stored device → registering for first time")
    self.actionRegisterDevice(deviceID: trimmedDeviceID)
}
result(nil)
} else {
result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
}

case "checkBonded":
    let isConnected = ClingBLEModel.isDConnected()
    let clingid = UserDefaults.standard.string(forKey: "clingid") ?? ""
    result([
        "isBonded": isConnected,
        "clingId": clingid,
        "isConnected": isConnected
    ])

case "registerDeviceByQr", "registerQrDevice":
if let args = call.arguments as? [String: Any] {
    let rawScanCode = (args["scanCode"] as? String) ?? (args["qrPayload"] as? String) ?? ""
    var deviceID = (args["deviceID"] as? String) ?? ""
    print("[CLING_QR] Raw scan code received in iOS: \(rawScanCode)")

    var formattedCode = rawScanCode
    var extractedClingId = ""
    if rawScanCode.contains("hicling.com") || rawScanCode.contains("?c=") || rawScanCode.contains("&c=") || rawScanCode.hasPrefix("http") {
        if let components = URLComponents(string: rawScanCode) {
            let c = components.queryItems?.first(where: { $0.name == "c" })?.value ?? ""
            let m = components.queryItems?.first(where: { $0.name == "m" })?.value ?? ""
            let v = components.queryItems?.first(where: { $0.name == "v" })?.value ?? ""
            if !c.isEmpty {
                formattedCode = "\(c),\(v),\(m),hicqrcode"
                extractedClingId = c
            }
        }
    } else if rawScanCode.contains(",") {
        let parts = rawScanCode.components(separatedBy: ",")
        if parts.count > 0 && !parts[0].isEmpty {
            extractedClingId = parts[0]
        }
    }

    if deviceID.isEmpty && !extractedClingId.isEmpty {
        deviceID = extractedClingId
    }

    if !formattedCode.isEmpty {
        print("[CLING_QR] Calling registerDevice(byScanCode:userId:complete:) with: \(formattedCode)")
        _ = self.bleModel?.registerDevice(byScanCode: formattedCode, userId: 1001, complete: { (strClingId, strMac, strVersion) in
            print("[CLING_QR] Registration callback: ClingId=\(strClingId ?? ""), Mac=\(strMac ?? ""), Version=\(strVersion ?? "")")
        })
    }

    if !deviceID.isEmpty {
        let trimmedDeviceID = deviceID.count >= 4 ? String(deviceID.suffix(4)) : deviceID
        print("[CLING_QR] Triggering actionRegisterDevice for suffix: \(trimmedDeviceID)")
        self.actionRegisterDevice(deviceID: trimmedDeviceID)
        result(true)
    } else {
        result(FlutterError(code: "INVALID_CLING_QR", message: "This QR code is not a valid Cling device authorization code.", details: nil))
    }
} else {
    result(FlutterError(code: "INVALID_ARGUMENTS", message: "Scan code is missing or empty", details: nil))
}

case "connectDevice":
if let args = call.arguments as? [String: Any],
let deviceID = args["deviceID"] as? String {
self.connectDevice(deviceID: deviceID)
result(nil)
} else {
result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
}
case "syncDeviceData":
self.actionSyncDeviceData()
result(nil)
case "calibrateBloodPressure":
    if let args = call.arguments as? [String: Any],
       let systolic = args["systolic"] as? Int,
       let diastolic = args["diastolic"] as? Int {
        UserDefaults.standard.set(systolic, forKey: "bp_calib_systolic")
        UserDefaults.standard.set(diastolic, forKey: "bp_calib_diastolic")
        UserDefaults.standard.synchronize()
        if ClingBLEModel.isDConnected() && self.bleAvaliable() {
                    ClingBLEModel.sendBPCMessage(UInt8(systolic), lowPressure: UInt8(diastolic))
                    let map: [String: Any] = ["success": true]
                    result(map)
                } else {
                    let map: [String: Any] = [
                        "success": false,
                        "errorCode": "NOT_CONNECTED",
                        "message": "Please connect your watch before calibrating blood pressure."
                    ]
                    result(map)
                }
//        self.actionBloodPressureCalibration()
//        result("BP Calibration Started")
    } else {
        result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid blood pressure values", details: nil))
    }
case "setLastActiveDevice":
if let args = call.arguments as? [String: Any],
let deviceID = args["deviceID"] as? String {
UserDefaults.standard.set(deviceID, forKey: "clingid")
print("Set last active device: \(deviceID)")
result(nil)
} else {
result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments for setLastActiveDevice", details: nil))
}
case "getLastActiveDevice":
    if let lastDeviceID = UserDefaults.standard.string(forKey: "clingid") {
        result(lastDeviceID)
    } else {
        result(nil)
    }
case "deregisterDevice":
    self.actionDeregisterDevice()
    result(nil)
case "setDeviceConfig":
    self.actionSetDeviceConfig()
    result("Device config updated")
case "isBluetoothOn":
    if let share = ClingBLEModel.sharedInstance() {
        let state = share.getPhoneBLEState()
        result(state == .poweredOn)
    } else {
        result(false)
    }
case "openBluetoothSettings":
    // Try to open the iOS system Bluetooth settings page directly.
    // App-Prefs:root=Bluetooth works on iOS 12+ (physical devices).
    // Falls back to the app's own settings page if the scheme is blocked.
    if let btUrl = URL(string: "App-Prefs:root=Bluetooth"),
       UIApplication.shared.canOpenURL(btUrl) {
        UIApplication.shared.open(btUrl, options: [:], completionHandler: nil)
        result(nil)
    } else if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
        UIApplication.shared.open(settingsUrl, options: [:], completionHandler: nil)
        result(nil)
    } else {
        result(FlutterError(code: "INVALID_URL", message: "Cannot open Bluetooth settings", details: nil))
    }
case "disconnectDevice":
    self.disconnectDevice()
    result(nil)
case "getWatchBattery":
    let model = self.bleModel ?? ClingBLEModel.sharedInstance()
    if let info = model?.getDeviceInfo(), !info.isEmpty {
        if let battery = info["batteryLevel"] as? Int ?? (info["battery_percent"] as? Int) {
            result(battery)
        } else if let batteryStr = info["batteryLevel"] as? String ?? (info["battery_percent"] as? String),
                  let battery = Int(batteryStr) {
            result(battery)
        } else {
            result(nil)
        }
    } else {
        result(nil)
    }
case "getConnectionState":
    let isConnected = ClingBLEModel.isDConnected()
    let state = isConnected ? 3 : (self.isConnecting ? 1 : 0)
    result(["state": state])
case "clearNativeCache":
    self.clearNativeCache()
    result(nil)
case "saveAlarmsToNative":
    if let args = call.arguments as? [String: Any],
       let alarmsJson = args["alarmsJson"] as? String {
        UserDefaults.standard.set(alarmsJson, forKey: "ALARM_LIST")
        UserDefaults.standard.synchronize()
        print("💾 iOS: Alarms saved to native prefs")
        self.resyncSavedAlarms()
        result(nil)
    } else {
        result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments for saveAlarmsToNative", details: nil))
    }
case "loadAlarmsFromNative":
    let json = UserDefaults.standard.string(forKey: "ALARM_LIST") ?? "[]"
    print("📂 iOS: Loaded alarms from native prefs")
    result(json)
case "saveMedsAlarmsToNative":
    if let args = call.arguments as? [String: Any],
       let alarmsJson = args["alarmsJson"] as? String {
        UserDefaults.standard.set(alarmsJson, forKey: "MEDS_ALARM_LIST")
        UserDefaults.standard.synchronize()
        print("💾 iOS: Medication alarms saved to native prefs")
        self.resyncSavedMedsAlarms()
        result(nil)
    } else {
        result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments for saveMedsAlarmsToNative", details: nil))
    }
case "loadMedsAlarmsFromNative":
    let json = UserDefaults.standard.string(forKey: "MEDS_ALARM_LIST") ?? "[]"
    print("📂 iOS: Loaded medication alarms from native prefs")
    result(json)
default:
result(FlutterMethodNotImplemented)
}
}


@objc func activeLastDevice() {
if let cid = UserDefaults.standard.string(forKey: "clingid") {
print("Found last connected device: \(cid), attempting to connect...")
connectDevice(deviceID: cid)
} else {
print("No last device found, starting scan...")
startScanning()
}
}
// MARK: - Cling SDK Methods
private func startScanning() {
print("Start scanning...")
self.bleModel?.setClingDeviceStyle(.GE)
self.bleModel?.startDiscoveryDevice()
}

private func stopScanning() {
print("Stop scanning...")
self.bleModel?.stopDiscoveryDevice()
}

private func actionRegisterDevice(deviceID: String) {
    print("Registering device: \(deviceID)")
    guard let bleModel = bleModel else {
        print("BLE model is not available")
        return
    }
    bleModel.setClingDeviceStyle(.GE)
    if bleModel.registerDevice(deviceID, bondUid: 1001, complete: {
        print("Device activation successful")
    }) {
        print("Device registration initiated immediately for \(deviceID)")
        pendingRegistrationDeviceID = nil
    } else {
        print("Device \(deviceID) not yet in cache → starting discovery and waiting for peripheral")
        pendingRegistrationDeviceID = deviceID
        bleModel.startDiscoveryDevice()

        // Start a periodic check timer (up to 10 seconds) to register as soon as peripheral enters SDK cache
        var retryCount = 0
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self = self, let target = self.pendingRegistrationDeviceID, !target.isEmpty else {
                timer.invalidate()
                return
            }
            retryCount += 1
            if self.bleModel?.registerDevice(target, bondUid: 1001, complete: {
                print("Device activation successful via retry timer")
            }) == true {
                print("🎯 Target peripheral \(target) registered successfully on retry \(retryCount)!")
                self.pendingRegistrationDeviceID = nil
                timer.invalidate()
            } else if retryCount >= 10 {
                print("⚠️ Discovery retry timeout reached for \(target)")
                timer.invalidate()
            }
        }
    }
}
    @objc func actionSyncDeviceData() {
    //print("Syncing device data...")
    ClingBLEModel.reloadDeviceData()
    //print("Synced device data successfully.")
    }
    

 

@objc func actionSetDeviceConfig() {
    guard let share = ClingBLEModel.sharedInstance(), bleAvaliable() else { return }
    let cfg = ClingDeviceCfg()
    
    cfg.bFlipWrist = true;
    cfg.bTap = false;
    
    cfg.bHold = true;
    cfg.uint8Hold = 1;
    
    cfg.uint8ScreenOff = 5;
    cfg.uint8HROff = 25;
    cfg.uint8HRDay = 15;
    cfg.uint8HRNight = 30;
    cfg.uint8TempDay = 5;
    cfg.uint8TempNight = 30;
    cfg.bIdleAlert = false;
    cfg.uint8IdleAlert = 30;
    cfg.intIdleHourStart = 8;
    cfg.intIdleHourEnd = 20;
    cfg.uint8SleepSensitivity = 1;
    cfg.intVocSampleRate = 1;
    cfg.intAlcoholSensitivity = 2;
    cfg.bWeekendAlarmDisabled = false;
    

//        cfg.uint8Hold = 3;
    cfg.bTouchEnable = true;
    //Auto Blood Pressure Monitor
    cfg.bBloodP = true;
    //Auto SpO2 Monitor switch
    cfg.bBloodO = true;
//        cfg.bIdleAlert = true;
    share.setDeviceCfg(cfg)
    print("setup device config")
}


    @objc func resyncSavedAlarms() {
        guard let share = ClingBLEModel.sharedInstance(), bleAvaliable() else { return }
        do {
            // Read from UserDefaults
            let jsonStr = UserDefaults.standard.string(forKey: "ALARM_LIST") ?? "[]"
            print("⏰ iOS: Resyncing alarms: \(jsonStr)")
            
            guard let data = jsonStr.data(using: .utf8),
                  let jsonArray = try JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]] else {
                print("❌ iOS: Failed to parse alarm JSON array")
                return
            }
            
            var reminders: [ClingDeviceReminder] = []
            
            for obj in jsonArray {
                guard let isEnable = obj["isEnable"] as? Bool, isEnable else { continue }
                
                let reminder = ClingDeviceReminder()
                reminder.intReminderHour = Int32(obj["hour"] as? Int ?? 0)
                reminder.intReminderMinute = Int32(obj["minute"] as? Int ?? 0)
                reminder.strName = obj["name"] as? String ?? "Alarm"
                
                let flutterWeekday = obj["weekday"] as? Int ?? 127
                let nativeWeekday = convertWeekdayToNative(flutterWeekday: flutterWeekday)
                
                reminder.weekday = CLING_DEVICE_REMINDER_WEEKDAY(rawValue: nativeWeekday) ?? .ALL
                
                reminders.append(reminder)
                print("⏰ iOS: Added reminder \(reminder.intReminderHour):\(reminder.intReminderMinute) weekday=\(reminder.weekday.rawValue)")
            }
            
            share.setDeviceReminderInfo(reminders)
            share.updateDeviceReminderDirectly()
            print("⏰ iOS: Sent \(reminders.count) active reminders to watch.")
        } catch {
            print("❌ iOS: Error in resyncSavedAlarms: \(error)")
        }
    }

    @objc func resyncSavedMedsAlarms() {
        guard let share = ClingBLEModel.sharedInstance(), bleAvaliable() else { return }
        do {
            // Read from UserDefaults
            let jsonStr = UserDefaults.standard.string(forKey: "MEDS_ALARM_LIST") ?? "[]"
            print("💊 iOS: Resyncing meds alarms: \(jsonStr)")
            
            guard let data = jsonStr.data(using: .utf8),
                  let jsonArray = try JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]] else {
                print("❌ iOS: Failed to parse meds alarm JSON array")
                return
            }
            
            var reminders: [ClingPillReminder] = []
            
            for (index, obj) in jsonArray.enumerated() {
                guard let isEnable = obj["isEnable"] as? Bool, isEnable else { continue }
                
                let reminder = ClingPillReminder()
                reminder.iReminderId = Int32(index + 1)
                reminder.iReminderHour = Int32(obj["hour"] as? Int ?? 0)
                reminder.iReminderMinute = Int32(obj["minute"] as? Int ?? 0)
                
                // Get medicine name if available
                var medsName = "Meds"
                if let meds = obj["medicines"] as? [[String: Any]], !meds.isEmpty {
                    medsName = meds[0]["name"] as? String ?? "Meds"
                }
                reminder.strName = medsName
                
                let flutterWeekday = obj["weekday"] as? Int ?? 127
                if flutterWeekday == 0 {
                    print("💊 iOS: Skipping meds reminder because no weekdays are selected.")
                    continue
                }
                let nativeWeekday = convertWeekdayToNative(flutterWeekday: flutterWeekday)
                
                reminder.weekday = CLING_DEVICE_REMINDER_WEEKDAY(rawValue: nativeWeekday) ?? .ALL
                
                reminders.append(reminder)
                print("💊 iOS: Added meds reminder \(reminder.iReminderHour):\(reminder.iReminderMinute) weekday=\(reminder.weekday.rawValue)")
            }
            
            // ClingBLEModel.sendPillReminderArray expects an array sorted by hour and minute
            reminders.sort { (r1, r2) -> Bool in
                if r1.iReminderHour != r2.iReminderHour {
                    return r1.iReminderHour < r2.iReminderHour
                }
                return r1.iReminderMinute < r2.iReminderMinute
            }
            
            // Clear all existing pill reminders on the watch first to ensure clean state
            ClingBLEModel.sendPillReminderArray([])
            
            if !reminders.isEmpty {
                ClingBLEModel.sendPillReminderArray(reminders)
            }
            print("💊 iOS: Sent \(reminders.count) active meds reminders to watch.")
        } catch {
            print("❌ iOS: Error in resyncSavedMedsAlarms: \(error)")
        }
    }


    private func convertWeekdayToNative(flutterWeekday: Int) -> Int {
        if flutterWeekday == 127 { return 127 }
        var nativeWeekday = 0
        if (flutterWeekday & 1) != 0 { nativeWeekday |= 64 }   // Sun (bit 0 -> bit 6)
        if (flutterWeekday & 2) != 0 { nativeWeekday |= 1 }    // Mon (bit 1 -> bit 0)
        if (flutterWeekday & 4) != 0 { nativeWeekday |= 2 }    // Tue (bit 2 -> bit 1)
        if (flutterWeekday & 8) != 0 { nativeWeekday |= 4 }    // Wed (bit 3 -> bit 2)
        if (flutterWeekday & 16) != 0 { nativeWeekday |= 8 }   // Thu (bit 4 -> bit 3)
        if (flutterWeekday & 32) != 0 { nativeWeekday |= 16 }  // Fri (bit 5 -> bit 4)
        if (flutterWeekday & 64) != 0 { nativeWeekday |= 32 }  // Sat (bit 6 -> bit 5)
        return nativeWeekday
    }

    
    private func connectDevice(deviceID: String) {
        if isConnecting {
            print("Already connecting, skipping...")
            return
        }
        isConnecting = true
        
        print("Connecting to device: \(deviceID)")

        // Save device ID to UserDefaults for session persistence
        UserDefaults.standard.set(deviceID, forKey: "clingid")
        UserDefaults.standard.synchronize()

        ClingBLEModel.updateBondUid(1001, clingID: deviceID)

        // 1. Start scanning to re-discover the peripheral
        self.bleModel?.setClingDeviceStyle(.GE)
        self.bleModel?.startDiscoveryDevice()
        print("Started scanning to re-discover device: \(deviceID)")

        // 2. After a longer scan window to ensure device is found
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            print("Attempting tryConnectDevice after scan window...")
            self.bleModel?.stopDiscoveryDevice()
            
            // Small delay after stopping scan
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                ClingBLEModel.sharedInstance().tryConnectDevice()
                print("tryConnectDevice called")
                
                // Reset connecting flag after connection attempt
                DispatchQueue.main.asyncAfter(deadline: .now() + 10.0) {
                    self.isConnecting = false
                }
            }
        }

        methodChannel?.invokeMethod("onDeviceConnecting", arguments: deviceID)
    }

    @objc func disconnectDevice() {
        print("Disconnecting Cling device...")
        isConnecting = false
        guard let bleModel = ClingBLEModel.sharedInstance() else {
            print("BLE model unavailable")
            return
        }
        // Stop scanning
        bleModel.stopDiscoveryDevice()
        // Disconnect gracefully without auto-reconnect
        bleModel.disconnectDevice(false)
        print("Device disconnected successfully")
    }

//    @objc func clearNativeCache() {
//        print("🧹 Local Logout: Clearing native device maps and cache")
//        guard let bleModel = ClingBLEModel.sharedInstance() else {
//            print("BLE model unavailable")
//            return
//        }
//
//        // 1. Stop any ongoing scan
//        bleModel.stopDiscoveryDevice()
//
//        // 2. Disconnect without auto-reconnect
//        bleModel.disconnectDevice(false)
//
//        // ⚠️ Do NOT call removeAllFoundDevice() here.
//        // That clears the SDK's peripheral reference map, which causes
//        // tryConnectDevice() to fail silently on the next login because
//        // the SDK has no cached peripheral to reconnect to.
//
//        // 3. Clear only the local session key so the UI starts fresh
//        UserDefaults.standard.removeObject(forKey: "clingid")
//        UserDefaults.standard.synchronize()
//
//        print("🧹 Local Logout completed successfully.")
//    }
    
    @objc func clearNativeCache() {
        print("🧹 Local Logout: Clearing native device maps and cache")
        guard let bleModel = ClingBLEModel.sharedInstance() else {
            print("BLE model unavailable")
            return
        }

        // 1. Stop scanning
        bleModel.stopDiscoveryDevice()

        // 2. Disconnect without auto-reconnect
        bleModel.disconnectDevice(false)

        // ⚠️ DO NOT call removeAllFoundDevice() — it clears the peripheral
        // reference the SDK needs to reconnect via tryConnectDevice() later.

        // 3. Clear the local session key
        UserDefaults.standard.removeObject(forKey: "clingid")
        UserDefaults.standard.synchronize()

        print("🧹 Local Logout completed successfully.")
    }

    

// MARK: - Background Tasks
@available(iOS 13.0, *)
func handleAppRefresh(task: BGAppRefreshTask) {
scheduleAppRefresh()
let queue = OperationQueue()
queue.addOperation {
let success = self.performBackgroundFetch()
task.setTaskCompleted(success: success)
}
task.expirationHandler = {
queue.cancelAllOperations()
}
}

func performBackgroundFetch() -> Bool {
print("Background fetch executed")
return true
}

@available(iOS 13.0, *)
func scheduleAppRefresh() {
let request = BGAppRefreshTaskRequest(identifier: "com.example.app.refresh")
request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60)
do {
try BGTaskScheduler.shared.submit(request)
} catch {
print("Could not schedule app refresh: \(error)")
}
}
}



// MARK: - Cling SDK Integration
extension AppDelegate {
    
    
func registClingSDK() {
print("Registering ClingSDK")
HttpModel.sharedInstance().registerClingAppid(
    CLING_SDK_APPID,
    withAppSecret: CLING_SDK_APPSECRET,
enterprise: true
)
}
    
    func bleAvaliable() -> Bool{
        guard let share = ClingBLEModel.sharedInstance() else { return false }
        guard share.getPhoneBLEState() != .poweredOn else {return true}
        print("蓝牙异常，请检查蓝牙状态(Bluetooth is abnormal, please check the Bluetooth status.)");
        return false
    }
    
  


func addObservers() {
print("Adding observers for ClingSDK")
let nc = NotificationCenter.default

    
nc.addObserver(self, selector: #selector(syncing(_:)), name: .ClingDeviceDataSyncing, object: nil)
nc.addObserver(self, selector: #selector(syncDone(_:)), name: .ClingDeviceDataSyncDone, object: nil)
nc.addObserver(self, selector: #selector(receiveMinuteData(_:)), name: .ClingDeviceMinuteDataUpdate, object: nil)
nc.addObserver(self, selector: #selector(registerError(_:)), name: .ClingDeviceRegisterError, object: nil)
nc.addObserver(self, selector: #selector(serviceChange(_:)), name: .ClingServiceDidChangeStatus, object: nil)
nc.addObserver(self, selector: #selector(discoverRefresh(_:)), name: .ClingDiscoveryDidRefresh, object: nil)
    nc.addObserver(self, selector: #selector(reciveDailyTotal(_:)), name: .ClingDeviceDayTotal, object: nil)
    nc.addObserver(self, selector: #selector(bleDownloadPhoneSettings(_:)), name: .ClingDeviceInitCfg, object: nil)    // Added observer
    nc.addObserver(self, selector: #selector(bleStateChange(_:)), name: .ClingBLEDidChangeStatus, object: nil)
}
 
   
//    @objc func bleDownloadPhoneSettings(_ noti: Notification){
//       // print("settings...\(noti)")
//        actionSetDeviceConfig()
//        actionDeviceUpdateUserProfile()
//        actionSetDeviceLanguage()
//        ClingBLEModel.sharedInstance().downloadPhoneSettingFinished()
//    }
//
    @objc func bleDownloadPhoneSettings(_ noti: Notification){
       // print("settings...\(noti)")
        actionSetDeviceConfig()
        actionDeviceUpdateUserProfile()
        actionSetDeviceLanguage()
        actionBloodPressureCalibration()
        resyncSavedAlarms() // ⏰ Sync saved alarms to watch
        resyncSavedMedsAlarms() // 💊 Sync saved medication reminders to watch
        ClingBLEModel.sharedInstance().downloadPhoneSettingFinished()
    }
    
    @objc func bleStateChange(_ notification: Notification) {
        print("Bluetooth state changed notification received")
        guard let share = ClingBLEModel.sharedInstance() else { return }
        let state = share.getPhoneBLEState()
        print("Current phone BLE state: \(state.rawValue)")

        // Dispatch on main thread so Flutter MethodChannel receives it even
        // when the notification originally fired while the app was backgrounded.
        DispatchQueue.main.async {
            if state == .poweredOn {
                self.methodChannel?.invokeMethod("bluetoothOn", arguments: nil)
            } else if state == .poweredOff || state == .unauthorized || state == .unsupported {
                self.methodChannel?.invokeMethod("bluetoothOff", arguments: nil)
            }
        }
    }
    
    @objc func actionDeviceUpdateUserProfile(){
        guard let share = ClingBLEModel.sharedInstance(), bleAvaliable() else { return }
        let model = ClingPeripheralUserProfileModel()
        model.touch_virbration = PERIPHERAL_PROFILE_TOUCH_VIRBRATION_OFF;
        // 改变某一个属性，其余属性要全部重新赋值（上次的值）
        model.height_in_cm = 170;
        model.weight_in_kg = 65;
        model.stride_length_in_cm = 75;
        model.stride_length_run_in_cm = 107;
        model.stepRateForRunLength = 172;
        model.units_type = 0;
        model.nickname = "Cling";
        model.clock_orientation = PERIPHERAL_PROFILE_CLOCK_ORIENTATION_VERTICAL;
        model.sleep_alarm_day_of_week = Int32(CLING_DEVICE_REMINDER_WEEKDAY.ALL.rawValue);
        model.bed_hr = 18;
        model.bed_min = 20;
        model.wakeup_hr = 7;
        model.wakeup_min = 40;
        

        // Ensure blood pressure display is enabled for automatic measurement
        model.screen_display_option = Int32(SCREEN_DISPLAY_OPTION.defaultValue.rawValue) | Int32(SCREEN_DISPLAY_OPTION.bloodPressure.rawValue);
        model.daily_goal = 0;
        model.training_display_option = PERIPHERAL_PROFILE_TRAINING_DISPLAY_OPTION_DEFAULT_VALUE;
        model.age = 30;
        model.sex = 0;
        model.stride_length_run_indoor_in_cm = 150;
        model.hr_alarm_rate = PERIPHERAL_PROFILE_HEART_ALARM_DEFAULT_VALUE;
        model.pace_alarm_zone = PERIPHERAL_PROFILE_PACE_ALARM_DEFAULT_VALUE;
//        print("\(model.screen_display_option),\(model.sleep_alarm_day_of_week),\(model.hr_alarm_rate),\(model.pace_alarm_zone)")
        model.iTempAlarmValue = 373 // 37.3 * 10
        model.iTempLowAlarmValue = 280 // 28.8 * 10;
        model.caloryDisplayType = 1
        model.iHealthInfoLevel = 0
        model.bStepAlarm = true
        model.iSAlarmValue = 13000
        model.bCalAlarm = true
        model.iCAlarmValue = 2300
        share.updateUserProfile(model)
        print("setup user profile")
    }
    
    @objc func caculateSleep() {
        // Pass accumulated minuteDatasList to ClingUtilsModel.checkSleepState algorithm
        ClingUtilsModel.checkSleepState(minuteDatasList, isHR: true)
        classfiedSleep()
    }

    @objc func classfiedSleep() {
        let age: Int32 = 30
        
        if let sleepModels = SleepUtil.getClassfiedSleepState(minuteDatasList) as? [SleepModel] {
            var midSleepSeconds: Int = 0
            var startTs: Int = 0
            var endTs: Int = 0
            
            sleepModels.forEach { model in
                print("sleep state_model: \(model.mnSleepState)")
                if model.mnSleepState == 4 { // Mid Sleep stage
                    midSleepSeconds += Int(model.getDuration() * 60)
                }
                let st = Int(model.mlStartTime)
                let et = Int(model.mlEndTime)
                if startTs == 0 || st < startTs {
                    startTs = st
                }
                if et > endTs {
                    endTs = et
                }
            }
            
            if let sleepCircles = SleepUtil.getClassfiedSleepCycle(sleepModels, age: age) {
                SleepUtil.calculateSportParamsAvg(sleepCircles, minuteData: minuteDatasList)
            }
            
            var midSleepTime: String = ""
            if startTs > 0 && endTs > startTs {
                let midTs = startTs + ((endTs - startTs) / 2)
                let date = Date(timeIntervalSince1970: TimeInterval(midTs))
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd hh:mm:ss a"
                formatter.timeZone = TimeZone(identifier: "Asia/Kolkata")
                midSleepTime = formatter.string(from: date)
            }
            
            self.latestMidSleepSeconds = midSleepSeconds
            self.latestMidSleepTime = midSleepTime
        }
    }
    
    @objc func actionSetDeviceLanguage(){
        guard let share = ClingBLEModel.sharedInstance(), bleAvaliable() else { return }
        share.setDeviceLanguage(.english)
        print("\nsetup user language")
    }
    
    

@objc func syncing(_ notification: Notification) {
    print("Syncing: \(notification.object ?? "")")
    if let progressDict = notification.object as? [String: Any] {
        DispatchQueue.main.async {
            self.methodChannel?.invokeMethod("onSyncProgress", arguments: progressDict)
        }
    }
}

@objc func syncDone(_ notification: Notification) {
    print("Sync Done notification received")
    DispatchQueue.main.async {
        self.methodChannel?.invokeMethod("onSyncProgress", arguments: ["current": 100, "total": 100, "percentage": 100])
    }
}

    @objc func actionBloodPressureCalibration() {
        print("🩸 actionBloodPressureCalibration")

        guard let _ = ClingBLEModel.sharedInstance(),
              bleAvaliable(),
              ClingBLEModel.isDConnected() 
        else {
            print("⚠️ BP calibration skipped - device is not connected")
            return
        }

        let systolic = UserDefaults.standard.integer(forKey: "bp_calib_systolic")
        let diastolic = UserDefaults.standard.integer(forKey: "bp_calib_diastolic")
        let highBP = (systolic > 0 && systolic <= 250) ? UInt8(systolic) : UInt8(130)
        let lowBP = (diastolic > 0 && diastolic <= 200) ? UInt8(diastolic) : UInt8(80)

        print("🩸 Sending BP calibration (systolic: \(highBP), diastolic: \(lowBP))")

        ClingBLEModel.sendBPCMessage(
            highBP,
            lowPressure: lowBP
        )
    }
    
    
       @objc func receiveMinuteData(_ noti: Notification) {
           if let mimute = noti.object as? ClingMinuteData {
               minuteDatasList.append(mimute)
               caculateSleep()

               print("---------------------minutedata---------------------------------------")
               print("接收到分钟数据通知(recive minute data)=\(mimute.intTimestamp)---\(mimute.shortHeartRate)")
               let date = Date(timeIntervalSince1970: TimeInterval(mimute.intTimestamp))
               let dateFormatter = DateFormatter()
               dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
               dateFormatter.timeZone = TimeZone(identifier: "Asia/Kolkata")
               let formattedIST = dateFormatter.string(from: date)
               print("formattedIST: \(formattedIST)")
               print("shortHeartRate: \(mimute.shortHeartRate)")
               print("walk steps: \(mimute.shortWalkStep), run steps: \(mimute.shortRunStep)")
               print("bp_low: \(mimute.bp_low), bp_high: \(mimute.bp_high), spo2: \(mimute.spo2)")
               print("shortSleepState: \(mimute.shortSleepState)")
               print("shortSleepSecond: \(mimute.shortSleepSecond)")
               print("bWear: \(mimute.bWear)")
               print("fspo2: \(mimute.fspo2)")
        
               
               let shortSleepState = mimute.shortSleepState
               let intTimestamp = mimute.intTimestamp
               let shortHeartRate = mimute.shortHeartRate
               let bp_low = mimute.bp_low
               let bp_high = mimute.bp_high
               let bWear = mimute.bWear
               
               switch shortSleepState {
                          case 0:
                              print("Sleep State: Default (No Value)")
                          case 1:
                              print("Sleep State: Awake")
                          case 2:
                              print("Sleep State: Light Sleep")
                          case 3:
                              print("Sleep State: Deep Sleep")
                          case 4:
                              print("Sleep State: Mid Sleep")
                          case 5:
                              print("Sleep State: Unknown Sleep")
                          default:
                              print("Unknown Sleep State: \(shortSleepState)")
                          }
              
               
               // Send data to Flutter
                           if let controller = window?.rootViewController as? FlutterViewController {
                               let methodChannel = FlutterMethodChannel(name: "cling_sdk", binaryMessenger: controller.binaryMessenger)

                               let data: [String: Any] = [
                                   "timestamp": intTimestamp,
                                   "formattedIST": formattedIST,
                                   "heartRate": shortHeartRate,
                                   "walkSteps": mimute.shortWalkStep,
                                   "runSteps": mimute.shortRunStep,
                                   "bp_low": mimute.bp_low,
                                   "bp_high": mimute.bp_high,
                                   "spo2": mimute.spo2,
                                   "sleepState": mimute.shortSleepState,
                                   "sleepSeconds": mimute.shortSleepSecond,
                                   "is_wear": mimute.bWear,
                                   "fspo2" : mimute.fspo2,
                                   "mid_sleep": latestMidSleepSeconds,
                                   "mid_sleep_time": latestMidSleepTime
                               ]

                               methodChannel.invokeMethod("onSyncDataReceived", arguments: data)
                           }
               
               
                    
           }
       

    }

    @objc func reciveDailyTotal(_ notifacation: Notification){
        guard let daily = notifacation.object as? ClingDailyData else { return }
        print("========================================")
        print("🩸 BP DEBUG")
        print("BP Measure Count: \(daily.iMeasureCount)")
        print("BP Last Time: \(daily.iBPTime)")
        print("BP Systolic: \(daily.iBPHigh)")
        print("BP Diastolic: \(daily.iBPLow)")
        print("========================================")
        caculateSleep()
        print("daily total summary data:")
#warning("Before obtaining and using blood pressure data")
//You need to call ClingBLEModel.sendBPCMessage(intHightVal, lowPressure: intLowVal) first to calibrate blood pressure
        let date = Date(timeIntervalSince1970: TimeInterval(daily.daybeginTime))
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        dateFormatter.timeZone = TimeZone(identifier: "Asia/Kolkata")
        let formattedISTDaily = dateFormatter.string(from: date)
        print("Systolic Blood Pressure: \(daily.iBPHigh)")
        print("Diastolic Blood Pressure: \(daily.iBPLow)")
        print("daybeginTime: \(daily.daybeginTime)")
        print("formattedISTDaily: \(formattedISTDaily)")
        print("iBPTime: \(daily.iBPTime)")
        print("Spo2: \(daily.spo2)")
        print("total sleep seconds: \(daily.sleepTotal)")
        print("walk steps: \(daily.wstepTotal), run steps: \(daily.rstepTotal), total steps: \(daily.stepTotal)")
        print("total calories: \(daily.caloriesTotal)")
        print("distance: \(daily.distanceTotal)")
        print("heart rate: \(daily.heartRate)")
        print("sleepLight: \(daily.sleepLight)")
        print("sleepSound: \(daily.sleepSound)")
        print("sleepEfficent: \(daily.sleepEfficent)")
        print("heartRate: \(daily.heartRate)")
        print("bWear: \(daily.bWear)")
        print("weightkg: \(daily.weightkg)")
        print("iWeightTime: \(daily.iWeightTime)")
               let data: [String: Any] = [
                   "daybeginTime" : daily.daybeginTime,
                   "iBPHigh": daily.iBPHigh,
                   "iBPLow": daily.iBPLow,
                   "iBPTime": daily.iBPTime,
                   "totalSleep": daily.sleepTotal,
                   "mid_sleep": latestMidSleepSeconds,
                   "mid_sleep_time": latestMidSleepTime,
                   "walkSteps": daily.wstepTotal,
                   "runSteps": daily.rstepTotal,
                   "totalSteps": daily.stepTotal,
                   "caloriesTotal": daily.caloriesTotal,
                   "distanceTotal": daily.distanceTotal,
                   "heartRate": daily.heartRate,
                   "sleepEfficent": daily.sleepEfficent,
                   "sleepLight": daily.sleepLight,
                   "sleepSound": daily.sleepSound,
                   "caloriesMetabolism": daily.caloriesMetabolism,
                   "spo2": daily.spo2,
                   "stress": daily.stress,
                   "is_wear": daily.bWear,
                   "weightkg":daily.weightkg,
                   "iWeightTime": daily.iWeightTime
               ]
        
        ClingBLEModel.reloadDeviceData()
        
        
        if let controller = window?.rootViewController as? FlutterViewController {
                    let methodChannel = FlutterMethodChannel(name: "cling_sdk", binaryMessenger: controller.binaryMessenger)
                    methodChannel.invokeMethod("onDailyTotalReceived", arguments: data)
                }
        
        
    }
    
    
    
    @objc func actionDeregisterDevice() {
        print("Deregistering device...")
        guard let bleModel = ClingBLEModel.sharedInstance() else {
            print("BLE model is not available")
            return
        }

        // Get the last connected device ID
        if let lastDeviceID = UserDefaults.standard.string(forKey: "clingid") {
            print("Attempting to deregister device: \(lastDeviceID)")
            
            // Clear bond UID to remove association
            ClingBLEModel.updateBondUid(0, clingID: lastDeviceID)

            // Attempt to deregister the device
            bleModel.deregisterDevice()
            
            // Remove from UserDefaults
            UserDefaults.standard.removeObject(forKey: "clingid")
            UserDefaults.standard.synchronize()
            
            print("Device deregistered successfully.")
        } else {
            print("No device found to deregister")
        }
    }



@objc func registerError(_ notification: Notification) {
print("Register Error: \(String(describing: notification.object))")
}
    

    @objc func serviceChange(_ notification: Notification) {
        guard let bleModel = bleModel else { return }
        print("Service connection state changed: \(notification.object ?? -1), \(bleModel.getPhoneBLEState())")

        if ClingBLEModel.isDConnected() {
            self.isConnecting = false
            // Save clingID if available
            if let info = bleModel.getDeviceInfo(), !info.isEmpty {
                if let clingID = info["clingID"] {
                    print("ClingID: \(clingID)")
                    UserDefaults.standard.setValue(clingID, forKey: "clingid")
                }
                UserDefaults.standard.synchronize()
            }

            // Wait a bit longer for connection to stabilize
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {  // Changed from 1.0 to 2.0
                guard ClingBLEModel.isDConnected() else {
                    print("⚠️ Device disconnected before setup")
                    return
                }
                print("🔑 Calling downloadPhoneSettingFinished to unlock data pipeline...")
                print("🔑 Device connected - applying configuration")
                self.actionSetDeviceConfig()
                self.actionDeviceUpdateUserProfile()
                self.actionSetDeviceLanguage()
                // BP calibration must be sent only after BLE connection is confirmed
                self.actionBloodPressureCalibration()
                ClingBLEModel.sharedInstance().downloadPhoneSettingFinished()
                

                // Wait longer before triggering sync
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {  // Changed from 2.0 to 3.0
                    if ClingBLEModel.isDConnected() {
                        print("🚀 Triggering data sync after setup...")
                        ClingBLEModel.reloadDeviceData()
                        // Notify Flutter that device is connected and syncing
                        self.methodChannel?.invokeMethod("onDeviceConnected", arguments: nil)
                    } else {
                        print("⚠️ Device disconnected before sync could start")
                        // Try to reconnect
                        if let deviceID = UserDefaults.standard.string(forKey: "clingid") {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                self.connectDevice(deviceID: deviceID)
                            }
                        }
                    }
                }
            }
        }
    }
    
@objc func discoverRefresh(_ notification: Notification) {
    print("Device discovery refreshed: \(notification.object ?? "")")

    if let targetSuffix = self.pendingRegistrationDeviceID, !targetSuffix.isEmpty {
        if self.bleModel?.registerDevice(targetSuffix, bondUid: 1001, complete: {
            print("Device activation successful via discovery refresh")
        }) == true {
            print("🎯 Target peripheral for suffix \(targetSuffix) discovered & registration initiated!")
            self.pendingRegistrationDeviceID = nil
        }
    }

    if let devices = notification.object as? [ClingDeviceDiscoveryModel] {
        let discoveredDeviceNames = devices.compactMap { $0.peripheral.name }

        if let controller = window?.rootViewController as? FlutterViewController {
            let methodChannel = FlutterMethodChannel(name: "cling_sdk", binaryMessenger: controller.binaryMessenger)
            methodChannel.invokeMethod("onDevicesDiscovered", arguments: discoveredDeviceNames)
        }
    }
}
}
