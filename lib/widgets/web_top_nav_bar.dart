import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../pages/academies_private_clubs_page.dart';
import '../pages/account_page.dart';
import '../pages/account_type_selection_page.dart';
import '../pages/blue_stock_page.dart';
import '../pages/blue_store_page.dart';
import '../pages/broadcast_page.dart';
import '../pages/clubs_page.dart';
import '../pages/home_page.dart';
import '../pages/kuwait_sports_page.dart';
import '../pages/news_page.dart';
import '../pages/olympic_committee_page.dart';
import '../pages/paralympic_committee_page.dart';
import '../pages/unions_page.dart';
import '../pages/youth_center_page.dart';
import 'app_page_route.dart';
import 'root_navigation.dart';

const _deepBlue = Color(0xFF064C86);
const double _menuItemPaddingY = 12;
const _panelBlue = Color(0xFF0B5A98);
const _panelBorder = Color(0x334FC3FF);
const _panelChip = Color(0x1FFFFFFF);
const _panelChipHover = Color(0x33FFFFFF);

class WebTopNavShell extends StatelessWidget {
  final Widget child;

  const WebTopNavShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 900) return child;
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              const WebTopNavBar(),
              Expanded(child: child),
            ],
          ),
        );
      },
    );
  }
}

class WebTopNavBar extends StatefulWidget {
  const WebTopNavBar({super.key});

  @override
  State<WebTopNavBar> createState() => _WebTopNavBarState();
}

class _WebTopNavBarState extends State<WebTopNavBar> {
  List<_WebMenuEntry>? _activeEntries;
  Timer? _closeTimer;

  static const _platformEntries = [
    _WebMenuEntry('الأخبار الرياضية', NewsPage()),
    _WebMenuEntry('الاتحادات الرياضية', UnionsPage()),
    _WebMenuEntry('الأندية الرياضية', ClubsPage()),
    _WebMenuEntry('مراكز الشباب', YouthCenterPage()),
    _WebMenuEntry('اللجنة الأولمبية', OlympicCommitteePage()),
    _WebMenuEntry('اللجنة البارالمبية', ParalympicCommitteePage()),
    _WebMenuEntry('الرياضة في الكويت', KuwaitSportsPage()),
    _WebMenuEntry('الأكاديميات و الأندية الخاصة', AcademiesPrivateClubsPage()),
  ];

  static const _storeEntries = [
    _WebMenuEntry('بلو ستور', BlueStorePage()),
    _WebMenuEntry('بلو ستوك', BlueStockPage()),
  ];

  @override
  void dispose() {
    _closeTimer?.cancel();
    super.dispose();
  }

  void _openMenu(List<_WebMenuEntry> entries) {
    _closeTimer?.cancel();
    setState(() => _activeEntries = entries);
  }

  void _scheduleClose() {
    _closeTimer?.cancel();
    _closeTimer = Timer(const Duration(milliseconds: 140), () {
      if (mounted) {
        setState(() => _activeEntries = null);
      }
    });
  }

  void _cancelClose() {
    _closeTimer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final activeEntries = _activeEntries;
    return Material(
      color: _deepBlue,
      elevation: 10,
      shadowColor: Colors.black.withValues(alpha: 0.18),
      child: SafeArea(
        bottom: false,
        child: MouseRegion(
          onExit: (_) => _scheduleClose(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 72,
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => _goHome(),
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          child: Image.asset(
                            'assets/logo.png',
                            height: 48,
                            width: 88,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Text(
                              'Blue Shirt',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      _WebNavButton(text: 'الرئيسية', onTap: () => _goHome()),
                      _WebNavButton(
                        text: 'البث المباشر',
                        accent: true,
                        onTap: () => _push(const BroadcastPage()),
                      ),
                      _WebNavMenu(
                        text: 'محتوى المنصة',
                        entries: _platformEntries,
                        isOpen: identical(activeEntries, _platformEntries),
                        onEnter: _openMenu,
                        onExit: _scheduleClose,
                      ),
                      _WebNavMenu(
                        text: 'المتاجر',
                        entries: _storeEntries,
                        isOpen: identical(activeEntries, _storeEntries),
                        onEnter: _openMenu,
                        onExit: _scheduleClose,
                      ),
                      _WebNavButton(
                        text: 'حسابي',
                        onTap: () => _push(const AccountPage()),
                      ),
                      const SizedBox(width: 10),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.13),
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.42),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => _openRegistrationOrWelcome(context),
                        child: const Text('التسجيل الآن'),
                      ),
                    ],
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SizeTransition(
                        sizeFactor: animation,
                        axisAlignment: -1,
                        child: child,
                      ),
                    );
                  },
                  child: activeEntries == null
                      ? const SizedBox.shrink(key: ValueKey('no-panel'))
                      : MouseRegion(
                          key: ValueKey(activeEntries.first.title),
                          onEnter: (_) => _cancelClose(),
                          onExit: (_) => _scheduleClose(),
                          child: _WebDropdownPanel(entries: activeEntries),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WebNavButton extends StatefulWidget {
  final String text;
  final bool accent;
  final VoidCallback onTap;

  const _WebNavButton({
    required this.text,
    required this.onTap,
    this.accent = false,
  });

  @override
  State<_WebNavButton> createState() => _WebNavButtonState();
}

class _WebNavButtonState extends State<_WebNavButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: _hovered
                ? Colors.white.withValues(alpha: 0.13)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.accent) ...[
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF3B57),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
              ],
              Text(
                widget.text,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WebNavMenu extends StatefulWidget {
  final String text;
  final List<_WebMenuEntry> entries;
  final bool isOpen;
  final ValueChanged<List<_WebMenuEntry>> onEnter;
  final VoidCallback onExit;

  const _WebNavMenu({
    required this.text,
    required this.entries,
    required this.isOpen,
    required this.onEnter,
    required this.onExit,
  });

  @override
  State<_WebNavMenu> createState() => _WebNavMenuState();
}

class _WebNavMenuState extends State<_WebNavMenu> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() => _hovered = true);
        widget.onEnter(widget.entries);
      },
      onExit: (_) {
        setState(() => _hovered = false);
        widget.onExit();
      },
      child: InkWell(
        onTap: () => widget.onEnter(widget.entries),
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: _hovered || widget.isOpen
                ? Colors.white.withValues(alpha: 0.13)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white,
              ),
              const SizedBox(width: 4),
              Text(
                widget.text,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WebDropdownPanel extends StatelessWidget {
  final List<_WebMenuEntry> entries;

  const _WebDropdownPanel({required this.entries});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: _panelBlue,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _panelBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Wrap(
        alignment: WrapAlignment.start,
        runSpacing: 8,
        spacing: 8,
        children: [
          for (final entry in entries)
            _WebDropdownChip(entry: entry),
        ],
      ),
    );
  }
}

class _WebDropdownChip extends StatefulWidget {
  final _WebMenuEntry entry;

  const _WebDropdownChip({required this.entry});

  @override
  State<_WebDropdownChip> createState() => _WebDropdownChipState();
}

class _WebDropdownChipState extends State<_WebDropdownChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 140),
        scale: _hovered ? 1.02 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: _hovered ? _panelChipHover : _panelChip,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: _hovered ? 0.36 : 0.2),
            ),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : const [],
          ),
          child: InkWell(
            onTap: () => _push(widget.entry.page),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: _menuItemPaddingY,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedRotation(
                    duration: const Duration(milliseconds: 160),
                    turns: _hovered ? 0.125 : 0,
                    child: const Icon(
                      Icons.north_east_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.entry.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WebMenuEntry {
  final String title;
  final Widget page;

  const _WebMenuEntry(this.title, this.page);
}

void _openRegistrationOrWelcome(BuildContext context) {
  final user = Supabase.instance.client.auth.currentUser;
  if (user != null) {
    final name =
        user.userMetadata?['display_name']?.toString().trim().isNotEmpty == true
        ? user.userMetadata!['display_name'].toString().trim()
        : user.email ?? 'مستخدم بلو شيرت';
    rootScaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text('مرحباً $name، أنت مسجل بالفعل على بلو شيرت')),
    );
    return;
  }

  _push(const AccountTypeSelectionPage());
}

void _push(Widget page) {
  rootNavigatorKey.currentState?.push(bluePageRoute(page));
}

void _goHome() {
  rootNavigatorKey.currentState?.pushAndRemoveUntil(
    bluePageRoute(const HomePage()),
    (_) => false,
  );
}
