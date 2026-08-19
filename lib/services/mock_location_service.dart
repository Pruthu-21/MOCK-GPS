import 'package:flutter/services.dart';

class MockLocationService {
  static const MethodChannel _channel = MethodChannel('com.mockgps/location');

  static Future<void> startMockLocation(double lat, double lng) async {
    try {
      await _channel.invokeMethod('startMockLocation', {'lat': lat, 'lng': lng});
    } on PlatformException catch (e) {
      throw Exception('Failed to start mock location: ${e.message}');
    }
  }

  static Future<void> stopMockLocation() async {
    try {
      await _channel.invokeMethod('stopMockLocation');
    } on PlatformException catch (e) {
      throw Exception('Failed to stop mock location: ${e.message}');
    }
  }

  static Future<bool> isMockLocationAppEnabled() async {
    try {
      final bool? isEnabled = await _channel.invokeMethod('isMockLocationAppEnabled');
      return isEnabled ?? false;
    } on PlatformException {
      return false;
    }
  }

  static Future<void> openDeveloperOptions() async {
    try {
      await _channel.invokeMethod('openDeveloperOptions');
    } on PlatformException catch (e) {
      throw Exception('Failed to open developer options: ${e.message}');
    }
  }
}
