import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    required this.onAddEvent,
    required this.onInviteFriends,
    required this.onOpenSettings,
    required this.onMenuTap,
    super.key,
  });

  final VoidCallback onAddEvent;
  final VoidCallback onInviteFriends;
  final VoidCallback onOpenSettings;
  final ValueChanged<String> onMenuTap;

  void _closeAndRun(BuildContext context, VoidCallback action) {
    Navigator.of(context).pop();
    action();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final drawerColor = isDark ? const Color(0xFF2C2D31) : Colors.white;
    final textColor = theme.colorScheme.onSurface;

    return Drawer(
      width: 280,
      backgroundColor: drawerColor,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 28, 16, 30),
              child: Text(
                'Menu',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  const _DrawerSectionTitle('Các tính năng cao cấp'),
                  _DrawerItem(
                    icon: Icons.hide_source,
                    title: 'Gỡ bỏ quảng cáo',
                    onTap: () => _closeAndRun(
                      context,
                      () => onMenuTap('Go bo quang cao'),
                    ),
                  ),
                  const _DrawerDivider(),
                  const _DrawerSectionTitle('Tổng quát'),
                  _DrawerItem(
                    icon: Icons.add,
                    title: 'Thêm sự kiện',
                    onTap: () => _closeAndRun(context, onAddEvent),
                  ),
                  _DrawerItem(
                    icon: Icons.share,
                    title: 'Mời bạn bè',
                    onTap: () => _closeAndRun(context, onInviteFriends),
                  ),
                  _DrawerItem(
                    icon: Icons.settings,
                    title: 'Cài đặt',
                    onTap: () => _closeAndRun(context, onOpenSettings),
                  ),
                  const _DrawerDivider(),
                  const _DrawerSectionTitle('Pháp lý'),
                  _DrawerItem(
                    icon: Icons.article,
                    title: 'Điều khoản Dịch vụ',
                    onTap: () => _closeAndRun(
                      context,
                      () => onMenuTap('Dieu khoan Dich vu'),
                    ),
                  ),
                  _DrawerItem(
                    icon: Icons.shield,
                    title: 'Chính sách Riêng tư',
                    onTap: () => _closeAndRun(
                      context,
                      () => onMenuTap('Chinh sach Rieng tu'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerSectionTitle extends StatelessWidget {
  const _DrawerSectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return ListTile(
      dense: true,
      minLeadingWidth: 28,
      leading: Icon(icon, color: textColor, size: 23),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
    );
  }
}

class _DrawerDivider extends StatelessWidget {
  const _DrawerDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
    );
  }
}
