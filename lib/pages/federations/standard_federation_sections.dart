import 'package:flutter/material.dart';

import '../affiliated_entities_page.dart';
import '../board_members_page.dart';
import '../organization_tables_page.dart';
import '../../services/federation_content_service.dart';
import 'federation_detail_page.dart';

List<Widget> standardFederationSections({
  required String federationId,
  required String federationTitle,
  required String sportName,
  required FederationPublicContent content,
  String? membershipAsset,
}) {
  return [
    FederationMembershipSection(
      membershipAsset: membershipAsset,
      membershipImageUrl: content.membershipImageUrl,
    ),
    FederationGallerySection(
      sportName: sportName,
      images: content.galleryImages,
    ),
    FederationActionsSection(
      federationId: federationId,
      federationTitle: federationTitle,
      sportName: sportName,
    ),
    FederationContactSection(
      contact: content.contact,
      socials: content.socials,
    ),
  ];
}

class FederationMembershipSection extends StatelessWidget {
  final String? membershipAsset;
  final String? membershipImageUrl;

  const FederationMembershipSection({
    super.key,
    this.membershipAsset,
    this.membershipImageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return DetailPanel(
      title: 'عضو في',
      icon: Icons.verified_rounded,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FBFE),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE1EDF5)),
            ),
            child: membershipImageUrl != null
                ? Image.network(
                    membershipImageUrl!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const _MembershipPlaceholder(),
                  )
                : membershipAsset == null
                ? const _MembershipPlaceholder()
                : Image.asset(
                    membershipAsset!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const _MembershipPlaceholder(),
                  ),
          ),
        ),
      ),
    );
  }
}

class FederationGallerySection extends StatelessWidget {
  final String sportName;
  final List<FederationGalleryImage> images;

  const FederationGallerySection({
    super.key,
    required this.sportName,
    required this.images,
  });

  @override
  Widget build(BuildContext context) {
    final galleryItems = [
      _GalleryItem(
        icon: Icons.sports_rounded,
        title: 'مشاركات $sportName',
        subtitle: 'مساحة لصور المشاركات واللقطات الرسمية',
        colors: const [Color(0xFF0C75BC), Color(0xFF064C86)],
      ),
      _GalleryItem(
        icon: Icons.emoji_events_rounded,
        title: 'البطولات والفعاليات',
        subtitle: 'لقطات من البطولات والنهائيات والفعاليات',
        colors: const [Color(0xFF146C94), Color(0xFF19A7CE)],
      ),
      _GalleryItem(
        icon: Icons.groups_rounded,
        title: 'الأندية واللاعبون',
        subtitle: 'صور الأندية واللاعبين المسجلين',
        colors: const [Color(0xFF1D267D), Color(0xFF5C469C)],
      ),
    ];

    return DetailPanel(
      title: 'معرض الصور',
      icon: Icons.photo_library_rounded,
      child: SizedBox(
        height: 186,
        child: images.isEmpty
            ? ListView.separated(
                scrollDirection: Axis.horizontal,
                reverse: true,
                itemCount: galleryItems.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  return _GalleryTile(item: galleryItems[index]);
                },
              )
            : ListView.separated(
                scrollDirection: Axis.horizontal,
                reverse: true,
                itemCount: images.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final image = images[index];
                  return _GalleryTile(
                    item: _GalleryItem(
                      icon: Icons.photo_rounded,
                      title: image.title.isEmpty
                          ? 'صورة من الاتحاد'
                          : image.title,
                      subtitle: sportName,
                      colors: const [Color(0xFF0C75BC), Color(0xFF064C86)],
                      imageUrl: image.url,
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class FederationActionsSection extends StatelessWidget {
  final String federationId;
  final String federationTitle;
  final String sportName;

  const FederationActionsSection({
    super.key,
    required this.federationId,
    required this.federationTitle,
    required this.sportName,
  });

  @override
  Widget build(BuildContext context) {
    return DetailPanel(
      title: 'محتوى الاتحاد',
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
                subtitle: 'رئيس وأعضاء الاتحاد',
                page: BoardMembersPage(
                  ownerType: 'federation',
                  ownerId: federationId,
                  ownerTitle: federationTitle,
                ),
              ),
              _ActionTile(
                icon: Icons.emoji_events_rounded,
                title: 'الإنجازات',
                subtitle: 'إنجازات وبطولات الاتحاد',
                page: OrganizationAchievementsPage(
                  ownerType: 'federation',
                  ownerId: federationId,
                  ownerTitle: federationTitle,
                ),
              ),
              _ActionTile(
                icon: Icons.shield_rounded,
                title: 'المنتخب',
                subtitle: 'المنتخبات والقوائم',
                page: _FederationSectionPage(
                  title: 'المنتخب',
                  icon: Icons.shield_rounded,
                  description:
                      'هنا سيتم عرض بيانات المنتخب وقوائم اللاعبين والأخبار الخاصة بـ $sportName.',
                ),
              ),
              _ActionTile(
                icon: Icons.apartment_rounded,
                title: 'الأندية',
                subtitle: 'الأندية المنتسبة',
                page: AffiliatedClubsPage(
                  federationId: federationId,
                  federationTitle: federationTitle,
                ),
              ),
              _ActionTile(
                icon: Icons.article_rounded,
                title: 'القوانين والشعارات',
                subtitle: 'الأنظمة والشعارات الرسمية',
                page: OrganizationDocumentsPage(
                  ownerType: 'federation',
                  ownerId: federationId,
                  ownerTitle: federationTitle,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class FederationContactSection extends StatelessWidget {
  final FederationContactInfo contact;
  final Map<String, FederationSocialLink> socials;

  const FederationContactSection({
    super.key,
    required this.contact,
    required this.socials,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [federationDeepBlue, federationBrandBlue],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: federationDeepBlue.withValues(alpha: 0.20),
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
                'تواصل مع الاتحاد',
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
                    value: _fallback(contact.website),
                  ),
                  _ContactTile(
                    icon: Icons.mail_rounded,
                    title: 'البريد الإلكتروني',
                    value: _fallback(contact.email),
                  ),
                  _ContactTile(
                    icon: Icons.phone_rounded,
                    title: 'رقم الهاتف',
                    value: _fallback(contact.phone),
                  ),
                  _ContactTile(
                    icon: Icons.print_rounded,
                    title: 'الفاكس',
                    value: _fallback(contact.fax),
                  ),
                  _ContactTile(
                    icon: Icons.location_on_rounded,
                    title: 'العنوان',
                    value: _fallback(contact.address, fallback: 'دولة الكويت'),
                  ),
                  _ContactTile(
                    icon: Icons.share_rounded,
                    title: 'حسابات التواصل',
                    value: _enabledSocialLabels(socials),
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

class _MembershipPlaceholder extends StatelessWidget {
  const _MembershipPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Text(
        'سيتم إضافة صورة العضويات لاحقاً',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: federationBrandBlue,
          fontWeight: FontWeight.w800,
        ),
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
                      Colors.black.withValues(alpha: 0.62),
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
                child: Icon(icon, color: federationBrandBlue),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: federationDeepBlue,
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
              const Icon(
                Icons.arrow_back_rounded,
                color: federationBrandBlue,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FederationSectionPage extends StatelessWidget {
  final String title;
  final IconData icon;
  final String description;

  const _FederationSectionPage({
    required this.title,
    required this.icon,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: federationPageBackground,
        appBar: AppBar(
          backgroundColor: federationDeepBlue,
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
                      child: Icon(icon, color: federationBrandBlue, size: 34),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: federationDeepBlue,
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
                          color: federationBrandBlue,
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
  return value.trim().isEmpty ? fallback : value.trim();
}

String _enabledSocialLabels(Map<String, FederationSocialLink> socials) {
  final enabled = federationSocialLabels.entries
      .where((entry) => socials[entry.key]?.enabled == true)
      .map((entry) => entry.value)
      .toList();

  return enabled.isEmpty ? 'سيتم إضافتها لاحقاً' : enabled.join('، ');
}
