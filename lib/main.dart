import 'package:flutter/material.dart';

import 'app.dart';
import 'services/ad_service.dart';
import 'services/notification_service.dart';
import 'services/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AdService.initializeAds();
  await NotificationService.initialize();
  await SettingsService.load();

  runApp(const DemNgayHetYeuApp());
}
