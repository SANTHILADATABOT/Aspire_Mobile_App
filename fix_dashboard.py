import sys

def fix_dashboard(filename):
    with open(filename, 'r') as f:
        content = f.read()
        
    old_code = """    final clingHandler = ClingChannelHandler();
    clingHandler.initialize();"""
    
    new_code = """    final clingHandler = ClingChannelHandler();
    clingHandler.initialize();
    clingHandler.onConnectionStateChanged = (state) {
      if (mounted) {
        setState(() {
          _connectionState = state;
        });
      }
    };"""
    
    if old_code in content:
        content = content.replace(old_code, new_code)
        with open(filename, 'w') as f:
            f.write(content)
        print("Success")
    else:
        print("Failed to find block")

fix_dashboard("lib/View/Dashboard_screen.dart")
