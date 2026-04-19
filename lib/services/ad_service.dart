import '../core/config/ad_config.dart';

class AdService {
  const AdService._();

  static Future<void> initializeAds() async {
    if (!AdConfig.adsEnabled) {
      return;
    }

    // TODO: Initialize Google Mobile Ads when google_mobile_ads is installed.
  }

  static Future<void> loadBanner() async {
    if (!AdConfig.adsEnabled) {
      return;
    }

    // TODO: Load banner ads with the platform-specific ad unit id.
  }

  static Future<void> showInterstitial() async {
    if (!AdConfig.adsEnabled) {
      return;
    }

    // TODO: Show an interstitial ad after key user actions.
  }
}
