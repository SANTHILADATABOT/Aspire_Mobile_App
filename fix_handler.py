import sys

def fix_handler(filename):
    with open(filename, 'r') as f:
        content = f.read()
        
    old_var = "  Function(List<Map<String, dynamic>>)? onMinuteData;"
    new_var = "  Function(List<Map<String, dynamic>>)? onMinuteData;\n  Function(int)? onConnectionStateChanged;"
    
    old_method = """      if (call.method == "onDailyTotalReceived") {"""
    new_method = """      if (call.method == "onDeviceConnecting") {
        onConnectionStateChanged?.call(1);
      }
      if (call.method == "onDeviceConnected") {
        onConnectionStateChanged?.call(3);
      }
      if (call.method == "bluetoothOff") {
        onConnectionStateChanged?.call(0);
      }

      if (call.method == "onDailyTotalReceived") {"""

    if old_var in content and old_method in content:
        content = content.replace(old_var, new_var)
        content = content.replace(old_method, new_method)
        with open(filename, 'w') as f:
            f.write(content)
        print("Success")
    else:
        print("Failed to find block")

fix_handler("lib/Cling Connections/clingchannelHandler.dart")
