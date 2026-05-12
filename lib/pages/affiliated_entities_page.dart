import 'package:flutter/material.dart';

import '../services/affiliated_entities_service.dart';
import 'clubs/club_data.dart';
import 'clubs/club_routes.dart';
import 'federations/federation_data.dart';
import 'federations/federation_routes.dart';

const _brandBlue = Color(0xFF0C75BC);
const _deepBlue = Color(0xFF123E7C);
const _pageBg = Color(0xFFF4F8FB);

class AffiliatedClubsPage extends StatelessWidget {
  final String federationId;
  final String federationTitle;

  const AffiliatedClubsPage({
    super.key,
    required this.federationId,
    required this.federationTitle,
  });

  @override
  Widget build(BuildContext context) {
    final service = AffiliatedEntitiesService();

    return _LinkedEntitiesScaffold(
      title: 'الأندية المنتسبة',
      heading: 'الأندية المنتسبة إلى $federationTitle',
      icon: Icons.apartment_rounded,
      child: StreamBuilder<List<Club>>(
        stream: service.watchClubsForFederation(federationId),
        initialData: const [],
        builder: (context, snapshot) {
          final clubs = snapshot.data ?? const <Club>[];
          if (snapshot.connectionState == ConnectionState.waiting &&
              clubs.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (clubs.isEmpty) {
            return const _EmptyState(
              text: 'لم يتم ربط أندية بهذا الاتحاد بعد.',
            );
          }
          return _LinkedTable(
            firstHeader: 'النادي',
            secondHeader: 'التصنيف',
            rows: [
              for (final club in clubs)
                _LinkedRow(
                  first: club.title,
                  second: club.category,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => clubPageFor(club.id)),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}

class LinkedFederationsPage extends StatelessWidget {
  final String clubId;
  final String clubTitle;

  const LinkedFederationsPage({
    super.key,
    required this.clubId,
    required this.clubTitle,
  });

  @override
  Widget build(BuildContext context) {
    final service = AffiliatedEntitiesService();

    return _LinkedEntitiesScaffold(
      title: 'اللجان والجهات المرتبطة',
      heading: 'اللجان والجهات المرتبطة بـ $clubTitle',
      icon: Icons.account_tree_rounded,
      child: StreamBuilder<List<Federation>>(
        stream: service.watchFederationsForClub(clubId),
        initialData: const [],
        builder: (context, snapshot) {
          final federations = snapshot.data ?? const <Federation>[];
          if (snapshot.connectionState == ConnectionState.waiting &&
              federations.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (federations.isEmpty) {
            return const _EmptyState(
              text: 'لم يتم ربط لجان أو اتحادات بهذا النادي بعد.',
            );
          }
          return _LinkedTable(
            firstHeader: 'الجهة',
            secondHeader: 'الرياضة',
            rows: [
              for (final federation in federations)
                _LinkedRow(
                  first: federation.title,
                  second: federation.category,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => buildFederationPage(federation),
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}

class _LinkedEntitiesScaffold extends StatelessWidget {
  final String title;
  final String heading;
  final IconData icon;
  final Widget child;

  const _LinkedEntitiesScaffold({
    required this.title,
    required this.heading,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _pageBg,
        appBar: AppBar(
          backgroundColor: _deepBlue,
          foregroundColor: Colors.white,
          title: Text(title),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 34),
          children: [
            _Header(heading: heading, icon: icon),
            const SizedBox(height: 22),
            child,
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String heading;
  final IconData icon;

  const _Header({required this.heading, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: _deepBlue.withValues(alpha: 0.12),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Icon(icon, color: _brandBlue, size: 34),
        ),
        const SizedBox(height: 14),
        Text(
          heading,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: _deepBlue,
            fontSize: 26,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _LinkedTable extends StatelessWidget {
  final String firstHeader;
  final String secondHeader;
  final List<_LinkedRow> rows;

  const _LinkedTable({
    required this.firstHeader,
    required this.secondHeader,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD8E5EF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Table(
        columnWidths: const {0: FlexColumnWidth(), 1: FixedColumnWidth(138)},
        border: const TableBorder(
          horizontalInside: BorderSide(color: Color(0xFFD2D2D2)),
          verticalInside: BorderSide(color: Color(0xFFD2D2D2)),
        ),
        children: [
          TableRow(
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [_deepBlue, Color(0xFF18527F)]),
            ),
            children: [_HeaderCell(firstHeader), _HeaderCell(secondHeader)],
          ),
          for (var index = 0; index < rows.length; index++)
            TableRow(
              decoration: BoxDecoration(
                color: index.isEven
                    ? const Color(0xFFF7F7F7)
                    : const Color(0xFFEFEFEF),
              ),
              children: [
                _ClickableCell(
                  text: rows[index].first,
                  highlighted: true,
                  onTap: rows[index].onTap,
                ),
                _ClickableCell(
                  text: rows[index].second,
                  onTap: rows[index].onTap,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _LinkedRow {
  final String first;
  final String second;
  final VoidCallback onTap;

  const _LinkedRow({
    required this.first,
    required this.second,
    required this.onTap,
  });
}

class _HeaderCell extends StatelessWidget {
  final String text;

  const _HeaderCell(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Text(
        text,
        textAlign: TextAlign.right,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _ClickableCell extends StatelessWidget {
  final String text;
  final bool highlighted;
  final VoidCallback onTap;

  const _ClickableCell({
    required this.text,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Text(
          text.trim().isEmpty ? '-' : text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
          style: TextStyle(
            color: highlighted ? _deepBlue : const Color(0xFF314252),
            fontSize: 15,
            height: 1.45,
            fontWeight: highlighted ? FontWeight.w900 : FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String text;

  const _EmptyState({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1EDF5)),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: _deepBlue, fontWeight: FontWeight.w900),
      ),
    );
  }
}
