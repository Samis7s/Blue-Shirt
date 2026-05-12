import 'package:flutter/material.dart';

import '../services/organization_tables_service.dart';

class OrganizationAchievementsEditor extends StatefulWidget {
  final String ownerType;
  final String ownerId;

  const OrganizationAchievementsEditor({
    super.key,
    required this.ownerType,
    required this.ownerId,
  });

  @override
  State<OrganizationAchievementsEditor> createState() =>
      _OrganizationAchievementsEditorState();
}

class _OrganizationAchievementsEditorState
    extends State<OrganizationAchievementsEditor> {
  final _service = OrganizationTablesService();
  late Future<List<OrganizationAchievement>> _future;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<OrganizationAchievement>> _load() {
    return _service.getAchievements(
      ownerType: widget.ownerType,
      ownerId: widget.ownerId,
    );
  }

  void _refresh() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<OrganizationAchievement>>(
      future: _future,
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <OrganizationAchievement>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: _busy ? null : _add,
              icon: const Icon(Icons.add_rounded),
              label: const Text('إضافة إنجاز'),
            ),
            const SizedBox(height: 12),
            if (snapshot.connectionState == ConnectionState.waiting &&
                items.isEmpty)
              const Center(child: CircularProgressIndicator())
            else if (items.isEmpty)
              const _EmptyEditorState('لا توجد إنجازات مضافة بعد.')
            else
              for (final item in items)
                _EditableRow(
                  title: item.year,
                  subtitle: item.achievement,
                  onDelete: _busy ? null : () => _delete(item),
                ),
          ],
        );
      },
    );
  }

  Future<void> _add() async {
    final draft = await showDialog<_AchievementDraft>(
      context: context,
      builder: (_) => const _AddAchievementDialog(),
    );
    if (draft == null) return;

    setState(() => _busy = true);
    try {
      await _service.addAchievement(
        ownerType: widget.ownerType,
        ownerId: widget.ownerId,
        year: draft.year,
        achievement: draft.achievement,
      );
      _refresh();
      _message('تمت إضافة الإنجاز');
    } catch (_) {
      final items = await _load();
      final added = items.any(
        (item) =>
            item.year.trim() == draft.year.trim() &&
            item.achievement.trim() == draft.achievement.trim(),
      );
      if (added) {
        _refresh();
        _message('تمت إضافة الإنجاز');
      } else {
        _message('تعذر إضافة الإنجاز. تأكد من الصلاحية وحاول مرة أخرى.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(OrganizationAchievement item) async {
    if (!await _confirmDelete(context, 'حذف الإنجاز؟')) return;
    setState(() => _busy = true);
    try {
      await _service.deleteAchievement(item.id);
      _refresh();
      _message('تم حذف الإنجاز');
    } catch (_) {
      final items = await _load();
      final deleted = !items.any((entry) => entry.id == item.id);
      if (deleted) {
        _refresh();
        _message('تم حذف الإنجاز');
      } else {
        _message('تعذر حذف الإنجاز');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

class OrganizationDocumentsEditor extends StatefulWidget {
  final String ownerType;
  final String ownerId;

  const OrganizationDocumentsEditor({
    super.key,
    required this.ownerType,
    required this.ownerId,
  });

  @override
  State<OrganizationDocumentsEditor> createState() =>
      _OrganizationDocumentsEditorState();
}

class _OrganizationDocumentsEditorState
    extends State<OrganizationDocumentsEditor> {
  final _service = OrganizationTablesService();
  late Future<List<OrganizationDocument>> _future;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<OrganizationDocument>> _load() {
    return _service.getDocuments(
      ownerType: widget.ownerType,
      ownerId: widget.ownerId,
    );
  }

  void _refresh() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<OrganizationDocument>>(
      future: _future,
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <OrganizationDocument>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: _busy ? null : _add,
              icon: const Icon(Icons.add_rounded),
              label: const Text('إضافة قانون أو شعار'),
            ),
            const SizedBox(height: 12),
            if (snapshot.connectionState == ConnectionState.waiting &&
                items.isEmpty)
              const Center(child: CircularProgressIndicator())
            else if (items.isEmpty)
              const _EmptyEditorState('لا توجد قوانين أو شعارات مضافة بعد.')
            else
              for (final item in items)
                _EditableRow(
                  title: item.title,
                  subtitle: item.pdfUrl,
                  onDelete: _busy ? null : () => _delete(item),
                ),
          ],
        );
      },
    );
  }

  Future<void> _add() async {
    final draft = await showDialog<_DocumentDraft>(
      context: context,
      builder: (_) => const _AddDocumentDialog(),
    );
    if (draft == null) return;

    setState(() => _busy = true);
    try {
      await _service.addDocument(
        ownerType: widget.ownerType,
        ownerId: widget.ownerId,
        title: draft.title,
        pdfUrl: draft.pdfUrl,
      );
      _refresh();
      _message('تمت إضافة الرابط');
    } catch (_) {
      final items = await _load();
      final added = items.any(
        (item) =>
            item.title.trim() == draft.title.trim() &&
            item.pdfUrl.trim() == draft.pdfUrl.trim(),
      );
      if (added) {
        _refresh();
        _message('تمت إضافة الرابط');
      } else {
        _message('تعذر إضافة الرابط. تأكد من الصلاحية وحاول مرة أخرى.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(OrganizationDocument item) async {
    if (!await _confirmDelete(context, 'حذف القانون أو الشعار؟')) return;
    setState(() => _busy = true);
    try {
      await _service.deleteDocument(item.id);
      _refresh();
      _message('تم الحذف');
    } catch (_) {
      final items = await _load();
      final deleted = !items.any((entry) => entry.id == item.id);
      if (deleted) {
        _refresh();
        _message('تم الحذف');
      } else {
        _message('تعذر الحذف');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

class _EditableRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onDelete;

  const _EditableRow({
    required this.title,
    required this.subtitle,
    required this.onDelete,
  });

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
                  title,
                  style: const TextStyle(
                    color: Color(0xFF064C86),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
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
  final String text;

  const _EmptyEditorState(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F8FB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _AddAchievementDialog extends StatefulWidget {
  const _AddAchievementDialog();

  @override
  State<_AddAchievementDialog> createState() => _AddAchievementDialogState();
}

class _AddAchievementDialogState extends State<_AddAchievementDialog> {
  final _formKey = GlobalKey<FormState>();
  final _year = TextEditingController();
  final _achievement = TextEditingController();

  @override
  void dispose() {
    _year.dispose();
    _achievement.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _DialogShell(
      title: 'إضافة إنجاز',
      formKey: _formKey,
      children: [
        TextFormField(
          controller: _year,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'السنة',
            border: OutlineInputBorder(),
          ),
          validator: _required('اكتب السنة'),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _achievement,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'الإنجاز',
            border: OutlineInputBorder(),
          ),
          validator: _required('اكتب الإنجاز'),
        ),
      ],
      onSubmit: () =>
          _AchievementDraft(year: _year.text, achievement: _achievement.text),
    );
  }
}

class _AddDocumentDialog extends StatefulWidget {
  const _AddDocumentDialog();

  @override
  State<_AddDocumentDialog> createState() => _AddDocumentDialogState();
}

class _AddDocumentDialogState extends State<_AddDocumentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _pdfUrl = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _pdfUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _DialogShell(
      title: 'إضافة قانون أو شعار',
      formKey: _formKey,
      children: [
        TextFormField(
          controller: _title,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'القانون أو الشعار',
            border: OutlineInputBorder(),
          ),
          validator: _required('اكتب العنوان'),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _pdfUrl,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'رابط PDF',
            border: OutlineInputBorder(),
          ),
          validator: _required('أدخل رابط PDF'),
        ),
      ],
      onSubmit: () => _DocumentDraft(title: _title.text, pdfUrl: _pdfUrl.text),
    );
  }
}

class _DialogShell<T> extends StatelessWidget {
  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  final T Function() onSubmit;

  const _DialogShell({
    required this.title,
    required this.formKey,
    required this.children,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: Text(title),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: children),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton.icon(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(context, onSubmit());
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('إضافة'),
          ),
        ],
      ),
    );
  }
}

FormFieldValidator<String> _required(String message) {
  return (value) => value == null || value.trim().isEmpty ? message : null;
}

Future<bool> _confirmDelete(BuildContext context, String title) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: Text(title),
        content: const Text('هل تريد حذف هذا العنصر؟'),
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
  return confirmed == true;
}

class _AchievementDraft {
  final String year;
  final String achievement;

  const _AchievementDraft({required this.year, required this.achievement});
}

class _DocumentDraft {
  final String title;
  final String pdfUrl;

  const _DocumentDraft({required this.title, required this.pdfUrl});
}
