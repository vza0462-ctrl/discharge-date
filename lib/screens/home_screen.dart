import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';

import '../models/event_model.dart';
import '../services/ad_service.dart';
import '../services/countdown_service.dart';
import '../services/event_share_service.dart';
import '../services/event_storage.dart';
import '../services/install_referrer_service.dart';
import '../services/notification_service.dart';
import '../services/settings_service.dart';
import '../shared/widgets/ad_placeholder.dart';
import '../widgets/app_drawer.dart';
import '../widgets/event_card.dart';
import 'add_event_screen.dart';
import 'event_detail_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final EventStorage _storage = EventStorage();
  final AppLinks _appLinks = AppLinks();

  StreamSubscription<Uri>? _linkSubscription;
  String? _lastHandledImportLink;
  List<EventModel> _events = [];
  bool _isLoading = true;
  bool _isGridLayout = true;

  @override
  void initState() {
    super.initState();
    _loadEvents(showLoading: true);
    _startImportLinkListener();
    AdService.loadBanner();
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadEvents({bool showLoading = false}) async {
    if (showLoading) {
      setState(() => _isLoading = true);
    }

    final events = await _storage.loadEvents();

    if (!mounted) {
      return;
    }

    setState(() {
      _events = events;
      _isLoading = false;
    });

    if (SettingsService.notificationsEnabled.value && events.isNotEmpty) {
      await NotificationService.rescheduleEventReminders(events);
    }
  }

  Future<void> _openAddEvent() async {
    final event = await Navigator.of(context).push<EventModel>(
      MaterialPageRoute<EventModel>(builder: (_) => const AddEventScreen()),
    );

    if (event == null) {
      return;
    }

    await _storage.addEvent(event);
    final notificationsScheduled =
        await NotificationService.scheduleEventReminders(
          event,
          requestPermission: true,
        );
    await SettingsService.setNotificationsEnabled(notificationsScheduled);
    await AdService.showInterstitial();
    await _loadEvents();

    if (!mounted || notificationsScheduled) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Chưa thể bật thông báo. Hãy kiểm tra quyền hệ thống.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _deleteEvent(EventModel event) async {
    await _storage.deleteEvent(event.id);
    await NotificationService.cancelEventReminders(event.id);
    await _loadEvents();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${event.title} deleted'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openEventDetail(EventModel event) {
    final heroTag = _heroTagFor(event);

    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 520),
        reverseTransitionDuration: const Duration(milliseconds: 360),
        pageBuilder: (context, animation, secondaryAnimation) {
          return EventDetailScreen(event: event, heroTag: heroTag);
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curvedAnimation = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );

          return FadeTransition(
            opacity: curvedAnimation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curvedAnimation),
              child: child,
            ),
          );
        },
      ),
    );
  }

  String _heroTagFor(EventModel event) => 'event-card-${event.id}';

  void _startImportLinkListener() {
    _linkSubscription = _appLinks.uriLinkStream.listen(
      _handleImportLink,
      onError: (_) {},
    );
    _readInitialImportLink();
    _readDeferredInstallReferrer();
  }

  Future<void> _readInitialImportLink() async {
    try {
      final initialLink = await _appLinks.getInitialLink();
      if (initialLink == null) {
        return;
      }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _handleImportLink(initialLink);
        }
      });
    } catch (_) {
      // App links are unavailable in widget tests and on unsupported platforms.
    }
  }

  Future<void> _handleImportLink(Uri uri) async {
    final linkText = uri.toString();
    if (_lastHandledImportLink == linkText) {
      return;
    }

    final sharedEvent = EventShareService.eventFromLink(uri);
    if (sharedEvent == null || !mounted) {
      return;
    }

    await _importSharedEvent(sharedEvent, dedupeKey: linkText);
  }

  Future<void> _readDeferredInstallReferrer() async {
    final referrer = await InstallReferrerService.readUnconsumedReferrer();
    if (referrer == null || !mounted) {
      return;
    }

    final sharedEvent = EventShareService.eventFromInstallReferrer(referrer);
    if (sharedEvent == null) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      _importSharedEvent(
        sharedEvent,
        dedupeKey: referrer,
        onHandled: () => InstallReferrerService.markReferrerConsumed(referrer),
      );
    });
  }

  Future<void> _importSharedEvent(
    EventModel sharedEvent, {
    required String dedupeKey,
    Future<void> Function()? onHandled,
  }) async {
    if (_lastHandledImportLink == dedupeKey) {
      return;
    }

    _lastHandledImportLink = dedupeKey;

    final shouldImport = await _confirmImportEvent(sharedEvent);
    await onHandled?.call();

    if (!shouldImport || !mounted) {
      return;
    }

    await _storage.addEvent(sharedEvent);

    if (SettingsService.notificationsEnabled.value) {
      await NotificationService.scheduleEventReminders(sharedEvent);
    }

    await _loadEvents();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã import "${sharedEvent.title}"'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<bool> _confirmImportEvent(EventModel event) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) {
            final theme = Theme.of(context);

            return AlertDialog(
              title: const Text('Import sự kiện?'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(event.iconType.icon, color: event.iconType.color),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          event.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    CountdownService.formatDateTime(event.targetDate),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('Thông báo: ${event.notificationInterval.label}'),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Hủy'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Import'),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  Future<void> _openInviteFriends() async {
    if (_events.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chưa có sự kiện để chia sẻ.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final selectedEvent = await showModalBottomSheet<EventModel>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final theme = Theme.of(context);

        return SafeArea(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 460),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Chọn sự kiện để mời bạn bè',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _events.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final event = _events[index];

                      return ListTile(
                        leading: Icon(
                          event.iconType.icon,
                          color: event.iconType.color,
                        ),
                        title: Text(
                          event.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          CountdownService.formatDateTime(event.targetDate),
                        ),
                        trailing: const Icon(Icons.ios_share),
                        onTap: () => Navigator.of(context).pop(event),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selectedEvent == null) {
      return;
    }

    try {
      await EventShareService.shareEvent(selectedEvent);
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không thể mở chia sẻ trên thiết bị này.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }

  void _showComingSoon(String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title se duoc bo sung sau'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = width >= 700 ? 3 : 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Sự kiện',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: _isGridLayout
                ? 'Chuyển sang dạng list'
                : 'Chuyển sang dạng lưới',
            onPressed: () {
              setState(() => _isGridLayout = !_isGridLayout);
            },
            icon: Icon(
              _isGridLayout ? Icons.view_list_rounded : Icons.grid_view_rounded,
            ),
          ),
        ],
      ),
      drawer: AppDrawer(
        onAddEvent: _openAddEvent,
        onInviteFriends: _openInviteFriends,
        onOpenSettings: _openSettings,
        onMenuTap: _showComingSoon,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadEvents,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  if (_events.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20, 24, 20, 96),
                        child: _EmptyState(),
                      ),
                    )
                  else if (_isGridLayout)
                    _buildGridSliver(crossAxisCount)
                  else
                    _buildListSliver(),
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, 4, 20, 96),
                      child: AdPlaceholder(),
                    ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddEvent,
        tooltip: 'Thêm sự kiện',
        backgroundColor: const Color(0xFF81D4FA),
        foregroundColor: const Color(0xFF0F1117),
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
    );
  }

  SliverPadding _buildGridSliver(int crossAxisCount) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.12,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final event = _events[index];

          return EventCard(
            event: event,
            onDelete: () => _deleteEvent(event),
            onTap: () => _openEventDetail(event),
            heroTag: _heroTagFor(event),
          );
        }, childCount: _events.length),
      ),
    );
  }

  SliverPadding _buildListSliver() {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      sliver: SliverList.separated(
        itemCount: _events.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final event = _events[index];

          return EventCard(
            event: event,
            onDelete: () => _deleteEvent(event),
            onTap: () => _openEventDetail(event),
            heroTag: _heroTagFor(event),
            isListLayout: true,
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.event_available,
            color: theme.colorScheme.secondary,
            size: 42,
          ),
          const SizedBox(height: 14),
          Text(
            'No countdowns yet',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap Add event to start tracking a date.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
