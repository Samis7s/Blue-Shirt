import 'package:flutter/material.dart';

import '../../widgets/app_navigation_drawer.dart';
import '../federations/federation_detail_page.dart';
import '../federations/standard_federation_sections.dart';
import 'committee_data.dart';

const committeeDeepBlue = Color(0xFF064C86);
const committeeBrandBlue = Color(0xFF075ED1);
const committeePageBg = Color(0xFFF6FAFE);

class CommitteeDetailPage extends StatefulWidget {
  final SportsCommittee committee;

  const CommitteeDetailPage({super.key, required this.committee});

  @override
  State<CommitteeDetailPage> createState() => _CommitteeDetailPageState();
}

class _CommitteeDetailPageState extends State<CommitteeDetailPage> {
  final _journeyKey = GlobalKey();
  final _gamesKey = GlobalKey();
  final _heroesKey = GlobalKey();
  final _clubsKey = GlobalKey();
  final _localKey = GlobalKey();
  final _internationalKey = GlobalKey();

  void _scrollTo(GlobalKey key) {
    final context = key.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      alignment: 0.08,
    );
  }

  @override
  Widget build(BuildContext context) {
    final committee = widget.committee;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        backgroundColor: committeePageBg,
        body: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _CommitteeHero(
                    committee: committee,
                    onLocal: () => _scrollTo(_localKey),
                    onInternational: () => _scrollTo(_internationalKey),
                    onClubs: () => _scrollTo(_clubsKey),
                    onHeroes: () => _scrollTo(_heroesKey),
                    onGames: () => _scrollTo(_gamesKey),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 980),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 28, 16, 42),
                        child: Column(
                          children: [
                            _JourneySection(
                              key: _journeyKey,
                              committee: committee,
                            ),
                            const SizedBox(height: 18),
                            _CommitteeInfoCards(
                              localKey: _localKey,
                              internationalKey: _internationalKey,
                              committee: committee,
                            ),
                            const SizedBox(height: 18),
                            _GamesSection(key: _gamesKey, committee: committee),
                            const SizedBox(height: 18),
                            _HeroesSection(
                              key: _heroesKey,
                              committee: committee,
                            ),
                            const SizedBox(height: 18),
                            _ClubsSection(key: _clubsKey, committee: committee),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const PositionedDirectional(
              top: 16,
              start: 16,
              child: SafeArea(child: AppBackButton()),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommitteeHero extends StatelessWidget {
  final SportsCommittee committee;
  final VoidCallback onLocal;
  final VoidCallback onInternational;
  final VoidCallback onClubs;
  final VoidCallback onHeroes;
  final VoidCallback onGames;

  const _CommitteeHero({
    required this.committee,
    required this.onLocal,
    required this.onInternational,
    required this.onClubs,
    required this.onHeroes,
    required this.onGames,
  });

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16, wide ? 28 : 14, 16, 18),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Container(
            padding: EdgeInsets.fromLTRB(18, wide ? 70 : 42, 18, 26),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFF1B84F0), Color(0xFF0750B5)],
              ),
              borderRadius: BorderRadius.circular(wide ? 44 : 28),
              boxShadow: [
                BoxShadow(
                  color: committeeBrandBlue.withValues(alpha: 0.24),
                  blurRadius: 34,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: Column(
              children: [
                Image.asset(
                  committee.logoAsset,
                  width: wide ? 92 : 74,
                  height: wide ? 92 : 74,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 34),
                Text(
                  committee.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: wide ? 42 : 28,
                    fontWeight: FontWeight.w900,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  committee.subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 46),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth >= 720 ? 5 : 2;
                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: crossAxisCount == 5 ? 0.92 : 1.04,
                      children: [
                        _HeroAction(
                          emoji: '🇰🇼',
                          title: 'اللجنة المحلية',
                          subtitle: 'مسيرتنا الوطنية',
                          onTap: onLocal,
                        ),
                        _HeroAction(
                          emoji: '🌍',
                          title: 'اللجنة الأولمبية الدولية',
                          subtitle: 'الحركة العالمية',
                          onTap: onInternational,
                        ),
                        _HeroAction(
                          emoji: '🏟️',
                          title: 'النوادي الرياضية',
                          subtitle: 'قطاع الرياضة',
                          onTap: onClubs,
                        ),
                        _HeroAction(
                          emoji: '🏅',
                          title: 'أبطالنا',
                          subtitle: 'تعرف على اللاعبين',
                          onTap: onHeroes,
                        ),
                        _HeroAction(
                          emoji: committee.id == 'olympic_committee'
                              ? '⚽'
                              : '♿',
                          title: committee.gamesTitle,
                          subtitle: 'استكشف رياضاتنا',
                          onTap: onGames,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroAction extends StatefulWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _HeroAction({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  State<_HeroAction> createState() => _HeroActionState();
}

class _HeroActionState extends State<_HeroAction> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.035 : 1,
        duration: const Duration(milliseconds: 180),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(widget.emoji, style: const TextStyle(fontSize: 32)),
                const SizedBox(height: 14),
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 11,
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

class _JourneySection extends StatelessWidget {
  final SportsCommittee committee;

  const _JourneySection({super.key, required this.committee});

  @override
  Widget build(BuildContext context) {
    return _BluePanel(
      title: 'تعرف على رحلتنا الأولمبية',
      icon: Icons.route_rounded,
      child: Text(
        committee.description,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          height: 1.8,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _CommitteeInfoCards extends StatelessWidget {
  final GlobalKey localKey;
  final GlobalKey internationalKey;
  final SportsCommittee committee;

  const _CommitteeInfoCards({
    required this.localKey,
    required this.internationalKey,
    required this.committee,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;
        final cards = [
          _InfoCard(
            key: localKey,
            title: committee.title,
            icon: '🇰🇼',
            text:
                'البيت المحلي للحركة الرياضية، ومساحة تنظيمية تربط الرياضيين والنوادي واللجان تحت مظلة رقمية واضحة.',
          ),
          _InfoCard(
            key: internationalKey,
            title: committee.id == 'olympic_committee'
                ? 'اللجنة الأولمبية الدولية'
                : 'اللجنة البارالمبية الدولية',
            icon: '🌍',
            text:
                'نافذة تربط الرياضة الكويتية بالحركة الرياضية العالمية وتعرض العلاقة المؤسسية والأنشطة المرتبطة بها.',
          ),
        ];
        if (!wide) {
          return Column(
            children: [cards[0], const SizedBox(height: 14), cards[1]],
          );
        }
        return Row(
          children: [
            Expanded(child: cards[0]),
            const SizedBox(width: 14),
            Expanded(child: cards[1]),
          ],
        );
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String icon;
  final String text;

  const _InfoCard({
    super.key,
    required this.title,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return DetailPanel(
      title: title,
      icon: Icons.public_rounded,
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 44)),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(height: 1.75),
          ),
        ],
      ),
    );
  }
}

class _GamesSection extends StatelessWidget {
  final SportsCommittee committee;

  const _GamesSection({super.key, required this.committee});

  @override
  Widget build(BuildContext context) {
    return _BluePanel(
      title: committee.gamesTitle,
      icon: Icons.sports_score_rounded,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 840
              ? 4
              : constraints.maxWidth >= 560
              ? 3
              : 2;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: internalSportsCommittees.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: columns >= 3 ? 1.34 : 1.08,
            ),
            itemBuilder: (context, index) {
              final internalCommittee = internalSportsCommittees[index];
              return _GameCommitteeTile(
                title: internalCommittee.title,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => _GameCommitteePage(
                        parentCommittee: committee,
                        internalCommittee: internalCommittee,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _GameCommitteeTile extends StatefulWidget {
  final String title;
  final VoidCallback onTap;

  const _GameCommitteeTile({required this.title, required this.onTap});

  @override
  State<_GameCommitteeTile> createState() => _GameCommitteeTileState();
}

class _GameCommitteeTileState extends State<_GameCommitteeTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 180),
        scale: _hovered ? 1.03 : 1,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
            ),
            child: Center(
              child: Text(
                widget.title,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  height: 1.35,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroesSection extends StatelessWidget {
  final SportsCommittee committee;

  const _HeroesSection({super.key, required this.committee});

  @override
  Widget build(BuildContext context) {
    return DetailPanel(
      title: 'أبطالنا',
      icon: Icons.workspace_premium_rounded,
      child: const _PlaceholderText(
        'سيعرض هذا القسم أبطال اللجنة وقصصهم وصورهم، وسيكون قابلاً للتعديل من موظف اللجنة لاحقاً.',
      ),
    );
  }
}

class _ClubsSection extends StatelessWidget {
  final SportsCommittee committee;

  const _ClubsSection({super.key, required this.committee});

  @override
  Widget build(BuildContext context) {
    return DetailPanel(
      title: 'النوادي الرياضية',
      icon: Icons.apartment_rounded,
      child: const _PlaceholderText(
        'سيتم ربط النوادي الرياضية الخاصة بكل لجنة هنا، بنفس فكرة ربط الأندية بالاتحادات.',
      ),
    );
  }
}

class _BluePanel extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _BluePanel({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF1A7EE8), Color(0xFF0750B5)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: committeeBrandBlue.withValues(alpha: 0.16),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 34),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class _PlaceholderText extends StatelessWidget {
  final String text;

  const _PlaceholderText(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(height: 1.8, color: Color(0xFF263845)),
    );
  }
}

class _GameCommitteePage extends StatelessWidget {
  final SportsCommittee parentCommittee;
  final InternalSportsCommittee internalCommittee;

  const _GameCommitteePage({
    required this.parentCommittee,
    required this.internalCommittee,
  });

  @override
  Widget build(BuildContext context) {
    final title = internalCommittee.title;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        backgroundColor: committeePageBg,
        appBar: AppBar(
          backgroundColor: committeeDeepBlue,
          foregroundColor: Colors.white,
          title: Text(title),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 34),
          children: [
            DetailPanel(
              title: 'نبذة عن اللجنة',
              icon: Icons.info_outline_rounded,
              child: Text(
                '$title إحدى اللجان المرتبطة بـ ${parentCommittee.title}. هذه الصفحة مهيأة لعرض النبذة والمعرض والجداول الرسمية الخاصة بها.',
                style: const TextStyle(height: 1.8),
              ),
            ),
            const SizedBox(height: 14),
            const FederationMembershipSection(),
            const SizedBox(height: 14),
            FederationGallerySection(sportName: title, images: const []),
            const SizedBox(height: 14),
            DetailPanel(
              title: 'محتوى اللجنة',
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
                      _ContentTile(
                        title: 'مجلس الإدارة',
                        icon: Icons.groups_3_rounded,
                      ),
                      _ContentTile(
                        title: 'الإنجازات والبطولات',
                        icon: Icons.emoji_events_rounded,
                      ),
                      _ContentTile(
                        title: 'القوانين والشعارات',
                        icon: Icons.article_rounded,
                      ),
                      _ContentTile(
                        title: 'الأندية',
                        icon: Icons.apartment_rounded,
                      ),
                      _ContentTile(
                        title: 'المنتخب',
                        icon: Icons.shield_rounded,
                      ),
                    ],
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

class _ContentTile extends StatelessWidget {
  final String title;
  final IconData icon;

  const _ContentTile({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF6FAFE),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1EDF5)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: committeeBrandBlue, size: 30),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: committeeDeepBlue,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
