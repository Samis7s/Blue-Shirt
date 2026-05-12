import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/search_result.dart';
import '../services/auth_routing_service.dart';
import '../services/public_profile_service.dart';
import '../widgets/app_page_route.dart';
import 'academies_private_clubs_page.dart';
import 'account_page.dart';
import 'account_type_selection_page.dart';
import 'blue_stock_page.dart';
import 'blue_store_page.dart';
import 'broadcast_page.dart';
import 'clubs/club_data.dart';
import 'clubs/club_routes.dart';
import 'clubs_page.dart';
import 'federations/federation_data.dart';
import 'federations/federation_routes.dart';
import 'kuwait_sports_page.dart';
import 'live_page.dart';
import 'login_page.dart';
import 'news_page.dart';
import 'olympic_committee_page.dart';
import 'paralympic_committee_page.dart';
import 'public_profile_page.dart';
import 'store_page.dart';
import 'unions_page.dart';
import 'youth_center_page.dart';

const _brandBlue = Color(0xFF0C75BC);
const _deepBlue = Color(0xFF064C86);
const _royalBlue = Color(0xFF075ED1);
const _electricCyan = Color(0xFF66D9FF);
const _softBlue = Color(0xFFEAF5FC);
const _pageShell = Color(0xFFF6FAFE);
const _ink = Color(0xFF102A43);

class HomePage extends StatefulWidget {
  final int initialIndex;

  const HomePage({super.key, this.initialIndex = 3});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  PublicProfileService? _publicProfileService;

  late int _selectedIndex;
  List<SearchResult> _searchResults = [];
  int _searchToken = 0;

  final List<SearchResult> _allItems = const [
    SearchResult(
      title: 'الأندية',
      subtitle: 'تصفح جميع الأندية الرياضية',
      badge: 'صفحة',
      icon: Icons.sports_soccer,
      page: ClubsPage(),
    ),
    SearchResult(
      title: 'الاتحادات',
      subtitle: 'تصفح جميع الاتحادات الرياضية',
      badge: 'صفحة',
      icon: Icons.groups,
      page: UnionsPage(),
    ),
    SearchResult(
      title: 'الأخبار',
      subtitle: 'آخر أخبار الرياضة الكويتية',
      badge: 'صفحة',
      icon: Icons.newspaper,
      page: NewsPage(),
    ),
    SearchResult(
      title: 'تسجيل الدخول',
      subtitle: 'الدخول إلى حسابك',
      badge: 'صفحة',
      icon: Icons.login,
      page: LoginPage(),
    ),
    SearchResult(
      title: 'تسجيل حساب',
      subtitle: 'إنشاء حساب جديد',
      badge: 'صفحة',
      icon: Icons.person_add,
      page: AccountTypeSelectionPage(),
    ),
  ];

  Future<void> _onSearchChanged(String value) async {
    final token = ++_searchToken;
    final clean = value.trim();
    final localResults = clean.isEmpty ? <SearchResult>[] : _localSearch(clean);

    setState(() {
      _searchResults = localResults;
    });

    if (clean.length < 2) return;

    try {
      final service = _publicProfileService ??= PublicProfileService();
      final profiles = await service.searchProfiles(clean);
      if (!mounted || token != _searchToken) return;
      setState(() {
        _searchResults = [
          ...localResults,
          ...profiles.map(
            (profile) => SearchResult(
              title: profile.name,
              subtitle: profile.subtitle,
              badge: 'بروفايل',
              type: SearchResultType.profile,
              icon: _iconForPublicRole(profile.role),
              page: PublicProfilePage(profileId: profile.id),
            ),
          ),
        ];
      });
    } catch (_) {
      if (!mounted || token != _searchToken) return;
      setState(() => _searchResults = localResults);
    }
  }

  void _clearSearch() {
    if (_searchController.text.isEmpty && _searchResults.isEmpty) return;
    _searchController.clear();
    _searchToken++;
    setState(() => _searchResults = []);
  }

  List<SearchResult> _localSearch(String query) {
    final normalized = _normalizeSearch(query);
    final results = <SearchResult>[];

    results.addAll(
      _allItems
          .where((item) => _matches(item.title, normalized))
          .map(
            (item) => SearchResult(
              title: item.title,
              subtitle: item.subtitle,
              badge: item.badge.isEmpty ? 'صفحة' : item.badge,
              type: SearchResultType.page,
              icon: item.icon,
              page: item.page,
            ),
          ),
    );

    results.addAll(
      federations
          .where(
            (federation) =>
                _matches(federation.title, normalized) ||
                _matches(federation.category, normalized) ||
                _matches(federation.foundedYear, normalized),
          )
          .map(
            (federation) => SearchResult(
              title: federation.title,
              subtitle:
                  '${federation.category} - تأسس عام ${federation.foundedYear}',
              badge: 'اتحاد',
              type: SearchResultType.federation,
              icon: Icons.account_balance_rounded,
              page: buildFederationPage(federation),
            ),
          ),
    );

    results.addAll(
      clubs
          .where(
            (club) =>
                _matches(club.title, normalized) ||
                _matches(club.category, normalized) ||
                _matches(club.foundedYear, normalized),
          )
          .map(
            (club) => SearchResult(
              title: club.title,
              subtitle: '${club.category} - تأسس عام ${club.foundedYear}',
              badge: 'نادي',
              type: SearchResultType.club,
              icon: Icons.shield_rounded,
              page: clubPageFor(club.id),
            ),
          ),
    );

    return results.take(30).toList();
  }

  bool _matches(String value, String normalizedQuery) {
    return _normalizeSearch(value).contains(normalizedQuery);
  }

  String _normalizeSearch(String value) {
    return value
        .trim()
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll(RegExp(r'\s+'), ' ')
        .toLowerCase();
  }

  IconData _iconForPublicRole(String role) {
    return switch (role) {
      'coach' => Icons.sports_rounded,
      'referee' => Icons.rule_rounded,
      _ => Icons.sports_soccer_rounded,
    };
  }

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex.clamp(0, 3);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWebLayout = MediaQuery.sizeOf(context).width >= 900;
    final navPages = [
      const AccountPage(),
      const StorePage(),
      const LivePage(),
      MainHomeContent(
        searchController: _searchController,
        searchResults: _searchResults,
        onSearchChanged: _onSearchChanged,
        onSearchResultOpened: _clearSearch,
      ),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _pageShell,
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 420),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            final slide = Tween<Offset>(
              begin: const Offset(0.04, 0.02),
              end: Offset.zero,
            ).animate(animation);
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(position: slide, child: child),
            );
          },
          child: KeyedSubtree(
            key: ValueKey(_selectedIndex),
            child: navPages[_selectedIndex],
          ),
        ),
        bottomNavigationBar: isWebLayout
            ? null
            : BlueBottomNavBar(
                currentIndex: _selectedIndex,
                onTap: (index) => setState(() => _selectedIndex = index),
              ),
      ),
    );
  }
}

class BlueBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BlueBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    _BottomNavData(Icons.person_rounded, 'حسابي'),
    _BottomNavData(Icons.storefront_rounded, 'المتجر'),
    _BottomNavData(Icons.live_tv_rounded, 'البث المباشر'),
    _BottomNavData(Icons.home_rounded, 'الرئيسية'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _royalBlue.withValues(alpha: 0.10)),
            boxShadow: [
              BoxShadow(
                color: _deepBlue.withValues(alpha: 0.18),
                blurRadius: 28,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: _BlueBottomNavItem(
                    data: _items[i],
                    selected: i == currentIndex,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BlueBottomNavItem extends StatelessWidget {
  final _BottomNavData data;
  final bool selected;
  final VoidCallback onTap;

  const _BlueBottomNavItem({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: data.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          height: 58,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: selected ? _royalBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: _royalBlue.withValues(alpha: 0.30),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                top: selected ? 5 : 9,
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 220),
                  scale: selected ? 1.08 : 1,
                  child: Icon(
                    data.icon,
                    color: selected ? Colors.white : const Color(0xFF7C8B99),
                    size: 22,
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                bottom: selected ? 7 : 8,
                child: Text(
                  data.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? Colors.white : const Color(0xFF7C8B99),
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavData {
  final IconData icon;
  final String label;

  const _BottomNavData(this.icon, this.label);
}

class MainHomeContent extends StatefulWidget {
  final TextEditingController searchController;
  final List<SearchResult> searchResults;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchResultOpened;

  const MainHomeContent({
    super.key,
    required this.searchController,
    required this.searchResults,
    required this.onSearchChanged,
    required this.onSearchResultOpened,
  });

  @override
  State<MainHomeContent> createState() => _MainHomeContentState();
}

class _MainHomeContentState extends State<MainHomeContent> {
  final _scrollController = ScrollController();
  final _resultsKey = GlobalKey();

  @override
  void didUpdateWidget(covariant MainHomeContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    final hasNewResults = widget.searchResults.isNotEmpty;
    final changed =
        oldWidget.searchResults.length != widget.searchResults.length ||
        oldWidget.searchController.text != widget.searchController.text;

    if (hasNewResults && changed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _scrollToResults();
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _scrollToResults() async {
    final context = _resultsKey.currentContext;
    if (context != null) {
      await Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        alignment: 0.05,
      );
      return;
    }

    if (!_scrollController.hasClients) return;
    final target = _scrollController.position.maxScrollExtent;
    await _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final shouldShowResults = widget.searchResults.isNotEmpty;
    return Scaffold(
      backgroundColor: _pageShell,
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverToBoxAdapter(
              child: _HeroSection(
                searchController: widget.searchController,
                onSearchChanged: widget.onSearchChanged,
              ),
            ),
            if (shouldShowResults)
              SliverToBoxAdapter(
                child: KeyedSubtree(
                  key: _resultsKey,
                  child: _SearchResultsList(
                    searchResults: widget.searchResults,
                    onResultOpened: widget.onSearchResultOpened,
                  ),
                ),
              )
            else ...[
              const SliverToBoxAdapter(child: _AboutSection()),
              SliverToBoxAdapter(child: _PlatformGrid(items: _platformItems)),
              const SliverToBoxAdapter(child: _StatsSection()),
              const SliverToBoxAdapter(child: SizedBox(height: 28)),
            ],
          ],
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  const _HeroSection({
    required this.searchController,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWebLayout = width >= 900;
    return Container(
      color: _pageShell,
      padding: EdgeInsets.fromLTRB(14, isWebLayout ? 34 : 18, 14, 34),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isWebLayout ? 1320 : 1120),
          child: Column(
            children: [
              if (!isWebLayout) ...[
                const _HomeTopBar(),
                const SizedBox(height: 22),
              ],
              Container(
                padding: EdgeInsets.all(isWebLayout ? 22 : 18),
                decoration: BoxDecoration(
                  color: _royalBlue,
                  borderRadius: BorderRadius.circular(isWebLayout ? 34 : 28),
                  boxShadow: [
                    BoxShadow(
                      color: _deepBlue.withValues(alpha: 0.28),
                      blurRadius: isWebLayout ? 46 : 34,
                      offset: Offset(0, isWebLayout ? 24 : 18),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(isWebLayout ? 28 : 22),
                  child: SizedBox(
                    height: width < 650
                        ? 510
                        : isWebLayout
                        ? 590
                        : 500,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          'https://blueshirtskw.com/wp-content/uploads/2025/11/nooo2.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: _deepBlue,
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.stadium_rounded,
                              color: Colors.white,
                              size: 72,
                            ),
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.32),
                                _deepBlue.withValues(alpha: 0.78),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 28, 18, 30),
                          child: Column(
                            children: [
                              const Spacer(),
                              const _HeroPill(),
                              const SizedBox(height: 16),
                              Text(
                                'الأزرق بين إيدك وتحت عينك',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.displaySmall
                                    ?.copyWith(
                                      color: _electricCyan,
                                      fontWeight: FontWeight.w900,
                                      height: 1.15,
                                      shadows: [
                                        Shadow(
                                          color: _electricCyan.withValues(
                                            alpha: 0.45,
                                          ),
                                          blurRadius: 18,
                                        ),
                                      ],
                                    ),
                              ),
                              const SizedBox(height: 12),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 660,
                                ),
                                child: Text(
                                  'انضم إلى المنصة الرياضية الأكبر في الكويت، وشاهد المباريات وتابع أخبار الدوريات واللاعبين والمدربين والحكام بكل سهولة.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        height: 1.75,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                              const SizedBox(height: 22),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 600,
                                ),
                                child: _HeroSearchField(
                                  controller: searchController,
                                  onChanged: onSearchChanged,
                                ),
                              ),
                              const SizedBox(height: 20),
                              const _HeroAuthArea(),
                              const Spacer(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeTopBar extends StatelessWidget {
  const _HomeTopBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: _deepBlue,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _deepBlue.withValues(alpha: 0.16),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Image.network(
            'https://blueshirtskw.com/wp-content/uploads/2024/01/Artboard-1@300x-8.png',
            height: 46,
            width: 74,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Text(
              'Blue Shirt',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const Spacer(),
          if (MediaQuery.sizeOf(context).width >= 920) ...[
            _TopNavButton(
              text: 'الرئيسية',
              onTap: () => Navigator.pushReplacement(
                context,
                bluePageRoute(const HomePage()),
              ),
            ),
            _TopNavButton(
              text: 'البث المباشر',
              accent: true,
              onTap: () =>
                  Navigator.push(context, bluePageRoute(const BroadcastPage())),
            ),
            _TopNavMenu(
              text: 'محتوى المنصة',
              entries: [
                _TopMenuEntry('الأخبار الرياضية', const NewsPage()),
                _TopMenuEntry('الاتحادات الرياضية', const UnionsPage()),
                _TopMenuEntry('الأندية الرياضية', const ClubsPage()),
                _TopMenuEntry('مراكز الشباب', const YouthCenterPage()),
                _TopMenuEntry('اللجنة الأولمبية', const OlympicCommitteePage()),
                _TopMenuEntry(
                  'اللجنة البارالمبية',
                  const ParalympicCommitteePage(),
                ),
                _TopMenuEntry('الرياضة في الكويت', const KuwaitSportsPage()),
                _TopMenuEntry(
                  'الأكاديميات و الأندية الخاصة',
                  const AcademiesPrivateClubsPage(),
                ),
              ],
            ),
            _TopNavMenu(
              text: 'المتاجر',
              entries: [
                _TopMenuEntry('Blue Store', const BlueStorePage()),
                _TopMenuEntry('Blue Stock', const BlueStockPage()),
              ],
            ),
            _TopNavButton(
              text: 'حسابي',
              onTap: () =>
                  Navigator.push(context, bluePageRoute(const AccountPage())),
            ),
          ],
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.13),
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white.withValues(alpha: 0.42)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            onPressed: () => _openRegistrationOrWelcome(context),
            child: const Text('التسجيل الآن'),
          ),
        ],
      ),
    );
  }
}

class _TopNavButton extends StatefulWidget {
  final String text;
  final bool accent;
  final VoidCallback onTap;

  const _TopNavButton({
    required this.text,
    required this.onTap,
    this.accent = false,
  });

  @override
  State<_TopNavButton> createState() => _TopNavButtonState();
}

class _TopNavButtonState extends State<_TopNavButton> {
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: _hovered
                ? Colors.white.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.accent) ...[
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF3B57),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                widget.text,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopNavMenu extends StatefulWidget {
  final String text;
  final List<_TopMenuEntry> entries;

  const _TopNavMenu({required this.text, required this.entries});

  @override
  State<_TopNavMenu> createState() => _TopNavMenuState();
}

class _TopNavMenuState extends State<_TopNavMenu> {
  final _controller = MenuController();
  bool _hovered = false;
  Future<void> _closeSoon() async {
    await Future<void>.delayed(const Duration(milliseconds: 160));
    if (!mounted || _hovered) return;
    _controller.close();
  }

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      controller: _controller,
      alignmentOffset: const Offset(0, 10),
      style: MenuStyle(
        backgroundColor: const WidgetStatePropertyAll(Colors.white),
        elevation: const WidgetStatePropertyAll(14),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      menuChildren: [
        MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) {
            setState(() => _hovered = false);
            _closeSoon();
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final entry in widget.entries)
                MenuItemButton(
                  onPressed: () {
                    _controller.close();
                    Navigator.push(context, bluePageRoute(entry.page));
                  },
                  child: SizedBox(
                    width: 230,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        entry.title,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          color: _deepBlue,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
      child: MouseRegion(
        onEnter: (_) {
          setState(() => _hovered = true);
          _controller.open();
        },
        onExit: (_) {
          setState(() => _hovered = false);
          _closeSoon();
        },
        child: InkWell(
          onTap: () =>
              _controller.isOpen ? _controller.close() : _controller.open(),
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: _hovered
                  ? Colors.white.withValues(alpha: 0.12)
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
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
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

class _TopMenuEntry {
  final String title;
  final Widget page;

  const _TopMenuEntry(this.title, this.page);
}

class _HeroPill extends StatelessWidget {
  const _HeroPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.26)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_done_rounded, color: _electricCyan, size: 17),
          SizedBox(width: 6),
          Text(
            'منصة بلو شيرت',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroSearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _HeroSearchField({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: const TextStyle(color: _ink, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        hintText: 'ابحث عن صفحة...',
        hintStyle: const TextStyle(color: Color(0xFF7C8B99)),
        prefixIcon: const Icon(Icons.search, color: _royalBlue),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 15,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.72)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: _electricCyan, width: 2),
        ),
      ),
    );
  }
}

class _HeroAuthArea extends StatelessWidget {
  const _HeroAuthArea();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: AuthRoutingService().authStateChanges,
      builder: (context, authSnapshot) {
        final user = authSnapshot.data?.session?.user;
        if (user == null) {
          return _signedOutButtons(context);
        }

        return FutureBuilder<UserRoleSession?>(
          future: AuthRoutingService().currentSession(),
          builder: (context, sessionSnapshot) {
            final displayName =
                sessionSnapshot.data?.displayName.trim().isNotEmpty == true
                ? sessionSnapshot.data!.displayName.trim()
                : user.userMetadata?['display_name']
                          ?.toString()
                          .trim()
                          .isNotEmpty ==
                      true
                ? user.userMetadata!['display_name'].toString().trim()
                : 'بك';

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white.withValues(alpha: 0.34)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.verified_user_rounded, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    displayName == 'بك'
                        ? 'مرحباً بك'
                        : 'مرحباً يا $displayName',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _signedOutButtons(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: [
        _HeroButton(
          label: 'سجل الآن',
          icon: Icons.person_add,
          filled: true,
          onTap: () {
            Navigator.push(
              context,
              bluePageRoute(const AccountTypeSelectionPage()),
            );
          },
        ),
        _HeroButton(
          label: 'تسجيل الدخول',
          icon: Icons.login,
          filled: false,
          onTap: () {
            Navigator.push(context, bluePageRoute(const LoginPage()));
          },
        ),
      ],
    );
  }
}

class _HeroButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  const _HeroButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  @override
  State<_HeroButton> createState() => _HeroButtonState();
}

class _HeroButtonState extends State<_HeroButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final background = widget.filled ? _royalBlue : Colors.white10;
    final foreground = Colors.white;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.04 : 1,
        duration: const Duration(milliseconds: 180),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(30),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: widget.filled
                    ? _electricCyan.withValues(alpha: 0.28)
                    : Colors.white.withValues(alpha: 0.72),
                width: 1.4,
              ),
              boxShadow: _hovered
                  ? [
                      BoxShadow(
                        color: _electricCyan.withValues(alpha: 0.24),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ]
                  : [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.icon, color: foreground, size: 20),
                const SizedBox(width: 8),
                Text(
                  widget.label,
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w700,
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

Future<bool> _openRegistrationOrWelcome(BuildContext context) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) {
    Navigator.push(context, bluePageRoute(const AccountTypeSelectionPage()));
    return true;
  }

  var displayName = '';
  try {
    final session = await AuthRoutingService().currentSession();
    displayName = session?.displayName.trim() ?? '';
  } catch (_) {
    displayName = '';
  }

  if (displayName.isEmpty) {
    displayName =
        user.userMetadata?['display_name']?.toString().trim() ??
        user.email?.split('@').first.trim() ??
        '';
  }

  if (!context.mounted) return false;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        displayName.isEmpty
            ? 'مرحباً، انت مسجل بالفعل على بلو شيرت'
            : 'مرحباً $displayName، انت مسجل بالفعل على بلو شيرت',
      ),
      behavior: SnackBarBehavior.floating,
    ),
  );
  return false;
}

class _AboutSection extends StatefulWidget {
  const _AboutSection();

  @override
  State<_AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends State<_AboutSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final isWebLayout = MediaQuery.sizeOf(context).width >= 900;
    return Container(
      color: _pageShell,
      padding: EdgeInsets.fromLTRB(16, isWebLayout ? 34 : 24, 16, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isWebLayout ? 1260 : 1060),
          child: Container(
            padding: EdgeInsets.all(isWebLayout ? 24 : 18),
            decoration: BoxDecoration(
              color: _deepBlue,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: _deepBlue.withValues(alpha: 0.18),
                  blurRadius: 30,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 24, 18, 18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Color(0xFF2A6AD3), Color(0xFF105DB5)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 760;
                  final textBlock = Column(
                    crossAxisAlignment: wide
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.center,
                    children: [
                      _SectionTitle(
                        title: 'من نحن',
                        light: true,
                        alignStart: wide,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'انضم الى التطبيق الرياضي الأكبر في الكويت المتفرع من المنصه الخليجية الكبرى , حيث يمكنك مشاهدة المباريات و متابعه أخبار الدوريات و التسجيل و الاطلاع على اللاعبين و المدربين و الحكام و جميع الاداريين الرياضين بكل سهوله',
                        textAlign: wide ? TextAlign.start : TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          height: 1.85,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      AnimatedCrossFade(
                        firstChild: const SizedBox.shrink(),
                        secondChild: Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: Text(
                            'بلو شيرت هو أول تطبيق رياضي شامل في الكويت، يهدف إلى جمع جميع الاتحادات والأندية والمراكز الشبابية في مكان واحد. رسالتنا هي تعزيز الشفافية، وسهولة الوصول، وزيادة الحماس في الساحة الرياضية الكويتية من خلال توفير مركز موحد للأخبار، والجداول، والبث المباشر، والتحديثات الرسمية من مختلف الهيئات الرياضية في البلاد.\n\nسواء كنت مشجعاً، لاعباً، مدرباً، أو مسؤولاً، فإن بلو شيرت يقدم لك الأدوات والمعلومات التي تبقيك على اتصال دائم بالرياضة الكويتية على جميع المستويات، من القاعدة الشعبية إلى المنافسات النخبوية.\n\nنفخر بشراكتنا مع الاتحادات الوطنية، واللجنتين الأولمبية والبارالمبية، والأندية المحلية لضمان محتوى دقيق ومحدث. مع بلو شيرت، أصبح للرياضة الكويتية بيت رقمي موحد.',
                            textAlign: wide
                                ? TextAlign.start
                                : TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  height: 1.85,
                                  color: Colors.white.withValues(alpha: 0.86),
                                ),
                          ),
                        ),
                        crossFadeState: _expanded
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        duration: const Duration(milliseconds: 260),
                        sizeCurve: Curves.easeOutCubic,
                      ),
                      const SizedBox(height: 18),
                      Align(
                        alignment: wide
                            ? Alignment.centerRight
                            : Alignment.center,
                        child: FilledButton.icon(
                          onPressed: () =>
                              setState(() => _expanded = !_expanded),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF1D9BFF),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: Icon(
                            _expanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                          ),
                          label: Text(_expanded ? 'عرض أقل' : 'اقرأ المزيد'),
                        ),
                      ),
                    ],
                  );

                  final logo = Container(
                    height: wide ? (isWebLayout ? 230 : 190) : 130,
                    width: wide ? (isWebLayout ? 230 : 190) : 130,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _electricCyan.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Image.network(
                      'https://blueshirtskw.com/wp-content/uploads/2024/01/Artboard-1@300x-8.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.sports_soccer_rounded,
                        color: Colors.white,
                        size: 64,
                      ),
                    ),
                  );

                  if (!wide) {
                    return Column(
                      children: [logo, const SizedBox(height: 18), textBlock],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(flex: 7, child: textBlock),
                      const SizedBox(width: 26),
                      Expanded(flex: 3, child: Center(child: logo)),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlatformGrid extends StatelessWidget {
  final List<_PlatformItem> items;

  const _PlatformGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _pageShell,
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 34),
      child: Column(
        children: [
          const _SectionTitle(title: 'محتوى المنصة'),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              if (width >= 900) {
                return _WebPlatformShowcase(items: items);
              }

              final columns = width >= 1040
                  ? 4
                  : width >= 720
                  ? 3
                  : 2;

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: width >= 720 ? 0.86 : 0.75,
                ),
                itemBuilder: (context, index) {
                  return _PlatformCard(item: items[index]);
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _WebPlatformShowcase extends StatelessWidget {
  final List<_PlatformItem> items;

  const _WebPlatformShowcase({required this.items});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1280),
        child: Container(
          padding: const EdgeInsets.fromLTRB(38, 38, 38, 42),
          decoration: BoxDecoration(
            color: const Color(0xFFE5E5E5).withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(0),
            border: Border.symmetric(
              vertical: BorderSide(
                color: Colors.black.withValues(alpha: 0.08),
                width: 1.2,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.20),
                blurRadius: 34,
                offset: const Offset(0, 14),
              ),
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.70),
                blurRadius: 24,
                offset: const Offset(0, -8),
              ),
            ],
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 24,
              mainAxisSpacing: 38,
              childAspectRatio: 0.80,
            ),
            itemBuilder: (context, index) {
              return _WebPlatformCard(item: items[index]);
            },
          ),
        ),
      ),
    );
  }
}

class _WebPlatformCard extends StatefulWidget {
  final _PlatformItem item;

  const _WebPlatformCard({required this.item});

  @override
  State<_WebPlatformCard> createState() => _WebPlatformCardState();
}

class _WebPlatformCardState extends State<_WebPlatformCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.035 : 1,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _hovered ? -8 : 0, 0),
          decoration: BoxDecoration(
            color: _brandBlue,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _hovered
                  ? _electricCyan.withValues(alpha: 0.85)
                  : Colors.white.withValues(alpha: 0.08),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: _hovered
                    ? _royalBlue.withValues(alpha: 0.34)
                    : Colors.black.withValues(alpha: 0.20),
                blurRadius: _hovered ? 30 : 18,
                offset: Offset(0, _hovered ? 18 : 10),
              ),
            ],
          ),
          child: InkWell(
            onTap: () async {
              if (widget.item.requiresSignedOut) {
                final opened = await _openRegistrationOrWelcome(context);
                if (!opened) return;
                return;
              }

              Navigator.push(context, bluePageRoute(widget.item.page));
            },
            borderRadius: BorderRadius.circular(20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [
                            _royalBlue.withValues(alpha: 0.96),
                            _brandBlue,
                            const Color(0xFF0648A8),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(0.18, -0.48),
                          radius: 0.9,
                          colors: [
                            Colors.white.withValues(
                              alpha: _hovered ? 0.18 : 0.08,
                            ),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 28, 18, 28),
                    child: Column(
                      children: [
                        const Spacer(flex: 1),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          height: _hovered ? 210 : 190,
                          width: _hovered ? 210 : 190,
                          padding: EdgeInsets.zero,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: _PlatformItemImage(
                            item: widget.item,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const Spacer(flex: 4),
                        Text(
                          widget.item.title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            height: 1.35,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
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

class _PlatformItemImage extends StatelessWidget {
  final _PlatformItem item;
  final BoxFit fit;

  const _PlatformItemImage({required this.item, required this.fit});

  @override
  Widget build(BuildContext context) {
    final path = item.imageUrl;
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallbackIcon(),
      );
    }

    return Image.network(
      path,
      fit: fit,
      errorBuilder: (_, __, ___) => _fallbackIcon(),
    );
  }

  Widget _fallbackIcon() {
    return Container(
      color: _softBlue,
      alignment: Alignment.center,
      child: Icon(item.icon, color: _brandBlue, size: 42),
    );
  }
}

class _PlatformCard extends StatefulWidget {
  final _PlatformItem item;

  const _PlatformCard({required this.item});

  @override
  State<_PlatformCard> createState() => _PlatformCardState();
}

class _PlatformCardState extends State<_PlatformCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        scale: _hovered ? 1.035 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _hovered ? -6 : 0, 0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _hovered
                  ? _electricCyan
                  : _royalBlue.withValues(alpha: 0.12),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: _hovered
                    ? _royalBlue.withValues(alpha: 0.24)
                    : _deepBlue.withValues(alpha: 0.10),
                blurRadius: _hovered ? 28 : 18,
                offset: Offset(0, _hovered ? 12 : 7),
              ),
            ],
          ),
          child: InkWell(
            onTap: () async {
              if (widget.item.requiresSignedOut) {
                final opened = await _openRegistrationOrWelcome(context);
                if (!opened) return;
                return;
              }

              Navigator.push(context, bluePageRoute(widget.item.page));
            },
            borderRadius: BorderRadius.circular(20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 6,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(
                          color: Colors.white,
                          padding: const EdgeInsets.all(16),
                          child: _PlatformItemImage(
                            item: widget.item,
                            fit: BoxFit.contain,
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.22),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 5,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [Colors.white, Color(0xFFF3F8FE)],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              height: 34,
                              width: 34,
                              decoration: BoxDecoration(
                                color: _royalBlue,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                widget.item.icon,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.item.title,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: _deepBlue,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Expanded(
                              child: Text(
                                widget.item.subtitle,
                                textAlign: TextAlign.center,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  height: 1.35,
                                  color: Color(0xFF5E7182),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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

class _StatsSection extends StatelessWidget {
  const _StatsSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 34),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [_deepBlue, _royalBlue],
        ),
      ),
      child: Column(
        children: [
          const _SectionTitle(title: 'المسجلين في بلوشيرت', light: true),
          const SizedBox(height: 18),
          StreamBuilder<Map<String, dynamic>>(
            stream: _registrationStatsStream(),
            builder: (context, snapshot) {
              return _StatsGrid(counts: snapshot.data ?? const {});
            },
          ),
        ],
      ),
    );
  }

  Stream<Map<String, dynamic>> _registrationStatsStream() {
    return Stream<Object?>.periodic(
      const Duration(seconds: 8),
    ).startWith(null).asyncMap((_) async {
      try {
        final data = await Supabase.instance.client.rpc('registration_stats');
        if (data is Map) return data.cast<String, dynamic>();
      } catch (_) {
        return <String, dynamic>{};
      }
      return <String, dynamic>{};
    });
  }
}

class _StatsGrid extends StatelessWidget {
  final Map<String, dynamic> counts;

  const _StatsGrid({required this.counts});

  @override
  Widget build(BuildContext context) {
    final stats = [
      _StatItem(
        'لاعب',
        _formatStatValue(counts['players']),
        Icons.sports_soccer,
      ),
      _StatItem('مدرب', _formatStatValue(counts['coaches']), Icons.sports),
      _StatItem('حكم', _formatStatValue(counts['referees']), Icons.rule),
      _StatItem(
        'إداري',
        _formatStatValue(counts['clubAdmins']),
        Icons.manage_accounts,
      ),
      _StatItem(
        'زائر',
        _formatStatValue(counts['visitors']),
        Icons.visibility_rounded,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final desktop = width >= 900;
        final tablet = width >= 640 && width < 900;
        if (!desktop && !tablet && stats.length == 5) {
          return Column(
            children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 4,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.45,
                ),
                itemBuilder: (context, index) => _StatBox(item: stats[index]),
              ),
              const SizedBox(height: 10),
              FractionallySizedBox(
                widthFactor: 0.5,
                child: AspectRatio(
                  aspectRatio: 1.45,
                  child: _StatBox(item: stats.last),
                ),
              ),
            ],
          );
        }

        final columns = desktop ? 5 : 3;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: stats.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: width >= 900 ? 1.25 : 1.45,
          ),
          itemBuilder: (context, index) => _StatBox(item: stats[index]),
        );
      },
    );
  }

  String _formatStatValue(Object? value) {
    final count = value is num ? value.toInt() : 0;
    return count.toString();
  }
}

class _StatBox extends StatelessWidget {
  final _StatItem item;

  const _StatBox({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(item.icon, color: _electricCyan, size: 24),
          const SizedBox(height: 6),
          Text(
            item.value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

extension _StartWith<T> on Stream<T> {
  Stream<T> startWith(T value) async* {
    yield value;
    yield* this;
  }
}

class _SearchResultsList extends StatelessWidget {
  final List<SearchResult> searchResults;
  final VoidCallback onResultOpened;

  const _SearchResultsList({
    required this.searchResults,
    required this.onResultOpened,
  });

  @override
  Widget build(BuildContext context) {
    final groups = <_SearchResultGroup>[
      _SearchResultGroup(
        title: 'صفحات التطبيق',
        icon: Icons.apps_rounded,
        results: _resultsOfType(SearchResultType.page),
      ),
      _SearchResultGroup(
        title: 'البروفايلات',
        icon: Icons.badge_rounded,
        results: _resultsOfType(SearchResultType.profile),
      ),
      _SearchResultGroup(
        title: 'الأندية',
        icon: Icons.shield_rounded,
        results: _resultsOfType(SearchResultType.club),
      ),
      _SearchResultGroup(
        title: 'الاتحادات',
        icon: Icons.account_balance_rounded,
        results: _resultsOfType(SearchResultType.federation),
      ),
    ].where((group) => group.results.isNotEmpty).toList();

    return Container(
      color: _pageShell,
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(title: 'نتائج البحث (${searchResults.length})'),
          const SizedBox(height: 16),
          ...groups.expand((group) sync* {
            yield _SearchGroupHeader(group: group);
            yield const SizedBox(height: 10);
            for (final result in group.results) {
              yield _SearchResultTile(result: result, onOpened: onResultOpened);
            }
            yield const SizedBox(height: 12);
          }),
        ],
      ),
    );
  }

  List<SearchResult> _resultsOfType(SearchResultType type) {
    return searchResults.where((result) => result.type == type).toList();
  }
}

class _SearchResultGroup {
  final String title;
  final IconData icon;
  final List<SearchResult> results;

  const _SearchResultGroup({
    required this.title,
    required this.icon,
    required this.results,
  });
}

class _SearchGroupHeader extends StatelessWidget {
  final _SearchResultGroup group;

  const _SearchGroupHeader({required this.group});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: _brandBlue.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(group.icon, color: _brandBlue, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            group.title,
            style: const TextStyle(
              color: _deepBlue,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: _brandBlue.withValues(alpha: 0.14)),
          ),
          child: Text(
            '${group.results.length}',
            style: const TextStyle(
              color: _deepBlue,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  final SearchResult result;
  final VoidCallback onOpened;

  const _SearchResultTile({required this.result, required this.onOpened});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _royalBlue.withValues(alpha: 0.10)),
        boxShadow: [
          BoxShadow(
            color: _deepBlue.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: _brandBlue.withValues(alpha: 0.10),
          child: Icon(result.icon, color: _brandBlue),
        ),
        title: Text(
          result.title,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        subtitle: result.subtitle.isEmpty
            ? null
            : Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(result.subtitle),
              ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (result.badge.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: _electricCyan.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  result.badge,
                  style: const TextStyle(
                    color: _deepBlue,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_left),
          ],
        ),
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
          onOpened();
          Navigator.push(context, bluePageRoute(result.page));
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final bool light;
  final bool alignStart;

  const _SectionTitle({
    required this.title,
    this.light = false,
    this.alignStart = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignStart
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: light ? Colors.white : _deepBlue,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 70,
          height: 4,
          decoration: BoxDecoration(
            color: _brandBlue,
            gradient: light
                ? const LinearGradient(colors: [_electricCyan, Colors.white])
                : null,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ],
    );
  }
}

class _PlatformItem {
  final String title;
  final String subtitle;
  final String imageUrl;
  final IconData icon;
  final Widget page;
  final bool requiresSignedOut;

  const _PlatformItem({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.icon,
    required this.page,
    this.requiresSignedOut = false,
  });
}

class _StatItem {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem(this.label, this.value, this.icon);
}

const _platformItems = [
  _PlatformItem(
    title: 'الأندية',
    subtitle: 'بيانات الأندية والفرق الرياضية.',
    imageUrl: 'assets/home_boxes/clubs.png',
    icon: Icons.sports_soccer,
    page: ClubsPage(),
  ),
  _PlatformItem(
    title: 'الاتحادات',
    subtitle: 'صفحات الاتحادات الرياضية ومعلوماتها.',
    imageUrl: 'assets/home_boxes/federations.webp',
    icon: Icons.groups,
    page: UnionsPage(),
  ),
  _PlatformItem(
    title: 'الأخبار',
    subtitle: 'آخر الأخبار الرياضية المحلية.',
    imageUrl: 'assets/home_boxes/news.webp',
    icon: Icons.newspaper,
    page: NewsPage(),
  ),
  _PlatformItem(
    title: 'البث',
    subtitle: 'متابعة البث والمحتوى المرئي.',
    imageUrl: 'assets/home_boxes/live.webp',
    icon: Icons.live_tv,
    page: BroadcastPage(),
  ),
  _PlatformItem(
    title: 'مركز الشباب',
    subtitle: 'أنشطة ومبادرات الشباب الرياضي.',
    imageUrl: 'assets/home_boxes/youth_centers.webp',
    icon: Icons.sports_gymnastics,
    page: YouthCenterPage(),
  ),
  _PlatformItem(
    title: 'اللجنة الأولمبية',
    subtitle: 'أخبار وبيانات اللجنة الأولمبية.',
    imageUrl: 'assets/home_boxes/olympic.webp',
    icon: Icons.emoji_events,
    page: OlympicCommitteePage(),
  ),
  _PlatformItem(
    title: 'اللجنة البارالمبية',
    subtitle: 'رياضات وإنجازات أصحاب الهمم.',
    imageUrl: 'assets/home_boxes/paralympic.webp',
    icon: Icons.accessible_forward,
    page: ParalympicCommitteePage(),
  ),
  _PlatformItem(
    title: 'الرياضة في الكويت',
    subtitle: 'واجهة للرياضة الكويتية وتاريخها.',
    imageUrl: 'assets/home_boxes/kuwait_sports.webp',
    icon: Icons.flag,
    page: KuwaitSportsPage(),
  ),
  _PlatformItem(
    title: 'Blue Stock',
    subtitle: 'مساحة أرشيف ومحتوى رياضي.',
    imageUrl: 'assets/home_boxes/blue_stock.webp',
    icon: Icons.bookmark,
    page: BlueStockPage(),
  ),
  _PlatformItem(
    title: 'Blue Store',
    subtitle: 'متجر المنتجات الرياضية.',
    imageUrl: 'assets/home_boxes/blue_store.webp',
    icon: Icons.store,
    page: BlueStorePage(),
  ),
  _PlatformItem(
    title: 'الأكاديميات و الأنديه الخاصة',
    subtitle: 'الأكاديميات والجهات الرياضية الخاصة.',
    imageUrl: 'assets/home_boxes/academies.webp',
    icon: Icons.school,
    page: AcademiesPrivateClubsPage(),
  ),
  _PlatformItem(
    title: 'تسجيل حساب',
    subtitle: 'انضم كلاعب، مدرب، حكم أو إداري.',
    imageUrl: 'https://blueshirtskw.com/wp-content/uploads/2025/11/player.png',
    icon: Icons.person_add,
    page: AccountTypeSelectionPage(),
    requiresSignedOut: true,
  ),
];
