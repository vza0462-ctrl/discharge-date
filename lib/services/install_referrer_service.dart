import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InstallReferrerService {
  const InstallReferrerService._();

  static const MethodChannel _channel = MethodChannel(
    'dem_ngay_het_yeu/install_referrer',
  );
  static const String _consumedReferrerKey = 'consumed_install_referrer';

  static Future<String?> readUnconsumedReferrer() async {
    try {
      final referrer = await _channel.invokeMethod<String>(
        'getInstallReferrer',
      );
      if (referrer == null || referrer.trim().isEmpty) {
        return null;
      }

      final prefs = await SharedPreferences.getInstance();
      final consumedReferrer = prefs.getString(_consumedReferrerKey);
      if (consumedReferrer == referrer) {
        return null;
      }

      return referrer;
    } catch (_) {
      return null;
    }
  }

  static Future<void> markReferrerConsumed(String referrer) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_consumedReferrerKey, referrer);
  }
}
