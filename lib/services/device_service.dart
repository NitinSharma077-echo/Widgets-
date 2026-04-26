import 'package:flutter/services.dart';

class DeviceService {
  static const _ch = MethodChannel('com.example.widgets/device');

  static Future<double?> getBatteryTemperature() async {
    try { return await _ch.invokeMethod<double>('getBatteryTemperature'); }
    catch (_) { return null; }
  }

  static Future<Map<String, int>?> getStorageInfo() async {
    try {
      final r = await _ch.invokeMethod<Map<Object?, Object?>>('getStorageInfo');
      if (r == null) return null;
      return {
        'total': (r['total'] as num).toInt(),
        'used':  (r['used']  as num).toInt(),
        'free':  (r['free']  as num).toInt(),
      };
    } catch (_) { return null; }
  }

  static Future<Map<String, int>?> getRamInfo() async {
    try {
      final r = await _ch.invokeMethod<Map<Object?, Object?>>('getRamInfo');
      if (r == null) return null;
      return {
        'total':     (r['total']     as num).toInt(),
        'available': (r['available'] as num).toInt(),
      };
    } catch (_) { return null; }
  }

  /// Returns new torch state (true = on). Null if unavailable.
  static Future<bool?> toggleTorch(bool on) async {
    try { return await _ch.invokeMethod<bool>('toggleTorch', {'on': on}); }
    catch (_) { return null; }
  }

  /// Opens Android system settings via action string.
  static Future<void> openSettings(String action) async {
    try { await _ch.invokeMethod('openSettings', {'action': action}); }
    catch (_) {}
  }
}
