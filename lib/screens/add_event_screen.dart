import 'package:flutter/material.dart';

import '../models/event_model.dart';
import '../services/countdown_service.dart';

class AddEventScreen extends StatefulWidget {
  const AddEventScreen({super.key});

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();

  CountdownMode _mode = CountdownMode.countDownToFuture;
  EventIconType _eventIconType = EventIconType.love;
  NotificationInterval _notificationInterval = NotificationInterval.everyDay;
  DateTime? _targetDateTime;
  String? _dateErrorText;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final today = CountdownService.dateOnly(now);
    final initialDateTime = _targetDateTime ?? _defaultDateTimeForMode(now);
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: CountdownService.dateOnly(initialDateTime),
      firstDate: _mode == CountdownMode.countUpFromPast
          ? DateTime(1900)
          : today,
      lastDate: _mode == CountdownMode.countUpFromPast
          ? today
          : today.add(const Duration(days: 3650)),
    );

    if (pickedDate == null) {
      return;
    }

    if (!mounted) {
      return;
    }

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDateTime),
    );

    if (pickedTime == null) {
      return;
    }

    final pickedDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    setState(() {
      _targetDateTime = pickedDateTime;
      _dateErrorText = _validateDateTime(pickedDateTime);
    });
  }

  void _saveEvent() {
    final formIsValid = _formKey.currentState?.validate() ?? false;
    final dateErrorText = _validateDateTime(_targetDateTime);

    if (dateErrorText != null) {
      setState(() => _dateErrorText = dateErrorText);
    }

    if (!formIsValid || dateErrorText != null || _targetDateTime == null) {
      return;
    }

    final now = DateTime.now();
    final event = EventModel(
      id: now.microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      targetDate: _targetDateTime!,
      createdAt: now,
      mode: _mode,
      iconType: _eventIconType,
      notificationInterval: _notificationInterval,
    );

    Navigator.of(context).pop(event);
  }

  DateTime _defaultDateTimeForMode(DateTime now) {
    return switch (_mode) {
      CountdownMode.countUpFromPast => now.subtract(const Duration(hours: 1)),
      CountdownMode.countDownToFuture => now.add(const Duration(hours: 1)),
    };
  }

  String? _validateDateTime(DateTime? value) {
    if (value == null) {
      return 'Chọn ngày giờ cho sự kiện';
    }

    final now = DateTime.now();

    if (_mode == CountdownMode.countUpFromPast && !value.isBefore(now)) {
      return 'Chế độ 1 cần ngày giờ nhỏ hơn hiện tại';
    }

    if (_mode == CountdownMode.countDownToFuture && !value.isAfter(now)) {
      return 'Chế độ 2 cần ngày giờ lớn hơn hiện tại';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final modeColor = _modeColor(theme);
    final dateText = _targetDateTime == null
        ? 'Chọn ngày giờ'
        : CountdownService.formatDateTime(_targetDateTime!);

    return Scaffold(
      appBar: AppBar(title: const Text('Thêm đếm ngược')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sự kiện mới',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Chọn chế độ, ngày giờ và tiêu đề để bắt đầu đếm.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Chế độ',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Theme(
                  data: theme.copyWith(
                    colorScheme: theme.colorScheme.copyWith(
                      primary: modeColor,
                      secondary: modeColor,
                    ),
                  ),
                  child: SegmentedButton<CountdownMode>(
                    segments: const [
                      ButtonSegment(
                        value: CountdownMode.countUpFromPast,
                        icon: Icon(Icons.history),
                        label: Text('Quá khứ'),
                      ),
                      ButtonSegment(
                        value: CountdownMode.countDownToFuture,
                        icon: Icon(Icons.event_available),
                        label: Text('Tương lai'),
                      ),
                    ],
                    selected: {_mode},
                    style: ButtonStyle(
                      side: WidgetStatePropertyAll(
                        BorderSide(color: modeColor.withValues(alpha: 0.72)),
                      ),
                      backgroundColor: WidgetStateProperty.resolveWith<Color?>((
                        states,
                      ) {
                        if (states.contains(WidgetState.selected)) {
                          return modeColor.withValues(alpha: 0.18);
                        }

                        return null;
                      }),
                      foregroundColor: WidgetStateProperty.resolveWith<Color?>((
                        states,
                      ) {
                        if (states.contains(WidgetState.selected)) {
                          return modeColor;
                        }

                        return null;
                      }),
                    ),
                    onSelectionChanged: (selection) {
                      setState(() {
                        _mode = selection.first;
                        _targetDateTime = null;
                        _dateErrorText = null;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: modeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: modeColor.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    _mode == CountdownMode.countUpFromPast
                        ? 'Chế độ 1: đếm từ một ngày giờ trong quá khứ và tiếp tục tới vô hạn.'
                        : 'Chế độ 2: đếm từ hiện tại tới một ngày giờ trong tương lai.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: modeColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Biểu tượng sự kiện',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final iconType in EventIconType.values)
                      _EventIconOption(
                        iconType: iconType,
                        isSelected: _eventIconType == iconType,
                        onTap: () {
                          setState(() => _eventIconType = iconType);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Thông báo',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final interval in NotificationInterval.values)
                      _NotificationIntervalOption(
                        interval: interval,
                        isSelected: _notificationInterval == interval,
                        color: _eventIconType.color,
                        onTap: () {
                          setState(() => _notificationInterval = interval);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'App sẽ nhắc từ ngày giờ đã chọn, sau đó lặp lại đúng giờ đó theo chu kỳ này.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.62),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Tiêu đề sự kiện',
                    hintText: 'Ví dụ: Kỷ niệm',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nhập tiêu đề sự kiện';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 18),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: _pickDateTime,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _dateErrorText != null
                            ? theme.colorScheme.error
                            : modeColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.event, color: modeColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            dateText,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: _targetDateTime == null
                                  ? theme.colorScheme.onSurface.withValues(
                                      alpha: 0.6,
                                    )
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
                if (_dateErrorText != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _dateErrorText!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _saveEvent,
                    style: FilledButton.styleFrom(backgroundColor: modeColor),
                    icon: const Icon(Icons.save),
                    label: const Text('Lưu sự kiện'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _modeColor(ThemeData theme) {
    return switch (_mode) {
      CountdownMode.countUpFromPast => const Color(0xFFF2C94C),
      CountdownMode.countDownToFuture => theme.colorScheme.primary,
    };
  }
}

class _NotificationIntervalOption extends StatelessWidget {
  const _NotificationIntervalOption({
    required this.interval,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  final NotificationInterval interval;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ChoiceChip(
      label: Text(interval.label),
      avatar: Icon(
        Icons.notifications_active,
        size: 18,
        color: isSelected
            ? color
            : theme.colorScheme.onSurface.withValues(alpha: 0.62),
      ),
      selected: isSelected,
      showCheckmark: false,
      side: BorderSide(
        color: isSelected ? color : color.withValues(alpha: 0.22),
      ),
      selectedColor: color.withValues(alpha: 0.16),
      backgroundColor: theme.colorScheme.surface,
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: isSelected ? color : theme.colorScheme.onSurface,
        fontWeight: FontWeight.w800,
      ),
      onSelected: (_) => onTap(),
    );
  }
}

class _EventIconOption extends StatelessWidget {
  const _EventIconOption({
    required this.iconType,
    required this.isSelected,
    required this.onTap,
  });

  final EventIconType iconType;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = iconType.color;
    final borderColor = isSelected ? color : color.withValues(alpha: 0.26);

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        width: 96,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.16)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              iconType.icon,
              color: isSelected ? color : color.withValues(alpha: 0.82),
              size: 26,
            ),
            const SizedBox(height: 6),
            Text(
              iconType.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isSelected ? color : theme.colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
