import sys

def fix_timeout(filename):
    with open(filename, 'r') as f:
        content = f.read()
        
    old_code = """                DispatchQueue.main.asyncAfter(deadline: .now() + 10.0) {
                    self.isConnecting = false
                }"""
                
    new_code = """                DispatchQueue.main.asyncAfter(deadline: .now() + 20.0) {
                    self.isConnecting = false
                }"""
                
    if old_code in content:
        content = content.replace(old_code, new_code)
        with open(filename, 'w') as f:
            f.write(content)
        print("Success: Changed 10.0 to 20.0")
    else:
        print("Failed to find 10.0 block")

fix_timeout("ios/Runner/AppDelegate.swift")
