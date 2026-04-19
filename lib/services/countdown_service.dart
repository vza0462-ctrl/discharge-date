import '../models/event_model.dart';

class CountdownService {
  const CountdownService._();

  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static int remainingDays(DateTime targetDate, {DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    final target = dateOnly(targetDate);

    return target.difference(today).inDays;
  }

  static int eventDays(EventModel event, {DateTime? now}) {
    final currentTime = now ?? DateTime.now();

    final days = switch (event.mode) {
      CountdownMode.countUpFromPast =>
        currentTime.difference(event.targetDate).inDays,
      CountdownMode.countDownToFuture =>
        event.targetDate.difference(currentTime).inDays,
    };

    return days < 0 ? 0 : days;
  }

  static String eventDayText(EventModel event, {DateTime? now}) {
    final days = eventDays(event, now: now);

    return switch (event.mode) {
      CountdownMode.countUpFromPast => '$days ngày đã qua',
      CountdownMode.countDownToFuture => '$days ngày còn lại',
    };
  }

  static String modeLabel(CountdownMode mode) {
    return switch (mode) {
      CountdownMode.countUpFromPast => 'Đếm từ quá khứ',
      CountdownMode.countDownToFuture => 'Đếm tới tương lai',
    };
  }

  static String remainingText(DateTime targetDate, {DateTime? now}) {
    final days = remainingDays(targetDate, now: now);

    if (days < 0) {
      return '${days.abs()} days ago';
    }
    if (days == 0) {
      return 'Today';
    }
    if (days == 1) {
      return '1 day left';
    }

    return '$days days left';
  }

  static double progress({
    required DateTime startDate,
    required DateTime targetDate,
    DateTime? now,
  }) {
    final start = dateOnly(startDate);
    final target = dateOnly(targetDate);
    final today = dateOnly(now ?? DateTime.now());

    if (!target.isAfter(start)) {
      return remainingDays(target, now: today) <= 0 ? 1 : 0;
    }

    final totalDays = target.difference(start).inDays;
    final elapsedDays = today.difference(start).inDays.clamp(0, totalDays);

    return elapsedDays / totalDays;
  }

  static double eventProgress(EventModel event, {DateTime? now}) {
    if (event.mode == CountdownMode.countUpFromPast) {
      return 1;
    }

    return progress(
      startDate: event.createdAt,
      targetDate: event.targetDate,
      now: now,
    );
  }

  static String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  static String formatDateTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '${formatDate(date)} $hour:$minute';
  }
}
