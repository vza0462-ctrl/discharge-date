import 'package:flutter/material.dart';

enum CountdownMode {
  countUpFromPast,
  countDownToFuture;

  static CountdownMode fromJson(Object? value) {
    return switch (value) {
      'countUpFromPast' => CountdownMode.countUpFromPast,
      'countDownToFuture' => CountdownMode.countDownToFuture,
      _ => CountdownMode.countDownToFuture,
    };
  }

  String toJson() {
    return switch (this) {
      CountdownMode.countUpFromPast => 'countUpFromPast',
      CountdownMode.countDownToFuture => 'countDownToFuture',
    };
  }
}

enum EventIconType {
  love,
  breakup,
  birthday,
  anniversary,
  travel,
  home,
  work,
  star;

  static EventIconType fromJson(Object? value) {
    return switch (value) {
      'love' => EventIconType.love,
      'breakup' => EventIconType.breakup,
      'birthday' => EventIconType.birthday,
      'anniversary' => EventIconType.anniversary,
      'travel' => EventIconType.travel,
      'home' => EventIconType.home,
      'work' => EventIconType.work,
      'star' => EventIconType.star,
      _ => EventIconType.love,
    };
  }

  String toJson() {
    return switch (this) {
      EventIconType.love => 'love',
      EventIconType.breakup => 'breakup',
      EventIconType.birthday => 'birthday',
      EventIconType.anniversary => 'anniversary',
      EventIconType.travel => 'travel',
      EventIconType.home => 'home',
      EventIconType.work => 'work',
      EventIconType.star => 'star',
    };
  }

  IconData get icon {
    return switch (this) {
      EventIconType.love => Icons.favorite,
      EventIconType.breakup => Icons.heart_broken,
      EventIconType.birthday => Icons.cake,
      EventIconType.anniversary => Icons.celebration,
      EventIconType.travel => Icons.flight_takeoff,
      EventIconType.home => Icons.home,
      EventIconType.work => Icons.work,
      EventIconType.star => Icons.star,
    };
  }

  Color get color {
    return switch (this) {
      EventIconType.love => const Color(0xFFFF2D86),
      EventIconType.breakup => const Color(0xFFE53935),
      EventIconType.birthday => const Color(0xFFFFB300),
      EventIconType.anniversary => const Color(0xFF7E57C2),
      EventIconType.travel => const Color(0xFF29B6F6),
      EventIconType.home => const Color(0xFF43A047),
      EventIconType.work => const Color(0xFF78909C),
      EventIconType.star => const Color(0xFFFFD54F),
    };
  }

  String get label {
    return switch (this) {
      EventIconType.love => 'Tình yêu',
      EventIconType.breakup => 'Chia tay',
      EventIconType.birthday => 'Sinh nhật',
      EventIconType.anniversary => 'Kỷ niệm',
      EventIconType.travel => 'Du lịch',
      EventIconType.home => 'Gia đình',
      EventIconType.work => 'Công việc',
      EventIconType.star => 'Đặc biệt',
    };
  }
}

enum NotificationInterval {
  everyDay,
  every3Days,
  every7Days;

  static NotificationInterval fromJson(Object? value) {
    return switch (value) {
      'everyDay' => NotificationInterval.everyDay,
      'every3Days' => NotificationInterval.every3Days,
      'every7Days' => NotificationInterval.every7Days,
      _ => NotificationInterval.everyDay,
    };
  }

  String toJson() {
    return switch (this) {
      NotificationInterval.everyDay => 'everyDay',
      NotificationInterval.every3Days => 'every3Days',
      NotificationInterval.every7Days => 'every7Days',
    };
  }

  int get days {
    return switch (this) {
      NotificationInterval.everyDay => 1,
      NotificationInterval.every3Days => 3,
      NotificationInterval.every7Days => 7,
    };
  }

  String get label {
    return switch (this) {
      NotificationInterval.everyDay => 'Mỗi ngày',
      NotificationInterval.every3Days => '3 ngày',
      NotificationInterval.every7Days => '7 ngày',
    };
  }
}

class EventModel {
  const EventModel({
    required this.id,
    required this.title,
    required this.targetDate,
    required this.createdAt,
    required this.mode,
    required this.iconType,
    required this.notificationInterval,
  });

  final String id;
  final String title;
  final DateTime targetDate;
  final DateTime createdAt;
  final CountdownMode mode;
  final EventIconType iconType;
  final NotificationInterval notificationInterval;

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled event',
      targetDate: _readDate(json['targetDate']),
      createdAt: _readDate(json['createdAt']),
      mode: CountdownMode.fromJson(json['mode']),
      iconType: EventIconType.fromJson(json['iconType']),
      notificationInterval: NotificationInterval.fromJson(
        json['notificationInterval'],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'targetDate': targetDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'mode': mode.toJson(),
      'iconType': iconType.toJson(),
      'notificationInterval': notificationInterval.toJson(),
    };
  }

  static DateTime _readDate(Object? value) {
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
    }

    return DateTime.now();
  }
}
