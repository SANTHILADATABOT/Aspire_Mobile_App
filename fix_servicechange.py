import sys

def fix_service_change(filename):
    with open(filename, 'r') as f:
        content = f.read()
        
    # Replace the poweredOn block to immediately set isConnecting = true
    # and send the onDeviceConnecting event to Flutter.
    old_block = """        // Dispatch on main thread so Flutter MethodChannel receives it even
        // when the notification originally fired while the app was backgrounded.
        DispatchQueue.main.async {
            if state == .poweredOn {
                self.methodChannel?.invokeMethod("bluetoothOn", arguments: nil)
            } else if state == .poweredOff || state == .unauthorized || state == .unsupported {
                self.methodChannel?.invokeMethod("bluetoothOff", arguments: nil)
            }
        }"""
        
    new_block = """        // Dispatch on main thread so Flutter MethodChannel receives it even
        // when the notification originally fired while the app was backgrounded.
        DispatchQueue.main.async {
            if state == .poweredOn {
                self.methodChannel?.invokeMethod("bluetoothOn", arguments: nil)
                
                // CRITICAL: Immediately update Flutter UI to "Connecting..."
                if let deviceID = UserDefaults.standard.string(forKey: "clingid") {
                    self.isConnecting = true
                    self.methodChannel?.invokeMethod("onDeviceConnecting", arguments: deviceID)
                }

                // Wait for Bluetooth to stabilize before trying to reconnect
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                    if ClingBLEModel.isDConnected() {
                        print("Device already reconnected by SDK. Skipping manual reconnect.")
                        self.isConnecting = false
                        self.methodChannel?.invokeMethod("onDeviceConnected", arguments: nil)
                        return
                    }
                    
                    print("Attempting to reconnect last device after BT toggle")
                    self.registClingSDK()
                    self.activeLastDevice()
                }

            } else if state == .poweredOff || state == .unauthorized || state == .unsupported {
                self.methodChannel?.invokeMethod("bluetoothOff", arguments: nil)
                self.methodChannel?.invokeMethod("onDeviceDisconnected", arguments: nil)
                self.isConnecting = false
            }
        }"""
        
    if old_block in content:
        content = content.replace(old_block, new_block)
        with open(filename, 'w') as f:
            f.write(content)
        print("Success")
    else:
        print("Could not find block to replace")

fix_service_change("ios/Runner/AppDelegate.swift")
