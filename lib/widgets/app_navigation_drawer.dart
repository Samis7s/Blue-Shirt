import 'package:flutter/material.dart';

import '../pages/academies_private_clubs_page.dart';
import '../pages/account_page.dart';
import '../pages/blue_stock_page.dart';
import '../pages/blue_store_page.dart';
import '../pages/broadcast_page.dart';
import '../pages/clubs_page.dart';
import '../pages/home_page.dart';
import '../pages/kuwait_sports_page.dart';
import '../pages/news_page.dart';
import '../pages/olympic_committee_page.dart';
import '../pages/paralympic_committee_page.dart';
import '../pages/store_page.dart';
import '../pages/unions_page.dart';
import '../pages/youth_center_page.dart';
import 'app_page_route.dart';

const _brandBlue = Color(0xFF0C75BC);
const _deepBlue = Color(0xFF064C86);
const _royalBlue = Color(0xFF075ED1);
const _electricCyan = Color(0xFF66D9FF);

class AppNavigationDrawer extends StatelessWidget {
  const AppNavigationDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Drawer(
        backgroundColor: const Color(0xFFF6FAFE),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [_deepBlue, _royalBlue],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: _deepBlue.withValues(alpha: 0.20),
                        blurRadius: 22,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Image.network(
                        'https://blueshirtskw.com/wp-content/uploads/2024/01/Artboard-1@300x-8.png',
                        height: 70,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Blue Shirt',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'منصة الرياضة الكويتية',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.76),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_electricCyan, Colors.white],
                    ),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                  children: [
                    _DrawerTile(
                      icon: Icons.home_rounded,
                      title: 'الرئيسية',
                      page: const HomePage(),
                      clearStack: true,
                    ),
                    _DrawerTile(
                      icon: Icons.apartment_rounded,
                      title: 'الأندية',
                      page: const ClubsPage(),
                    ),
                    _DrawerTile(
                      icon: Icons.account_balance_rounded,
                      title: 'الاتحادات',
                      page: const UnionsPage(),
                    ),
                    _DrawerTile(
                      icon: Icons.newspaper_rounded,
                      title: 'الأخبار',
                      page: const NewsPage(),
                    ),
                    _DrawerTile(
                      icon: Icons.emoji_events_rounded,
                      title: 'اللجنة الأولمبية',
                      page: const OlympicCommitteePage(),
                    ),
                    _DrawerTile(
                      icon: Icons.accessible_forward_rounded,
                      title: 'اللجنة البارالمبية',
                      page: const ParalympicCommitteePage(),
                    ),
                    _DrawerTile(
                      icon: Icons.sports_soccer_rounded,
                      title: 'الرياضة في الكويت',
                      page: const KuwaitSportsPage(),
                    ),
                    _DrawerTile(
                      icon: Icons.groups_2_rounded,
                      title: 'مركز الشباب',
                      page: const YouthCenterPage(),
                    ),
                    _DrawerTile(
                      icon: Icons.school_rounded,
                      title: 'الأكاديميات و الأندية الخاصة',
                      page: const AcademiesPrivateClubsPage(),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(height: 1),
                    ),
                    _DrawerTile(
                      icon: Icons.trending_up_rounded,
                      title: 'Blue Stock',
                      page: const BlueStockPage(),
                    ),
                    _DrawerTile(
                      icon: Icons.storefront_rounded,
                      title: 'Blue Store',
                      page: const BlueStorePage(),
                    ),
                    _DrawerTile(
                      icon: Icons.live_tv_rounded,
                      title: 'البث',
                      page: const BroadcastPage(),
                    ),
                    _DrawerTile(
                      icon: Icons.shopping_bag_rounded,
                      title: 'المتجر',
                      page: const StorePage(),
                    ),
                    _DrawerTile(
                      icon: Icons.person_rounded,
                      title: 'حسابي',
                      page: const AccountPage(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppMenuButton extends StatelessWidget {
  const AppMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        return IconButton(
          tooltip: 'القائمة',
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => Scaffold.of(context).openDrawer(),
        );
      },
    );
  }
}

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'رجوع',
      icon: const Icon(Icons.arrow_back_rounded),
      onPressed: () => Navigator.maybePop(context),
    );
  }
}

class AppHeaderButton extends StatelessWidget {
  const AppHeaderButton({super.key});

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.canPop(context);
    return canPop ? const AppBackButton() : const AppMenuButton();
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget page;
  final bool clearStack;

  const _DrawerTile({
    required this.icon,
    required this.title,
    required this.page,
    this.clearStack = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: _AnimatedDrawerTile(
        icon: icon,
        title: title,
        onTap: () {
          Navigator.pop(context);
          final route = bluePageRoute(page);
          if (clearStack) {
            Navigator.pushAndRemoveUntil(context, route, (_) => false);
          } else {
            Navigator.push(context, route);
          }
        },
      ),
    );
  }
}

class _AnimatedDrawerTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _AnimatedDrawerTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  State<_AnimatedDrawerTile> createState() => _AnimatedDrawerTileState();
}

class _AnimatedDrawerTileState extends State<_AnimatedDrawerTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 130),
        scale: _pressed ? 0.97 : 1,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(18),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: _pressed
                    ? _royalBlue.withValues(alpha: 0.10)
                    : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _royalBlue.withValues(alpha: 0.08)),
                boxShadow: [
                  BoxShadow(
                    color: _deepBlue.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    height: 36,
                    width: 36,
                    decoration: BoxDecoration(
                      color: _royalBlue.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(widget.icon, color: _brandBlue, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        color: Color(0xFF102A43),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_left_rounded,
                    color: Color(0xFF7C8B99),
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
