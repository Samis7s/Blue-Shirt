import 'package:flutter/material.dart';

import '../../services/federation_content_service.dart';
import '../../widgets/app_navigation_drawer.dart';
import 'federation_data.dart';

const federationBrandBlue = Color(0xFF0C75BC);
const federationDeepBlue = Color(0xFF064C86);
const federationPageBackground = Color(0xFFF4F8FB);

typedef FederationSectionsBuilder =
    List<Widget> Function(FederationPublicContent content);

class FederationDetailPage extends StatelessWidget {
  final Federation federation;
  final List<Widget> extraSections;
  final FederationSectionsBuilder? extraSectionsBuilder;
  final bool showDefaultInfoCards;
  final FederationContentService _contentService;

  FederationDetailPage({
    super.key,
    required this.federation,
    this.extraSections = const [],
    this.extraSectionsBuilder,
    this.showDefaultInfoCards = true,
    FederationContentService? contentService,
  }) : _contentService = contentService ?? FederationContentService();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        backgroundColor: federationPageBackground,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              leading: const AppBackButton(),
              pinned: true,
              expandedHeight: 310,
              backgroundColor: federationDeepBlue,
              foregroundColor: Colors.white,
              title: Text(federation.title),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [federationDeepBlue, federationBrandBlue],
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 58, 22, 26),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Hero(
                            tag: federation.logoAsset,
                            child: Container(
                              height: 118,
                              width: 118,
                              padding: const EdgeInsets.all(14),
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
                              child: Image.asset(
                                federation.logoAsset,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            federation.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            federation.category,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          FoundedBadge(
                            value: federation.foundedYear,
                            foreground: federationDeepBlue,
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
              child: StreamBuilder<FederationPublicContent>(
                stream: _contentService.watchContent(federation),
                initialData: FederationPublicContent.defaults(federation),
                builder: (context, snapshot) {
                  final content =
                      snapshot.data ??
                      FederationPublicContent.defaults(federation);
                  final sections =
                      extraSectionsBuilder?.call(content) ?? extraSections;

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 22, 16, 34),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 920),
                        child: Column(
                          children: [
                            DetailPanel(
                              title: 'نبذة عن الاتحاد',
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
                            ...sections.map(
                              (section) => Padding(
                                padding: const EdgeInsets.only(top: 14),
                                child: section,
                              ),
                            ),
                            if (showDefaultInfoCards) ...[
                              const SizedBox(height: 14),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final twoColumns =
                                      constraints.maxWidth >= 720;
                                  final cards = [
                                    const FederationInfoCard(
                                      icon: Icons.groups_2_outlined,
                                      title: 'اللاعبون',
                                      subtitle: 'سيتم ربط لاعبي الاتحاد هنا.',
                                    ),
                                    const FederationInfoCard(
                                      icon: Icons.apartment_rounded,
                                      title: 'الأندية',
                                      subtitle:
                                          'مساحة لأندية الاتحاد المنتسبة.',
                                    ),
                                    const FederationInfoCard(
                                      icon: Icons.newspaper_rounded,
                                      title: 'الأخبار',
                                      subtitle: 'آخر أخبار وتحديثات الاتحاد.',
                                    ),
                                    const FederationInfoCard(
                                      icon: Icons.calendar_month_rounded,
                                      title: 'المباريات والفعاليات',
                                      subtitle: 'الجداول والبطولات القادمة.',
                                    ),
                                  ];

                                  return GridView.count(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    crossAxisCount: twoColumns ? 2 : 1,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                    childAspectRatio: twoColumns ? 2.7 : 3.6,
                                    children: cards,
                                  );
                                },
                              ),
                            ],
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

class DetailPanel extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const DetailPanel({
    super.key,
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
              Icon(icon, color: federationBrandBlue),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: federationDeepBlue,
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

class FoundedBadge extends StatelessWidget {
  final String value;
  final Color foreground;
  final Color background;

  const FoundedBadge({
    super.key,
    required this.value,
    this.foreground = federationBrandBlue,
    this.background = const Color(0xFFEAF5FC),
  });

  @override
  Widget build(BuildContext context) {
    final label = value == 'غير متوفر'
        ? 'تاريخ التأسيس غير متوفر'
        : 'تأسس $value';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.history_rounded, color: foreground, size: 15),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class FederationInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const FederationInfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE1EDF5)),
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF5FC),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: federationBrandBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: federationDeepBlue,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF5A6A75),
                    fontSize: 12.5,
                    height: 1.4,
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
