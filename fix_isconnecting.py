import sys

def fix_is_connecting(filename):
    with open(filename, 'r') as f:
        content = f.read()
        
    old_code = """                    print("Attempting to reconnect last device after BT toggle")
                    self.registClingSDK()
                    self.activeLastDevice()"""
                    
    new_code = """                    print("Attempting to reconnect last device after BT toggle")
                    self.isConnecting = false // Unlock connectDevice
                    self.registClingSDK()
                    self.activeLastDevice()"""
                    
    if old_code in content:
        content = content.replace(old_code, new_code)
        with open(filename, 'w') as f:
            f.write(content)
        print("Success")
    else:
        print("Failed to find block")

fix_is_connecting("ios/Runner/AppDelegate.swift")
