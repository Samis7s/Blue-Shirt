import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/organization_tables_service.dart';

const _brandBlue = Color(0xFF0C75BC);
const _deepBlue = Color(0xFF123E7C);
const _pageBg = Color(0xFFF4F8FB);

class OrganizationAchievementsPage extends StatelessWidget {
  final String ownerType;
  final String ownerId;
  final String ownerTitle;

  const OrganizationAchievementsPage({
    super.key,
    required this.ownerType,
    required this.ownerId,
    required this.ownerTitle,
  });

  @override
  Widget build(BuildContext context) {
    final service = OrganizationTablesService();
    return _SectionScaffold(
      title: 'الإنجازات',
      heading: 'إنجازات $ownerTitle',
      icon: Icons.emoji_events_rounded,
      child: StreamBuilder<List<OrganizationAchievement>>(
        stream: service.watchAchievements(
          ownerType: ownerType,
          ownerId: ownerId,
        ),
        initialData: const [],
        builder: (context, snapshot) {
          final items = snapshot.data ?? const <OrganizationAchievement>[];
          if (snapshot.connectionState == ConnectionState.waiting &&
              items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (items.isEmpty) {
            return const _EmptyState(text: 'لم يتم إضافة إنجازات بعد.');
          }
          return _AchievementsTable(items: items);
        },
      ),
    );
  }
}

class OrganizationDocumentsPage extends StatelessWidget {
  final String ownerType;
  final String ownerId;
  final String ownerTitle;

  const OrganizationDocumentsPage({
    super.key,
    required this.ownerType,
    required this.ownerId,
    required this.ownerTitle,
  });

  @override
  Widget build(BuildContext context) {
    final service = OrganizationTablesService();
    return _SectionScaffold(
      title: 'القوانين والشعارات',
      heading: 'القوانين والشعارات $ownerTitle',
      icon: Icons.article_rounded,
      child: StreamBuilder<List<OrganizationDocument>>(
        stream: service.watchDocuments(ownerType: ownerType, ownerId: ownerId),
        initialData: const [],
        builder: (context, snapshot) {
          final items = snapshot.data ?? const <OrganizationDocument>[];
          if (snapshot.connectionState == ConnectionState.waiting &&
              items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (items.isEmpty) {
            return const _EmptyState(
              text: 'لم يتم إضافة قوانين أو شعارات بعد.',
            );
          }
          return _DocumentsTable(items: items);
        },
      ),
    );
  }
}

class _SectionScaffold extends StatelessWidget {
  final String title;
  final String heading;
  final IconData icon;
  final Widget child;

  const _SectionScaffold({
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
            _SectionHeader(heading: heading, icon: icon),
            const SizedBox(height: 22),
            child,
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String heading;
  final IconData icon;

  const _SectionHeader({required this.heading, required this.icon});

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
            fontSize: 28,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _AchievementsTable extends StatelessWidget {
  final List<OrganizationAchievement> items;

  const _AchievementsTable({required this.items});

  @override
  Widget build(BuildContext context) {
    return _TableFrame(
      child: Table(
        columnWidths: const {0: FixedColumnWidth(96), 1: FlexColumnWidth()},
        border: _tableBorder,
        children: [
          const TableRow(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [_deepBlue, Color(0xFF18527F)]),
            ),
            children: [_HeaderCell('السنة'), _HeaderCell('الإنجاز')],
          ),
          for (var index = 0; index < items.length; index++)
            TableRow(
              decoration: BoxDecoration(color: _rowColor(index)),
              children: [
                _BodyCell(items[index].year, highlighted: true),
                _BodyCell(items[index].achievement, maxLines: 4),
              ],
            ),
        ],
      ),
    );
  }
}

class _DocumentsTable extends StatelessWidget {
  final List<OrganizationDocument> items;

  const _DocumentsTable({required this.items});

  @override
  Widget build(BuildContext context) {
    return _TableFrame(
      child: Table(
        columnWidths: const {0: FlexColumnWidth(), 1: FixedColumnWidth(118)},
        border: _tableBorder,
        children: [
          const TableRow(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [_deepBlue, Color(0xFF18527F)]),
            ),
            children: [
              _HeaderCell('القانون أو الشعار'),
              _HeaderCell('رابط PDF'),
            ],
          ),
          for (var index = 0; index < items.length; index++)
            TableRow(
              decoration: BoxDecoration(color: _rowColor(index)),
              children: [
                _BodyCell(items[index].title, maxLines: 3),
                _PdfCell(url: items[index].pdfUrl),
              ],
            ),
        ],
      ),
    );
  }
}

class _TableFrame extends StatelessWidget {
  final Widget child;

  const _TableFrame({required this.child});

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
      child: child,
    );
  }
}

const _tableBorder = TableBorder(
  horizontalInside: BorderSide(color: Color(0xFFD2D2D2)),
  verticalInside: BorderSide(color: Color(0xFFD2D2D2)),
);

Color _rowColor(int index) {
  return index.isEven ? const Color(0xFFF7F7F7) : const Color(0xFFEFEFEF);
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

class _BodyCell extends StatelessWidget {
  final String text;
  final bool highlighted;
  final int maxLines;

  const _BodyCell(this.text, {this.highlighted = false, this.maxLines = 2});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Text(
        text.trim().isEmpty ? '-' : text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.right,
        style: TextStyle(
          color: highlighted ? _deepBlue : const Color(0xFF314252),
          fontSize: 15,
          height: 1.45,
          fontWeight: highlighted ? FontWeight.w900 : FontWeight.w700,
        ),
      ),
    );
  }
}

class _PdfCell extends StatelessWidget {
  final String url;

  const _PdfCell({required this.url});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: TextButton.icon(
        onPressed: url.trim().isEmpty ? null : () => _openUrl(context),
        icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
        label: const Text('فتح'),
      ),
    );
  }

  Future<void> _openUrl(BuildContext context) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تعذر فتح الرابط')));
    }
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
