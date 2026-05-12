import 'package:flutter/material.dart';

import '../services/club_content_service.dart';
import '../services/federation_content_service.dart';
import '../services/supabase_reference_service.dart';
import 'affiliated_entities_page.dart';
import 'board_members_page.dart';
import 'clubs/club_data.dart';
import 'clubs/club_routes.dart';
import 'organization_tables_page.dart';
import '../widgets/app_navigation_drawer.dart';

const _brandBlue = Color(0xFF0C75BC);
const _deepBlue = Color(0xFF064C86);
const _pageBackground = Color(0xFFF4F8FB);

String _normalizeArabicSearch(String value) {
  return value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '')
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .replaceAll('٠', '0')
      .replaceAll('١', '1')
      .replaceAll('٢', '2')
      .replaceAll('٣', '3')
      .replaceAll('٤', '4')
      .replaceAll('٥', '5')
      .replaceAll('٦', '6')
      .replaceAll('٧', '7')
      .replaceAll('٨', '8')
      .replaceAll('٩', '9')
      .replaceAll(RegExp(r'\s+'), ' ');
}

class ClubsPage extends StatefulWidget {
  const ClubsPage({super.key});

  @override
  State<ClubsPage> createState() => _ClubsPageState();
}

class _ClubsPageState extends State<ClubsPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final SupabaseReferenceService _referenceService = SupabaseReferenceService();
  List<Club> _clubs = clubs;
  String _searchQuery = '';

  List<Club> get _filteredClubs {
    final query = _normalizeArabicSearch(_searchQuery);
    if (query.isEmpty) return _clubs;

    return _clubs.where((club) {
      final title = _normalizeArabicSearch(club.title);
      final category = _normalizeArabicSearch(club.category);
      return title.contains(query) || category.contains(query);
    }).toList();
  }

  void _scrollToClubs() {
    _scrollController.animateTo(
      520,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadClubs();
  }

  Future<void> _loadClubs() async {
    try {
      final remoteClubs = await _referenceService.fetchClubs();
      if (!mounted || remoteClubs.isEmpty) return;
      setState(() => _clubs = remoteClubs);
    } catch (_) {
      // Keep the bundled reference data available if Supabase is unreachable.
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        backgroundColor: _pageBackground,
        body: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverAppBar(
              leading: const AppHeaderButton(),
              pinned: true,
              expandedHeight: 430,
              backgroundColor: _deepBlue,
              foregroundColor: Colors.white,
              title: const Text('الأندية الرياضية'),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [_deepBlue, _brandBlue],
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: _deepBlue.withValues(alpha: 0.18),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.center,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(22, 74, 22, 28),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 980),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  'assets/home_boxes/clubs.png',
                                  height: 74,
                                  fit: BoxFit.contain,
                                ),
                                const SizedBox(height: 18),
                                const Text(
                                  'الأندية الرياضية الكويتية',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 31,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'دليل شامل للأندية الرياضية والمتخصصة في دولة الكويت',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    height: 1.7,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'استعرض الأندية المعتمدة وتابع صفحاتها ومعلوماتها لاحقاً',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 15,
                                    height: 1.7,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                _HeroExploreButton(onTap: _scrollToClubs),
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
            SliverToBoxAdapter(
              child: _ClubsIntro(
                controller: _searchController,
                query: _searchQuery,
                resultCount: _filteredClubs.length,
                totalCount: _clubs.length,
                onChanged: (value) => setState(() => _searchQuery = value),
                onClear: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 34),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
                  final filteredClubs = _filteredClubs;
                  if (filteredClubs.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: _EmptyClubSearchState(),
                    );
                  }

                  final width = constraints.crossAxisExtent;
                  final columns = width >= 1100
                      ? 5
                      : width >= 850
                      ? 4
                      : width >= 620
                      ? 3
                      : 2;

                  return SliverGrid(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return _ClubCard(club: filteredClubs[index]);
                    }, childCount: filteredClubs.length),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.78,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroExploreButton extends StatefulWidget {
  final VoidCallback onTap;

  const _HeroExploreButton({required this.onTap});

  @override
  State<_HeroExploreButton> createState() => _HeroExploreButtonState();
}

class _HeroExploreButtonState extends State<_HeroExploreButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.04 : 1,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(32),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: _hovered ? 0.22 : 0.14),
                  blurRadius: _hovered ? 24 : 16,
                  offset: Offset(0, _hovered ? 12 : 8),
                ),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'استكشف الأندية',
                  style: TextStyle(
                    color: _brandBlue,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.keyboard_arrow_down_rounded, color: _brandBlue),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ClubsIntro extends StatelessWidget {
  final TextEditingController controller;
  final String query;
  final int resultCount;
  final int totalCount;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _ClubsIntro({
    required this.controller,
    required this.query,
    required this.resultCount,
    required this.totalCount,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(18, 28, 18, 6),
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: Text(
              'اكتشف الأندية الرياضية في الكويت في مكان واحد. هذه الصفحة مهيأة لتكون دليلاً رقمياً منظماً للأندية العامة والمتخصصة، ومع إضافة الشعارات لاحقاً ستظهر كل بطاقة بهويتها الرسمية.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: const Color(0xFF263845),
                height: 1.8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 26),
          const Text(
            'الأندية الرياضية في الكويت',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _deepBlue,
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            query.trim().isEmpty
                ? '$totalCount نادي وجهة رياضية'
                : '$resultCount نتيجة بحث',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF647887),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'ابحث عن اسم النادي',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: query.trim().isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'مسح البحث',
                        onPressed: onClear,
                        icon: const Icon(Icons.close_rounded),
                      ),
                filled: true,
                fillColor: const Color(0xFFF8FBFE),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFD9E8F2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFD9E8F2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _brandBlue, width: 1.6),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyClubSearchState extends StatelessWidget {
  const _EmptyClubSearchState();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1EDF5)),
      ),
      child: const Column(
        children: [
          Icon(Icons.search_off_rounded, color: _brandBlue, size: 46),
          SizedBox(height: 10),
          Text(
            'لا توجد أندية مطابقة للبحث',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _deepBlue,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _ClubCard extends StatefulWidget {
  final Club club;

  const _ClubCard({required this.club});

  @override
  State<_ClubCard> createState() => _ClubCardState();
}

class _ClubCardState extends State<_ClubCard> {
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
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: _hovered ? _brandBlue : const Color(0xFFE1EDF5),
              width: 1.3,
            ),
            boxShadow: [
              BoxShadow(
                color: (_hovered ? _brandBlue : Colors.black).withValues(
                  alpha: _hovered ? 0.20 : 0.07,
                ),
                blurRadius: _hovered ? 24 : 14,
                offset: Offset(0, _hovered ? 14 : 8),
              ),
            ],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => clubPageFor(widget.club.id)),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7FBFE),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: widget.club.hasLogo
                          ? Image.asset(
                              widget.club.logoAsset,
                              fit: BoxFit.contain,
                            )
                          : const Icon(
                              Icons.shield_rounded,
                              color: _brandBlue,
                              size: 56,
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.club.title,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _deepBlue,
                      fontWeight: FontWeight.w900,
                      fontSize: 14.5,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _FoundedBadge(year: widget.club.foundedYear),
                  const SizedBox(height: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: _hovered ? _brandBlue : const Color(0xFFEAF5FC),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      'عرض الصفحة',
                      style: TextStyle(
                        color: _hovered ? Colors.white : _brandBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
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

class ClubDetailPage extends StatelessWidget {
  final Club club;
  final ClubContentService _contentService;

  ClubDetailPage({
    super.key,
    required this.club,
    ClubContentService? contentService,
  }) : _contentService = contentService ?? ClubContentService();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        backgroundColor: _pageBackground,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              leading: const AppBackButton(),
              pinned: true,
              expandedHeight: 300,
              backgroundColor: _deepBlue,
              foregroundColor: Colors.white,
              title: Text(club.title),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [_deepBlue, _brandBlue],
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 58, 22, 26),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            height: 112,
                            width: 112,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(26),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.18),
                                  blurRadius: 24,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: club.hasLogo
                                ? Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Image.asset(
                                      club.logoAsset,
                                      fit: BoxFit.contain,
                                    ),
                                  )
                                : const Icon(
                                    Icons.shield_rounded,
                                    color: _brandBlue,
                                    size: 62,
                                  ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            club.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _FoundedBadge(
                            year: club.foundedYear,
                            foreground: _deepBlue,
                            background: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: StreamBuilder<ClubPublicContent>(
                stream: _contentService.watchContent(
                  clubId: club.id,
                  fallbackTitle: club.title,
                ),
                initialData: ClubPublicContent.defaults(club.title),
                builder: (context, snapshot) {
                  final content =
                      snapshot.data ?? ClubPublicContent.defaults(club.title);

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 22, 16, 34),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 920),
                        child: Column(
                          children: [
                            _DetailPanel(
                              title: 'نبذة عن النادي',
                              icon: Icons.info_outline_rounded,
                              child: Text(
                                content.description,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(
                                      height: 1.8,
                                      color: const Color(0xFF263845),
                                    ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            _ClubMembershipSection(content: content),
                            const SizedBox(height: 14),
                            _ClubGallerySection(club: club, content: content),
                            const SizedBox(height: 14),
                            _ClubActionsSection(club: club),
                            const SizedBox(height: 14),
                            _ClubContactSection(content: content),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClubMembershipSection extends StatelessWidget {
  final ClubPublicContent content;

  const _ClubMembershipSection({required this.content});

  @override
  Widget build(BuildContext context) {
    return _DetailPanel(
      title: 'عضو في',
      icon: Icons.verified_rounded,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FBFE),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE1EDF5)),
            ),
            child: content.membershipImageUrl == null
                ? const Text(
                    'سيتم إضافة صورة العضويات لاحقاً',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _brandBlue,
                      fontWeight: FontWeight.w800,
                    ),
                  )
                : Image.network(
                    content.membershipImageUrl!,
                    fit: BoxFit.contain,
                  ),
          ),
        ),
      ),
    );
  }
}

class _ClubGallerySection extends StatelessWidget {
  final Club club;
  final ClubPublicContent content;

  const _ClubGallerySection({required this.club, required this.content});

  @override
  Widget build(BuildContext context) {
    final galleryItems = content.galleryImages.isEmpty
        ? [
            _GalleryItem(
              icon: Icons.sports_rounded,
              title: 'مشاركات ${club.title}',
              subtitle: 'مساحة لصور المشاركات واللقطات الرسمية',
              colors: const [Color(0xFF0C75BC), Color(0xFF064C86)],
            ),
            const _GalleryItem(
              icon: Icons.emoji_events_rounded,
              title: 'البطولات والفعاليات',
              subtitle: 'لقطات من البطولات والنهائيات والفعاليات',
              colors: [Color(0xFF146C94), Color(0xFF19A7CE)],
            ),
            const _GalleryItem(
              icon: Icons.groups_rounded,
              title: 'الفريق واللاعبون',
              subtitle: 'صور الفريق واللاعبين المسجلين',
              colors: [Color(0xFF1D267D), Color(0xFF5C469C)],
            ),
          ]
        : [
            for (final image in content.galleryImages)
              _GalleryItem(
                icon: Icons.photo_rounded,
                title: image.title.trim().isEmpty
                    ? 'صورة من النادي'
                    : image.title,
                subtitle: club.title,
                colors: const [Color(0xFF0C75BC), Color(0xFF064C86)],
                imageUrl: image.url,
              ),
          ];

    return _DetailPanel(
      title: 'معرض الصور',
      icon: Icons.photo_library_rounded,
      child: SizedBox(
        height: 186,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          reverse: true,
          itemCount: galleryItems.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            return _GalleryTile(item: galleryItems[index]);
          },
        ),
      ),
    );
  }
}

class _ClubActionsSection extends StatelessWidget {
  final Club club;

  const _ClubActionsSection({required this.club});

  @override
  Widget build(BuildContext context) {
    return _DetailPanel(
      title: 'محتوى النادي',
      icon: Icons.dashboard_customize_rounded,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 720;
          return GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: isWide ? 3 : 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: isWide ? 1.28 : 1.08,
            children: [
              _ActionTile(
                icon: Icons.groups_3_rounded,
                title: 'مجلس الإدارة',
                subtitle: 'رئيس وأعضاء النادي',
                page: BoardMembersPage(
                  ownerType: 'club',
                  ownerId: club.id,
                  ownerTitle: club.title,
                ),
              ),
              _ActionTile(
                icon: Icons.emoji_events_rounded,
                title: 'الإنجازات',
                subtitle: 'إنجازات وبطولات النادي',
                page: OrganizationAchievementsPage(
                  ownerType: 'club',
                  ownerId: club.id,
                  ownerTitle: club.title,
                ),
              ),
              _ActionTile(
                icon: Icons.shield_rounded,
                title: 'الفريق الأول',
                subtitle: 'قائمة الفريق والبيانات',
                page: _ClubSectionPage(
                  title: 'الفريق الأول',
                  icon: Icons.shield_rounded,
                  description:
                      'هنا سيتم عرض بيانات الفريق الأول وقوائم اللاعبين والأخبار الخاصة بـ ${club.title}.',
                ),
              ),
              _ActionTile(
                icon: Icons.account_tree_rounded,
                title: 'اللجان و الاتحادات',
                subtitle: 'اللجان والجهات المرتبطة',
                page: LinkedFederationsPage(
                  clubId: club.id,
                  clubTitle: club.title,
                ),
              ),
              _ActionTile(
                icon: Icons.article_rounded,
                title: 'القوانين والشعارات',
                subtitle: 'الأنظمة والشعارات الرسمية',
                page: OrganizationDocumentsPage(
                  ownerType: 'club',
                  ownerId: club.id,
                  ownerTitle: club.title,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ClubContactSection extends StatelessWidget {
  final ClubPublicContent content;

  const _ClubContactSection({required this.content});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [_deepBlue, _brandBlue],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: _deepBlue.withValues(alpha: 0.20),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.call_rounded, color: Colors.white),
              SizedBox(width: 8),
              Text(
                'تواصل مع النادي',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 720;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: isWide ? 3 : 1,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: isWide ? 3.2 : 4.6,
                children: [
                  _ContactTile(
                    icon: Icons.language_rounded,
                    title: 'الموقع الإلكتروني',
                    value: _fallback(content.contact.website),
                  ),
                  _ContactTile(
                    icon: Icons.mail_rounded,
                    title: 'البريد الإلكتروني',
                    value: _fallback(content.contact.email),
                  ),
                  _ContactTile(
                    icon: Icons.phone_rounded,
                    title: 'رقم الهاتف',
                    value: _fallback(content.contact.phone),
                  ),
                  _ContactTile(
                    icon: Icons.print_rounded,
                    title: 'الفاكس',
                    value: _fallback(content.contact.fax),
                  ),
                  _ContactTile(
                    icon: Icons.location_on_rounded,
                    title: 'العنوان',
                    value: _fallback(
                      content.contact.address,
                      fallback: 'دولة الكويت',
                    ),
                  ),
                  _ContactTile(
                    icon: Icons.share_rounded,
                    title: 'حسابات التواصل',
                    value: _enabledSocialLabels(content.socials),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DetailPanel extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _DetailPanel({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1EDF5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: _brandBlue),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: _deepBlue,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _GalleryTile extends StatelessWidget {
  final _GalleryItem item;

  const _GalleryTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 252,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: item.colors,
        ),
      ),
      child: Stack(
        children: [
          if (item.imageUrl != null)
            Positioned.fill(
              child: Image.network(
                item.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          if (item.imageUrl != null)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.05),
                      Colors.black.withValues(alpha: 0.64),
                    ],
                  ),
                ),
              ),
            ),
          Positioned(
            left: -18,
            bottom: -24,
            child: Icon(
              item.icon,
              color: Colors.white.withValues(alpha: 0.14),
              size: 132,
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(item.icon, color: Colors.white, size: 32),
                  const SizedBox(height: 10),
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12.5,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget page;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.page,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => page));
        },
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FBFE),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE1EDF5)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF5FC),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: _brandBlue),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _deepBlue,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF647887),
                  fontSize: 11.5,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              const Icon(Icons.arrow_back_rounded, color: _brandBlue, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClubSectionPage extends StatelessWidget {
  final String title;
  final IconData icon;
  final String description;

  const _ClubSectionPage({
    required this.title,
    required this.icon,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _pageBackground,
        appBar: AppBar(
          backgroundColor: _deepBlue,
          foregroundColor: Colors.white,
          title: Text(title),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE1EDF5)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 64,
                      width: 64,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF5FC),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(icon, color: _brandBlue, size: 34),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _deepBlue,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF4E6170),
                        fontSize: 15,
                        height: 1.8,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F8FB),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'سيتم ربط هذه الصفحة بالبيانات الحقيقية لاحقاً.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _brandBlue,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _ContactTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GalleryItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> colors;
  final String? imageUrl;

  const _GalleryItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.colors,
    this.imageUrl,
  });
}

String _fallback(String value, {String fallback = 'سيتم إضافته لاحقاً'}) {
  final text = value.trim();
  return text.isEmpty ? fallback : text;
}

String _enabledSocialLabels(Map<String, FederationSocialLink> socials) {
  final labels = <String>[];
  for (final entry in socials.entries) {
    final link = entry.value;
    if (link.enabled && link.url.trim().isNotEmpty) {
      labels.add(federationSocialLabels[entry.key] ?? entry.key);
    }
  }
  return labels.isEmpty ? 'سيتم إضافتها لاحقاً' : labels.join('، ');
}

class _FoundedBadge extends StatelessWidget {
  final String year;
  final Color foreground;
  final Color background;

  const _FoundedBadge({
    required this.year,
    this.foreground = _brandBlue,
    this.background = const Color(0xFFEAF5FC),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calendar_month_rounded, color: foreground, size: 15),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              'تأسس عام $year',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: foreground,
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
