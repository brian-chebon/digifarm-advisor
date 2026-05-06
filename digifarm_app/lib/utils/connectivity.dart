import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityUtil {
  /// Check if the device is currently online
  static Future<bool> isOnline() async {
    final results = await Connectivity().checkConnectivity();
    return results.any((result) => result != ConnectivityResult.none);
  }

  /// Stream connectivity changes
  static Stream<bool> onConnectivityChanged() {
    return Connectivity().onConnectivityChanged.map(
      (results) => results.any((r) => r != ConnectivityResult.none),
    );
  }
}
