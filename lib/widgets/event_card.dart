import 'package:flutter/material.dart';

import '../models/event_model.dart';
import '../services/countdown_service.dart';

class EventCard extends StatelessWidget {
  const EventCard({
    required this.event,
    required this.onDelete,
    required this.onTap,
    required this.heroTag,
    this.isListLayout = false,
    super.key,
  });

  final EventModel event;
  final VoidCallback onDelete;
  final VoidCallback onTap;
  final String heroTag;
  final bool isListLayout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final daysText = CountdownService.eventDays(event).toString();
    final eventDayText = CountdownService.eventDayText(event);
    final progress = CountdownService.eventProgress(event);
    final visibleProgress = progress.clamp(0.06, 1.0);
    final accentColor = switch (event.mode) {
      CountdownMode.countUpFromPast => const Color(0xFFF2C94C),
      CountdownMode.countDownToFuture => theme.colorScheme.primary,
    };

    return Hero(
      tag: heroTag,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 8, 12),
            decoration: BoxDecoration(
              color: Color.lerp(theme.colorScheme.surface, accentColor, 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: accentColor.withValues(alpha: 0.36)),
            ),
            child: isListLayout
                ? _ListCardContent(
                    event: event,
                    daysText: daysText,
                    eventDayText: eventDayText,
                    visibleProgress: visibleProgress,
                    accentColor: accentColor,
                    onDelete: onDelete,
                  )
                : _GridCardContent(
                    event: event,
                    daysText: daysText,
                    visibleProgress: visibleProgress,
                    accentColor: accentColor,
                    onDelete: onDelete,
                  ),
          ),
        ),
      ),
    );
  }
}

class _GridCardContent extends StatelessWidget {
  const _GridCardContent({
    required this.event,
    required this.daysText,
    required this.visibleProgress,
    required this.accentColor,
    required this.onDelete,
  });

  final EventModel event;
  final String daysText;
  final double visibleProgress;
  final Color accentColor;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _EventTitleBlock(
                event: event,
                titleColor: onSurface,
                dateColor: onSurface.withValues(alpha: 0.5),
              ),
            ),
            _EventPopupMenu(onDelete: onDelete),
          ],
        ),
        const Spacer(),
        _CountdownCircle(
          daysText: daysText,
          progress: visibleProgress,
          color: accentColor,
          size: 92,
        ),
        const Spacer(),
      ],
    );
  }
}

class _ListCardContent extends StatelessWidget {
  const _ListCardContent({
    required this.event,
    required this.daysText,
    required this.eventDayText,
    required this.visibleProgress,
    required this.accentColor,
    required this.onDelete,
  });

  final EventModel event;
  final String daysText;
  final String eventDayText;
  final double visibleProgress;
  final Color accentColor;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _EventTitleBlock(
                event: event,
                titleColor: onSurface,
                dateColor: onSurface.withValues(alpha: 0.55),
              ),
              const SizedBox(height: 12),
              Text(
                eventDayText,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _CountdownCircle(
          daysText: daysText,
          progress: visibleProgress,
          color: accentColor,
          size: 78,
        ),
        _EventPopupMenu(onDelete: onDelete),
      ],
    );
  }
}

class _EventTitleBlock extends StatelessWidget {
  const _EventTitleBlock({
    required this.event,
    required this.titleColor,
    required this.dateColor,
  });

  final EventModel event;
  final Color titleColor;
  final Color dateColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(event.iconType.icon, color: event.iconType.color, size: 16),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                event.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: titleColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          CountdownService.formatDateTime(event.targetDate),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: dateColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _EventPopupMenu extends StatelessWidget {
  const _EventPopupMenu({required this.onDelete});

  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      height: 32,
      child: PopupMenuButton<String>(
        tooltip: 'Menu sự kiện',
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.more_vert, size: 20),
        onSelected: (value) {
          if (value == 'delete') {
            onDelete();
          }
        },
        itemBuilder: (context) => const [
          PopupMenuItem(value: 'delete', child: Text('Xóa')),
        ],
      ),
    );
  }
}

class _CountdownCircle extends StatelessWidget {
  const _CountdownCircle({
    required this.daysText,
    required this.progress,
    required this.color,
    required this.size,
  });

  final String daysText;
  final double progress;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 6,
            backgroundColor: Colors.white,
            color: color,
            strokeCap: StrokeCap.round,
          ),
          Container(
            margin: const EdgeInsets.all(9),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                daysText,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w900,
                  height: 0.95,
                  fontSize: size < 90 ? 24 : null,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Ngày',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
