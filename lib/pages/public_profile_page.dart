import 'package:flutter/material.dart';

import '../services/public_profile_service.dart';
import '../widgets/app_navigation_drawer.dart';

const _deepBlue = Color(0xFF064C86);
const _royalBlue = Color(0xFF147DFF);
const _pageBg = Color(0xFFF5F8FC);

class PublicProfilePage extends StatefulWidget {
  final String profileId;

  const PublicProfilePage({super.key, required this.profileId});

  @override
  State<PublicProfilePage> createState() => _PublicProfilePageState();
}

class _PublicProfilePageState extends State<PublicProfilePage> {
  final _service = PublicProfileService();

  late final Future<PublicProfileDetails?> _future = _service.loadProfile(
    widget.profileId,
  );

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _pageBg,
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppBackButton(),
          title: const Text('البروفايل الرياضي'),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: FutureBuilder<PublicProfileDetails?>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final profile = snapshot.data;
            if (profile == null) {
              return const Center(child: Text('البروفايل غير متاح'));
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                _PublicProfileHero(profile: profile),
                const SizedBox(height: 16),
                _InfoSection(
                  title: 'معلومات رياضية',
                  icon: Icons.sports_soccer_rounded,
                  rows: {
                    'الفئة': profile.roleLabel,
                    'نوع الرياضة': profile.sportType,
                    'المسمى الرياضي': profile.sportJob,
                    'الاتحاد': profile.federationName,
                    'النادي': profile.clubName,
                  },
                ),
                _InfoSection(
                  title: 'نبذة عامة',
                  icon: Icons.article_rounded,
                  rows: {
                    'الجنسية': profile.nationality,
                    'مختصر الخبرة': _firstNonEmpty([
                      profile.roleExperience,
                      profile.trainingExperience,
                      profile.sportsNotes,
                    ]),
                    'أبرز اللاعبين': profile.trainedPlayers,
                  },
                ),
                if (profile.achievements.isNotEmpty)
                  _AchievementsSection(items: profile.achievements),
              ],
            );
          },
        ),
      ),
    );
  }

  static String _firstNonEmpty(List<String> values) {
    for (final value in values) {
      if (value.trim().isNotEmpty) return value.trim();
    }
    return '';
  }
}

class _PublicProfileHero extends StatelessWidget {
  final PublicProfileDetails profile;

  const _PublicProfileHero({required this.profile});

  @override
  Widget build(BuildContext context) {
    final initial = profile.name.trim().isEmpty ? 'B' : profile.name.trim()[0];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [_deepBlue, _royalBlue],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: _deepBlue.withValues(alpha: 0.18),
            blurRadius: 32,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.white.withValues(alpha: 0.26)),
            ),
            child: Center(
              child: Text(
                initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _HeroChip(
                      icon: _roleIcon(profile.role),
                      label: profile.roleLabel,
                    ),
                    if (profile.sportType.isNotEmpty)
                      _HeroChip(
                        icon: Icons.workspace_premium_rounded,
                        label: profile.sportType,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _roleIcon(String role) {
    return switch (role) {
      'coach' => Icons.sports_rounded,
      'referee' => Icons.rule_rounded,
      _ => Icons.sports_soccer_rounded,
    };
  }
}

class _HeroChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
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

class _InfoSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Map<String, String> rows;

  const _InfoSection({
    required this.title,
    required this.icon,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    final visibleRows = rows.entries
        .where((entry) => entry.value.trim().isNotEmpty)
        .toList();
    if (visibleRows.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5EDF6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: _royalBlue),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: _deepBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final row in visibleRows)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 112,
                    child: Text(
                      row.key,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  Expanded(child: Text(row.value)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AchievementsSection extends StatelessWidget {
  final List<Map<String, dynamic>> items;

  const _AchievementsSection({required this.items});

  @override
  Widget build(BuildContext context) {
    return _InfoSection(
      title: 'الإنجازات',
      icon: Icons.emoji_events_rounded,
      rows: {
        for (var i = 0; i < items.length; i++)
          'إنجاز ${i + 1}': [
            items[i]['championship_name']?.toString() ?? '',
            items[i]['year']?.toString() ?? '',
            items[i]['award']?.toString() ?? '',
          ].where((value) => value.trim().isNotEmpty).join(' - '),
      },
    );
  }
}
