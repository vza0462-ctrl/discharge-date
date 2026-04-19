import 'dart:convert';

import 'package:share_plus/share_plus.dart';

import '../models/event_model.dart';

class EventShareService {
  const EventShareService._();

  static const String androidPackageName = 'com.example.dem_ngay_het_yeu';
  static const String scheme = 'demngayhetyeu';
  static const String importHost = 'import-event';
  static const String _eventDataKey = 'event_data';

  static Uri createAppImportLink(EventModel event) {
    return Uri(
      scheme: scheme,
      host: importHost,
      queryParameters: {'data': _encodeEventData(event)},
    );
  }

  static Uri createPlayStoreLink(EventModel event) {
    return Uri.https('play.google.com', '/store/apps/details', {
      'id': androidPackageName,
      'referrer': createInstallReferrer(event),
    });
  }

  static Uri createAndroidIntentLink(EventModel event) {
    final appLink = createAppImportLink(event);
    final playStoreLink = createPlayStoreLink(event);
    final fallback = Uri.encodeComponent(playStoreLink.toString());

    return Uri.parse(
      'intent://${appLink.host}?${appLink.query}'
      '#Intent;scheme=$scheme;package=$androidPackageName;'
      'S.browser_fallback_url=$fallback;end',
    );
  }

  static String createInstallReferrer(EventModel event) {
    return Uri(queryParameters: {_eventDataKey: _encodeEventData(event)}).query;
  }

  static String _encodeEventData(EventModel event) {
    final payload = <String, dynamic>{
      'version': 1,
      'title': event.title,
      'targetDate': event.targetDate.toIso8601String(),
      'mode': event.mode.toJson(),
      'iconType': event.iconType.toJson(),
      'notificationInterval': event.notificationInterval.toJson(),
    };

    return base64Url.encode(utf8.encode(jsonEncode(payload)));
  }

  static EventModel? eventFromLink(Uri uri) {
    if (uri.scheme != scheme || uri.host != importHost) {
      return null;
    }

    return _eventFromData(uri.queryParameters['data']);
  }

  static EventModel? eventFromInstallReferrer(String referrer) {
    return _eventFromInstallReferrer(referrer) ??
        _eventFromInstallReferrer(Uri.decodeComponent(referrer));
  }

  static EventModel? _eventFromInstallReferrer(String referrer) {
    try {
      final params = Uri.splitQueryString(referrer);

      return _eventFromData(params[_eventDataKey]);
    } catch (_) {
      return null;
    }
  }

  static EventModel? _eventFromData(String? data) {
    if (data == null || data.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(utf8.decode(base64Url.decode(data)));
      if (decoded is! Map) {
        return null;
      }

      final json = Map<String, dynamic>.from(decoded);
      final title = (json['title'] as String? ?? '').trim();
      final targetDateValue = json['targetDate'] as String?;
      final targetDate = targetDateValue == null
          ? null
          : DateTime.tryParse(targetDateValue);

      if (title.isEmpty || targetDate == null) {
        return null;
      }

      final now = DateTime.now();

      return EventModel(
        id: now.microsecondsSinceEpoch.toString(),
        title: title,
        targetDate: targetDate,
        createdAt: now,
        mode: CountdownMode.fromJson(json['mode']),
        iconType: EventIconType.fromJson(json['iconType']),
        notificationInterval: NotificationInterval.fromJson(
          json['notificationInterval'],
        ),
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> shareEvent(EventModel event) async {
    final androidLink = createAndroidIntentLink(event);
    final playStoreLink = createPlayStoreLink(event);
    final appLink = createAppImportLink(event);

    await SharePlus.instance.share(
      ShareParams(
        subject: 'Mời theo dõi sự kiện ${event.title}',
        text:
            'Mình muốn chia sẻ sự kiện "${event.title}" với bạn.\n'
            'Android: bấm link này để mở app, hoặc tới Google Play nếu chưa cài:\n'
            '$androidLink\n\n'
            'Sau khi cài xong, mở app để import sự kiện.\n'
            'Link Google Play dự phòng:\n$playStoreLink\n\n'
            'Nếu đã cài app nhưng link Android không mở trực tiếp, dùng link app:\n$appLink',
      ),
    );
  }
}
