import 'package:flutter/material.dart';

import '../services/board_members_service.dart';

class BoardMembersEditor extends StatefulWidget {
  final String ownerType;
  final String ownerId;

  const BoardMembersEditor({
    super.key,
    required this.ownerType,
    required this.ownerId,
  });

  @override
  State<BoardMembersEditor> createState() => _BoardMembersEditorState();
}

class _BoardMembersEditorState extends State<BoardMembersEditor> {
  final _service = BoardMembersService();
  late Future<List<BoardMember>> _future;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<BoardMember>> _load() {
    return _service.getBoardMembers(
      ownerType: widget.ownerType,
      ownerId: widget.ownerId,
    );
  }

  void _refresh() {
    setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<BoardMember>>(
      future: _future,
      builder: (context, snapshot) {
        final members = snapshot.data ?? const <BoardMember>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: _busy ? null : () => _showAddDialog(members.length),
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('إضافة عضو مجلس إدارة'),
            ),
            const SizedBox(height: 12),
            if (snapshot.connectionState == ConnectionState.waiting &&
                members.isEmpty)
              const Center(child: CircularProgressIndicator())
            else if (members.isEmpty)
              const _EmptyEditorState()
            else
              ...members.map(
                (member) => _BoardMemberRow(
                  member: member,
                  onDelete: _busy ? null : () => _delete(member),
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _showAddDialog(int currentCount) async {
    final result = await showDialog<_BoardMemberDraft>(
      context: context,
      builder: (context) => const _AddBoardMemberDialog(),
    );
    if (result == null) return;

    setState(() => _busy = true);
    try {
      await _service.addBoardMember(
        ownerType: widget.ownerType,
        ownerId: widget.ownerId,
        position: result.position,
        memberName: result.memberName,
        sortOrder: currentCount,
      );
      _refresh();
      _showMessage('تمت إضافة العضو');
    } catch (_) {
      final members = await _load();
      final added = members.any(
        (member) =>
            member.position.trim() == result.position.trim() &&
            member.memberName.trim() == result.memberName.trim(),
      );
      if (added) {
        _refresh();
        _showMessage('تمت إضافة العضو');
      } else {
        _showMessage('تعذر إضافة العضو. تأكد من الصلاحية وحاول مرة أخرى.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(BoardMember member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('حذف العضو؟'),
          content: Text('هل تريد حذف ${member.memberName} من مجلس الإدارة؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('حذف'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;

    setState(() => _busy = true);
    try {
      await _service.deleteBoardMember(member.id);
      _refresh();
      _showMessage('تم حذف العضو');
    } catch (_) {
      final members = await _load();
      final deleted = !members.any((item) => item.id == member.id);
      if (deleted) {
        _refresh();
        _showMessage('تم حذف العضو');
      } else {
        _showMessage('تعذر حذف العضو. تأكد من الصلاحية وحاول مرة أخرى.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _BoardMemberRow extends StatelessWidget {
  final BoardMember member;
  final VoidCallback? onDelete;

  const _BoardMemberRow({required this.member, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 8, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F8FB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE1EDF5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.position,
                  style: const TextStyle(
                    color: Color(0xFF064C86),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  member.memberName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'حذف',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
          ),
        ],
      ),
    );
  }
}

class _EmptyEditorState extends StatelessWidget {
  const _EmptyEditorState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F8FB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'لا توجد أسماء مضافة بعد.',
        textAlign: TextAlign.center,
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _AddBoardMemberDialog extends StatefulWidget {
  const _AddBoardMemberDialog();

  @override
  State<_AddBoardMemberDialog> createState() => _AddBoardMemberDialogState();
}

class _AddBoardMemberDialogState extends State<_AddBoardMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  final _position = TextEditingController();
  final _memberName = TextEditingController();

  @override
  void dispose() {
    _position.dispose();
    _memberName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Text('إضافة عضو مجلس إدارة'),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _position,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'المنصب',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'اكتب المنصب'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _memberName,
                decoration: const InputDecoration(
                  labelText: 'الاسم',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'اكتب الاسم' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton.icon(
            onPressed: () {
              if (!_formKey.currentState!.validate()) return;
              Navigator.pop(
                context,
                _BoardMemberDraft(
                  position: _position.text,
                  memberName: _memberName.text,
                ),
              );
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('إضافة'),
          ),
        ],
      ),
    );
  }
}

class _BoardMemberDraft {
  final String position;
  final String memberName;

  const _BoardMemberDraft({required this.position, required this.memberName});
}
