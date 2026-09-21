import sys

def fix_regist(filename):
    with open(filename, 'r') as f:
        content = f.read()
        
    old_code = """                    print("Attempting to reconnect last device after BT toggle")
                    self.isConnecting = false // Unlock connectDevice
                    self.registClingSDK()
                    self.activeLastDevice()"""
                    
    new_code = """                    print("Attempting to reconnect last device after BT toggle")
                    self.isConnecting = false // Unlock connectDevice
                    // self.registClingSDK() // DO NOT CALL THIS HERE! Wipes internal CoreBluetooth state on reconnect
                    self.activeLastDevice()"""
                    
    if old_code in content:
        content = content.replace(old_code, new_code)
        with open(filename, 'w') as f:
            f.write(content)
        print("Success: Removed registClingSDK from bleStateChange.")
    else:
        print("Failed to find block in bleStateChange.")

fix_regist("ios/Runner/AppDelegate.swift")
