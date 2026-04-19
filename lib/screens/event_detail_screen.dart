import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/event_model.dart';
import '../services/countdown_service.dart';
import '../shared/widgets/ad_placeholder.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({
    required this.event,
    required this.heroTag,
    super.key,
  });

  final EventModel event;
  final String heroTag;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final PageController _pageController = PageController();

  Timer? _clockTimer;
  DateTime _now = DateTime.now();
  int _currentPage = 0;
  _ProfileInfo _firstProfile = const _ProfileInfo(
    icon: Icons.person,
    nickname: 'Nickname 1',
    genderSymbol: '♂',
    avatarColor: Color(0xFFFFD08A),
    imagePath: null,
  );
  _ProfileInfo _secondProfile = const _ProfileInfo(
    icon: Icons.person_2,
    nickname: 'Nickname 2',
    genderSymbol: '♀',
    avatarColor: Color(0xFFFFA3C7),
    imagePath: null,
  );

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _editProfile({required bool isFirstProfile}) async {
    final currentProfile = isFirstProfile ? _firstProfile : _secondProfile;
    final updatedProfile = await showModalBottomSheet<_ProfileInfo>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF25262B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (context) => _EditProfileSheet(profile: currentProfile),
    );

    if (updatedProfile == null || !mounted) {
      return;
    }

    setState(() {
      if (isFirstProfile) {
        _firstProfile = updatedProfile;
      } else {
        _secondProfile = updatedProfile;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final days = CountdownService.eventDays(widget.event, now: _now);
    final titleText = widget.event.mode == CountdownMode.countUpFromPast
        ? 'Đã qua'
        : 'Còn lại';

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _LoveBackground(),
          SafeArea(
            child: Column(
              children: [
                _DetailTopBar(
                  title: 'Been Love Memory',
                  onBack: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (page) => setState(() {
                      _currentPage = page;
                    }),
                    children: [
                      _CircleCountdownPage(
                        heroTag: widget.heroTag,
                        title: titleText,
                        days: days,
                        accentColor: widget.event.iconType.color,
                      ),
                      _BreakdownPage(event: widget.event, now: _now),
                      _QuotePage(event: widget.event),
                    ],
                  ),
                ),
                _PageDots(currentPage: _currentPage, pageCount: 3),
                const SizedBox(height: 12),
                _CoupleArea(
                  event: widget.event,
                  firstProfile: _firstProfile,
                  secondProfile: _secondProfile,
                  onEditFirstProfile: () => _editProfile(isFirstProfile: true),
                  onEditSecondProfile: () =>
                      _editProfile(isFirstProfile: false),
                ),
                const SizedBox(height: 12),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: AdPlaceholder(height: 64),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailTopBar extends StatelessWidget {
  const _DetailTopBar({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: Row(
        children: [
          IconButton(
            tooltip: 'Quay lại',
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleCountdownPage extends StatelessWidget {
  const _CircleCountdownPage({
    required this.heroTag,
    required this.title,
    required this.days,
    required this.accentColor,
  });

  final String heroTag;
  final String title;
  final int days;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Hero(
        tag: heroTag,
        child: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: 280,
            height: 280,
            child: Stack(
              fit: StackFit.expand,
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: 0.88,
                  strokeWidth: 4,
                  color: accentColor,
                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                ),
                Container(
                  margin: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.12),
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      '$days',
                      style: theme.textTheme.displayLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Ngày',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BreakdownPage extends StatelessWidget {
  const _BreakdownPage({required this.event, required this.now});

  final EventModel event;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final days = CountdownService.eventDays(event, now: now);
    final years = days ~/ 365;
    final months = (days % 365) ~/ 30;
    final weeks = (days % 30) ~/ 7;
    final restDays = (days % 30) % 7;

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 18),
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _HeartNumber(value: years, label: 'năm'),
                _HeartNumber(value: months, label: 'tháng'),
                _HeartNumber(value: weeks, label: 'tuần'),
                _HeartNumber(value: restDays, label: 'ngày'),
              ],
            ),
            const SizedBox(height: 22),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                _formatClock(now),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              '❤️ ${CountdownService.formatDateTime(event.targetDate)} ❤️',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatClock(DateTime date) {
    final hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final period = date.hour < 12 ? 'sáng' : 'chiều';
    final hour = hour12.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    final second = date.second.toString().padLeft(2, '0');

    return '$hour giờ $minute phút $second giây - $period';
  }
}

class _QuotePage extends StatelessWidget {
  const _QuotePage({required this.event});

  final EventModel event;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Text(
          '"Chỉ cần bên nhau, mọi khoảnh khắc đều trở thành kỷ niệm tuyệt đẹp ❤️✨"\n#beenlovememory',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontStyle: FontStyle.italic,
            height: 1.45,
          ),
        ),
      ),
    );
  }
}

class _HeartNumber extends StatelessWidget {
  const _HeartNumber({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            const Icon(Icons.favorite_border, color: Colors.white, size: 56),
            Text(
              '$value',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.currentPage, required this.pageCount});

  final int currentPage;
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(pageCount, (index) {
        final isActive = currentPage == index;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: isActive ? 10 : 7,
          height: isActive ? 10 : 7,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? Colors.white : Colors.white54,
          ),
        );
      }),
    );
  }
}

class _CoupleArea extends StatelessWidget {
  const _CoupleArea({
    required this.event,
    required this.firstProfile,
    required this.secondProfile,
    required this.onEditFirstProfile,
    required this.onEditSecondProfile,
  });

  final EventModel event;
  final _ProfileInfo firstProfile;
  final _ProfileInfo secondProfile;
  final VoidCallback onEditFirstProfile;
  final VoidCallback onEditSecondProfile;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        children: [
          Expanded(
            child: _ProfileBadge(
              profile: firstProfile,
              onTap: onEditFirstProfile,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                Icon(
                  event.iconType.icon,
                  color: event.iconType.color,
                  size: 44,
                ),
                const SizedBox(height: 4),
                Text(
                  event.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _ProfileBadge(
              profile: secondProfile,
              onTap: onEditSecondProfile,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileBadge extends StatelessWidget {
  const _ProfileBadge({required this.profile, required this.onTap});

  final _ProfileInfo profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  color: profile.avatarColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: ClipOval(
                  child: profile.imagePath == null
                      ? Icon(
                          profile.icon,
                          size: 52,
                          color: const Color(0xFF3D3D43),
                        )
                      : Image.file(
                          File(profile.imagePath!),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              profile.icon,
                              size: 52,
                              color: const Color(0xFF3D3D43),
                            );
                          },
                        ),
                ),
              ),
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF2D86),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(Icons.edit, color: Colors.white, size: 15),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          profile.nickname,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFFF2D86),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${profile.genderSymbol} 0',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileInfo {
  const _ProfileInfo({
    required this.icon,
    required this.nickname,
    required this.genderSymbol,
    required this.avatarColor,
    required this.imagePath,
  });

  final IconData icon;
  final String nickname;
  final String genderSymbol;
  final Color avatarColor;
  final String? imagePath;

  _ProfileInfo copyWith({
    IconData? icon,
    String? nickname,
    String? genderSymbol,
    Color? avatarColor,
    String? imagePath,
    bool clearImagePath = false,
  }) {
    return _ProfileInfo(
      icon: icon ?? this.icon,
      nickname: nickname ?? this.nickname,
      genderSymbol: genderSymbol ?? this.genderSymbol,
      avatarColor: avatarColor ?? this.avatarColor,
      imagePath: clearImagePath ? null : imagePath ?? this.imagePath,
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.profile});

  final _ProfileInfo profile;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  static const List<IconData> _avatarIcons = [
    Icons.person,
    Icons.person_2,
    Icons.face,
    Icons.favorite,
    Icons.star,
    Icons.pets,
  ];
  static const List<Color> _avatarColors = [
    Color(0xFFFFD08A),
    Color(0xFFFFA3C7),
    Color(0xFF9AD7FF),
    Color(0xFFC9F2C7),
    Color(0xFFE1C5FF),
    Color(0xFFFFB3A7),
  ];
  static const List<String> _genderSymbols = ['♂', '♀', '⚧', '♡'];

  late final TextEditingController _nicknameController;
  late IconData _selectedIcon;
  late Color _selectedAvatarColor;
  late String _selectedGenderSymbol;
  String? _selectedImagePath;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nicknameController = TextEditingController(text: widget.profile.nickname);
    _selectedIcon = widget.profile.icon;
    _selectedAvatarColor = widget.profile.avatarColor;
    _selectedGenderSymbol = widget.profile.genderSymbol;
    _selectedImagePath = widget.profile.imagePath;
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  void _save() {
    final nickname = _nicknameController.text.trim();

    Navigator.of(context).pop(
      widget.profile.copyWith(
        icon: _selectedIcon,
        nickname: nickname.isEmpty ? widget.profile.nickname : nickname,
        genderSymbol: _selectedGenderSymbol,
        avatarColor: _selectedAvatarColor,
        imagePath: _selectedImagePath,
        clearImagePath: _selectedImagePath == null,
      ),
    );
  }

  Future<void> _pickAvatarImage(ImageSource source) async {
    try {
      final image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 900,
        maxHeight: 900,
        imageQuality: 85,
      );

      if (image == null || !mounted) {
        return;
      }

      setState(() => _selectedImagePath = image.path);
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không thể mở ảnh. Hãy kiểm tra quyền truy cập.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Chỉnh thông tin',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Đóng',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Hình ảnh',
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  color: _selectedAvatarColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: ClipOval(
                  child: _selectedImagePath == null
                      ? Icon(
                          _selectedIcon,
                          size: 58,
                          color: const Color(0xFF25262B),
                        )
                      : Image.file(
                          File(_selectedImagePath!),
                          fit: BoxFit.cover,
                        ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickAvatarImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Thư viện'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickAvatarImage(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera),
                    label: const Text('Camera'),
                  ),
                ),
              ],
            ),
            if (_selectedImagePath != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => setState(() => _selectedImagePath = null),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Dùng avatar mặc định'),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final icon in _avatarIcons)
                  _OptionCircle(
                    isSelected: _selectedIcon == icon,
                    onTap: () => setState(() => _selectedIcon = icon),
                    child: Icon(icon, color: const Color(0xFF25262B)),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Màu avatar',
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final color in _avatarColors)
                  _OptionCircle(
                    backgroundColor: color,
                    isSelected: _selectedAvatarColor == color,
                    onTap: () => setState(() => _selectedAvatarColor = color),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _nicknameController,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Nickname',
                hintText: 'Nhập nickname',
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Biểu tượng giới tính',
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              children: [
                for (final genderSymbol in _genderSymbols)
                  ChoiceChip(
                    label: Text(genderSymbol),
                    selected: _selectedGenderSymbol == genderSymbol,
                    onSelected: (_) {
                      setState(() => _selectedGenderSymbol = genderSymbol);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: const Text('Lưu thay đổi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionCircle extends StatelessWidget {
  const _OptionCircle({
    required this.isSelected,
    required this.onTap,
    this.backgroundColor = Colors.white,
    this.child,
  });

  final bool isSelected;
  final VoidCallback onTap;
  final Color backgroundColor;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? const Color(0xFFFF2D86) : Colors.white,
            width: isSelected ? 3 : 1,
          ),
        ),
        child: child,
      ),
    );
  }
}

class _LoveBackground extends StatelessWidget {
  const _LoveBackground();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF063747),
            Color(0xFF536A74),
            Color(0xFF593E4A),
            Color(0xFF12151B),
          ],
          stops: [0, 0.38, 0.72, 1],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: -60,
            right: -60,
            bottom: 120,
            child: Container(
              height: 210,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFFB36B).withValues(alpha: 0.42),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 120,
            child: Icon(
              Icons.nights_stay,
              size: 240,
              color: Colors.black.withValues(alpha: 0.18),
            ),
          ),
          Container(color: Colors.black.withValues(alpha: 0.16)),
        ],
      ),
    );
  }
}
