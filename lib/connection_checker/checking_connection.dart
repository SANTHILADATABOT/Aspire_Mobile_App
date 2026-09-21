import 'dart:io';

import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

// Future<bool> checkInternetConnection() async {
//   return await InternetConnection().hasInternetAccess;
// }

Future<bool> checkInternetConnection() async {
  try {
    final result = await InternetAddress.lookup(
      'app.aspirehealthspan.com',
    ).timeout(
      const Duration(seconds: 3),
    );

    return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
  } catch (e) {
    print("Network/API host check failed: $e");
    return false;
  }
}