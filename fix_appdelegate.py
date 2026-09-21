import sys

def replace_lines(filename):
    with open(filename, 'r') as f:
        lines = f.readlines()
        
    original = lines[:2493] # up to line 2493 (0-indexed 2492)
    after = lines[2534:] # from line 2535 onwards

    # Correct connectDevice logic (original that worked for initial sync)
    # BUT with the early-return to prevent dropping the connection if it's already active!
    new_code = """    private func connectDevice(deviceID: String) {
        if isConnecting { return }
        
        UserDefaults.standard.set(deviceID, forKey: "clingid")
        UserDefaults.standard.synchronize()

        // 🔑 The SDK expects the FULL string here for some reason.
        ClingBLEModel.updateBondUid(1001, clingID: deviceID)
        
        // CRITICAL FIX: If already connected by registerDevice, DO NOT call startDiscoveryDevice!
        // startDiscoveryDevice resets the BLE state and drops the active connection!
        if ClingBLEModel.isDConnected() {
            print("Device is already connected. Skipping discovery scan.")
            self.methodChannel?.invokeMethod("onDeviceConnected", arguments: nil)
            return
        }

        isConnecting = true

        // 1. Start scanning to re-discover the peripheral
        self.bleModel?.setClingDeviceStyle(.GE)
        self.bleModel?.startDiscoveryDevice()
        print("Started scanning to re-discover device: \\(deviceID)")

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
"""
    
    with open(filename, 'w') as f:
        f.writelines(original)
        f.write(new_code)
        f.writelines(after)

replace_lines("ios/Runner/AppDelegate.swift")
