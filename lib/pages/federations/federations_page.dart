import 'package:flutter/material.dart';

import '../../services/supabase_reference_service.dart';
import '../../widgets/app_navigation_drawer.dart';
import 'federation_data.dart';
import 'federation_detail_page.dart';
import 'federation_routes.dart';

const _brandBlue = Color(0xFF0C75BC);
const _deepBlue = Color(0xFF064C86);
const _pageBackground = Color(0xFFF4F8FB);

class UnionsPage extends StatefulWidget {
  const UnionsPage({super.key});

  @override
  State<UnionsPage> createState() => _UnionsPageState();
}

class _UnionsPageState extends State<UnionsPage> {
  final ScrollController _scrollController = ScrollController();
  final SupabaseReferenceService _referenceService = SupabaseReferenceService();
  List<Federation> _federations = federations;

  void _scrollToFederations() {
    _scrollController.animateTo(
      520,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadFederations();
  }

  Future<void> _loadFederations() async {
    try {
      final remoteFederations = await _referenceService.fetchFederations();
      if (!mounted || remoteFederations.isEmpty) return;
      setState(() => _federations = remoteFederations);
    } catch (_) {
      // Keep the bundled reference data available if Supabase is unreachable.
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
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
              title: const Text('الاتحادات الرياضية'),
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
                                  'assets/home_boxes/federations.webp',
                                  height: 74,
                                  fit: BoxFit.contain,
                                ),
                                const SizedBox(height: 18),
                                const Text(
                                  'الاتحادات الرياضية الكويتية',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 31,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'منصة شاملة تجمع كافة الاتحادات الرياضية في دولة الكويت',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    height: 1.7,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'نسعى لتطوير الرياضة الكويتية ودعم المواهب الوطنية',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 15,
                                    height: 1.7,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                _HeroExploreButton(onTap: _scrollToFederations),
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
            const SliverToBoxAdapter(child: _FederationsIntro()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 34),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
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
                      return _FederationCard(federation: _federations[index]);
                    }, childCount: _federations.length),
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
                  'استكشف الاتحادات',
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

class _FederationsIntro extends StatelessWidget {
  const _FederationsIntro();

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
              'اكتشف عالم الاتحادات الحافل بالقوة والتنظيم! في هذه الصفحة ستجد كل اتحاد يبرز هويته الخاصة من خلال نبذة تعريفية ملهمة، ويجمع تحت رايته نخبة اللاعبين والأندية المنتسبة إليه. تصفح الاتحادات وانطلق في رحلة تستعرض تاريخها، أبطالها، وطموحاتها.',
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
            'الاتحادات الرياضية في الكويت',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _deepBlue,
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'اكتشف الرياضات المختلفة والاتحادات المعتمدة',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF647887),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _FederationCard extends StatefulWidget {
  final Federation federation;

  const _FederationCard({required this.federation});

  @override
  State<_FederationCard> createState() => _FederationCardState();
}

class _FederationCardState extends State<_FederationCard> {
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
                MaterialPageRoute(
                  builder: (_) => buildFederationPage(widget.federation),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: Column(
                children: [
                  Expanded(
                    child: Hero(
                      tag: widget.federation.logoAsset,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7FBFE),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Image.asset(
                          widget.federation.logoAsset,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.account_balance_rounded,
                            color: _brandBlue,
                            size: 48,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.federation.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _deepBlue,
                      fontWeight: FontWeight.w900,
                      fontSize: 14.5,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FoundedBadge(value: widget.federation.foundedYear),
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
