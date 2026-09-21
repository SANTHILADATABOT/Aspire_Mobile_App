import sys

def fix_timeout(filename):
    with open(filename, 'r') as f:
        content = f.read()
        
    old_code = """                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                    self.isConnecting = false
                }"""
                
    new_code = """                DispatchQueue.main.asyncAfter(deadline: .now() + 15.0) {
                    self.isConnecting = false
                }"""
                
    if old_code in content:
        content = content.replace(old_code, new_code)
        with open(filename, 'w') as f:
            f.write(content)
        print("Success")
    else:
        print("Failed to find block")

fix_timeout("ios/Runner/AppDelegate.swift")
