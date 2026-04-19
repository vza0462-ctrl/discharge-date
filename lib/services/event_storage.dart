import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/event_model.dart';

class EventStorage {
  static const String _eventsKey = 'countdown_events';
  static const String _seededKey = 'countdown_events_seeded_v1';

  Future<List<EventModel>> loadEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final seeded = prefs.getBool(_seededKey) ?? false;

    if (!seeded) {
      final samples = _sampleEvents();
      await _saveEvents(prefs, samples);
      await prefs.setBool(_seededKey, true);

      return samples;
    }

    final rawEvents = prefs.getString(_eventsKey);
    if (rawEvents == null || rawEvents.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(rawEvents) as List<dynamic>;
      final events = decoded
          .whereType<Map>()
          .map((json) => EventModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();

      events.sort((a, b) => a.targetDate.compareTo(b.targetDate));

      return events;
    } catch (_) {
      return [];
    }
  }

  Future<void> addEvent(EventModel event) async {
    final events = await loadEvents();
    events.add(event);

    await saveEvents(events);
  }

  Future<void> deleteEvent(String id) async {
    final events = await loadEvents();
    events.removeWhere((event) => event.id == id);

    await saveEvents(events);
  }

  Future<void> saveEvents(List<EventModel> events) async {
    final prefs = await SharedPreferences.getInstance();

    await _saveEvents(prefs, events);
  }

  Future<void> _saveEvents(
    SharedPreferences prefs,
    List<EventModel> events,
  ) async {
    final sortedEvents = [...events]
      ..sort((a, b) => a.targetDate.compareTo(b.targetDate));
    final encodedEvents = jsonEncode(
      sortedEvents.map((event) => event.toJson()).toList(),
    );

    await prefs.setString(_eventsKey, encodedEvents);
  }

  List<EventModel> _sampleEvents() {
    final now = DateTime.now();

    return [
      EventModel(
        id: 'sample_first_day',
        title: 'Ngay dau tien',
        targetDate: now.add(const Duration(days: 14)),
        createdAt: now,
        mode: CountdownMode.countDownToFuture,
        iconType: EventIconType.love,
        notificationInterval: NotificationInterval.everyDay,
      ),
      EventModel(
        id: 'sample_trip',
        title: 'Chuyen di tiep theo',
        targetDate: now.add(const Duration(days: 45)),
        createdAt: now,
        mode: CountdownMode.countDownToFuture,
        iconType: EventIconType.travel,
        notificationInterval: NotificationInterval.every7Days,
      ),
    ];
  }
}
