import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/event_storage.dart';
import '../services/notification_service.dart';
import '../services/settings_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String appVersion = '1.0.0';
  static const String packageName = 'com.example.dem_ngay_het_yeu';

  Future<void> _sendFeedback(BuildContext context) async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'support@demngayhetyeu.app',
      queryParameters: {
        'subject': 'Phản hồi Dem Ngay Het Yeu',
        'body': 'Mình muốn góp ý: ',
      },
    );

    await _launchExternalUri(context, uri);
  }

  Future<void> _rateOnPlay(BuildContext context) async {
    final marketUri = Uri.parse('market://details?id=$packageName');
    final webUri = Uri.parse(
      'https://play.google.com/store/apps/details?id=$packageName',
    );

    final openedMarket = await _tryLaunch(marketUri);

    if (!context.mounted) {
      return;
    }

    if (!openedMarket) {
      await _launchExternalUri(context, webUri);
    }
  }

  Future<void> _launchExternalUri(BuildContext context, Uri uri) async {
    final opened = await _tryLaunch(uri);

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không thể mở liên kết trên thiết bị này.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<bool> _tryLaunch(Uri uri) async {
    try {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  void _showNotificationState(BuildContext context, bool enabled) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          enabled ? 'Đã bật gửi thông báo' : 'Đã tắt gửi thông báo',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          const _SettingsSectionTitle('Giao diện'),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: SettingsService.themeMode,
            builder: (context, themeMode, child) {
              return SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode),
                    label: Text('Sáng'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode),
                    label: Text('Tối'),
                  ),
                ],
                selected: {themeMode},
                onSelectionChanged: (selection) {
                  SettingsService.setThemeMode(selection.first);
                },
              );
            },
          ),
          const SizedBox(height: 18),
          const _SettingsSectionTitle('Thông báo'),
          ValueListenableBuilder<bool>(
            valueListenable: SettingsService.notificationsEnabled,
            builder: (context, enabled, child) {
              return SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.notifications),
                title: const Text('Gửi thông báo'),
                subtitle: Text(
                  enabled
                      ? 'Thông báo đang được bật'
                      : 'Thông báo đang được tắt',
                ),
                value: enabled,
                onChanged: (value) async {
                  final events = await EventStorage().loadEvents();

                  if (value) {
                    final granted =
                        await NotificationService.rescheduleEventReminders(
                          events,
                          requestPermission: true,
                        );
                    await SettingsService.setNotificationsEnabled(granted);

                    if (context.mounted) {
                      _showNotificationState(context, granted);
                    }

                    return;
                  }

                  await NotificationService.cancelEventRemindersFor(events);
                  await SettingsService.setNotificationsEnabled(false);

                  if (context.mounted) {
                    _showNotificationState(context, false);
                  }
                },
              );
            },
          ),
          const SizedBox(height: 18),
          const _SettingsSectionTitle('Ứng dụng'),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.code),
            title: Text('Phiên bản phát triển'),
            trailing: Text(appVersion),
            enabled: false,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.feedback),
            title: const Text('Gửi phản hồi'),
            onTap: () => _sendFeedback(context),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.star_rate),
            title: const Text('Cho điểm và đánh giá trên Play'),
            subtitle: const Text('Mở Google Play để đánh giá sao'),
            onTap: () => _rateOnPlay(context),
          ),
        ],
      ),
    );
  }
}

class _SettingsSectionTitle extends StatelessWidget {
  const _SettingsSectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
