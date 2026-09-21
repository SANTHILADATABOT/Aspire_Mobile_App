import 'package:shared_preferences/shared_preferences.dart';

class DashboardLaunchStateService {
  static const String _splashShownKey = 'dashboardSplashShown';
  static bool _sessionSplashShown = false;

  /// Checks if the dashboard splash screen has already been shown.
  /// Returns false on fresh app launch, after app quit/reopen, or after device registration.
  static Future<bool> isSplashShown() async {
    try {
      if (!_sessionSplashShown) {
        return false;
      }
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_splashShownKey) ?? false;
    } catch (e) {
      print('DashboardLaunchStateService.isSplashShown Error: $e');
      return false;
    }
  }

  /// Sets the splash screen shown state for both session and persistence.
  static Future<void> setSplashShown(bool shown) async {
    try {
      _sessionSplashShown = shown;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_splashShownKey, shown);
    } catch (e) {
      print('DashboardLaunchStateService.setSplashShown Error: $e');
    }
  }

  /// Resets the splash state (used on device registration/deregistration or logout).
  static Future<void> resetSplashState() async {
    try {
      _sessionSplashShown = false;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_splashShownKey);
    } catch (e) {
      print('DashboardLaunchStateService.resetSplashState Error: $e');
    }
  }
}
