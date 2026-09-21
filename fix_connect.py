import sys

def fix_connect(filename):
    with open(filename, 'r') as f:
        content = f.read()
        
    old_code = """        isConnecting = true

        // 1. Start scanning to re-discover the peripheral
        self.bleModel?.setClingDeviceStyle(.deviceAll)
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
                DispatchQueue.main.asyncAfter(deadline: .now() + 20.0) {
                    self.isConnecting = false
                }
            }
        }"""
        
    new_code = """        isConnecting = true

        // 1. SDK will automatically scan if needed when tryConnectDevice is called.
        // DO NOT call startDiscoveryDevice manually, as it interferes with the SDK's internal connection loop!
        ClingBLEModel.sharedInstance().tryConnectDevice()
        print("tryConnectDevice called directly")
        
        // Reset connecting flag after connection attempt (giving it 20 seconds to connect)
        DispatchQueue.main.asyncAfter(deadline: .now() + 20.0) {
            self.isConnecting = false
        }"""
        
    if old_code in content:
        content = content.replace(old_code, new_code)
        with open(filename, 'w') as f:
            f.write(content)
        print("Success: Rewrote connectDevice to skip manual scanning.")
    else:
        print("Failed to find block in connectDevice.")

fix_connect("ios/Runner/AppDelegate.swift")
