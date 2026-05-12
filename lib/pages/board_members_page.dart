import 'package:flutter/material.dart';

import '../services/board_members_service.dart';

const _brandBlue = Color(0xFF0C75BC);
const _deepBlue = Color(0xFF123E7C);
const _pageBg = Color(0xFFF4F8FB);

class BoardMembersPage extends StatelessWidget {
  final String ownerType;
  final String ownerId;
  final String ownerTitle;

  const BoardMembersPage({
    super.key,
    required this.ownerType,
    required this.ownerId,
    required this.ownerTitle,
  });

  @override
  Widget build(BuildContext context) {
    final service = BoardMembersService();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _pageBg,
        appBar: AppBar(
          backgroundColor: _deepBlue,
          foregroundColor: Colors.white,
          title: const Text('مجلس الإدارة'),
        ),
        body: StreamBuilder<List<BoardMember>>(
          stream: service.watchBoardMembers(
            ownerType: ownerType,
            ownerId: ownerId,
          ),
          initialData: const [],
          builder: (context, snapshot) {
            final members = snapshot.data ?? const <BoardMember>[];

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 34),
              children: [
                _BoardHeader(ownerTitle: ownerTitle),
                const SizedBox(height: 22),
                if (snapshot.connectionState == ConnectionState.waiting &&
                    members.isEmpty)
                  const Center(child: CircularProgressIndicator())
                else if (members.isEmpty)
                  const _EmptyBoardState()
                else
                  _BoardTable(members: members),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BoardHeader extends StatelessWidget {
  final String ownerTitle;

  const _BoardHeader({required this.ownerTitle});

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
          child: const Icon(
            Icons.groups_3_rounded,
            color: _brandBlue,
            size: 34,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'أعضاء مجلس الإدارة',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _deepBlue,
            fontSize: 30,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          ownerTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF647887),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _BoardTable extends StatelessWidget {
  final List<BoardMember> members;

  const _BoardTable({required this.members});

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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final positionWidth = constraints.maxWidth * 0.48;

          return Table(
            columnWidths: {
              0: FixedColumnWidth(positionWidth),
              1: const FlexColumnWidth(),
            },
            border: TableBorder(
              horizontalInside: const BorderSide(color: Color(0xFFD2D2D2)),
              verticalInside: const BorderSide(color: Color(0xFFD2D2D2)),
              bottom: BorderSide(color: Colors.grey.shade200),
            ),
            children: [
              const TableRow(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_deepBlue, Color(0xFF18527F)],
                  ),
                ),
                children: [_HeaderCell('المنصب'), _HeaderCell('الاسم')],
              ),
              for (var index = 0; index < members.length; index++)
                TableRow(
                  decoration: BoxDecoration(
                    color: index.isEven
                        ? const Color(0xFFF7F7F7)
                        : const Color(0xFFEFEFEF),
                  ),
                  children: [
                    _BodyCell(members[index].position, highlighted: true),
                    _BodyCell(members[index].memberName),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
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

  const _BodyCell(this.text, {this.highlighted = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 17),
      child: Text(
        text.trim().isEmpty ? '-' : text,
        textAlign: TextAlign.right,
        style: TextStyle(
          color: highlighted ? _deepBlue : const Color(0xFF314252),
          fontSize: 15,
          height: 1.35,
          fontWeight: highlighted ? FontWeight.w900 : FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyBoardState extends StatelessWidget {
  const _EmptyBoardState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1EDF5)),
      ),
      child: const Column(
        children: [
          Icon(Icons.groups_3_rounded, color: _brandBlue, size: 44),
          SizedBox(height: 12),
          Text(
            'لم يتم إضافة أعضاء مجلس الإدارة بعد.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _deepBlue, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}
