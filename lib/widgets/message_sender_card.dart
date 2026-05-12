import 'package:flutter/material.dart';

import '../services/messaging_service.dart';

class MessageSenderCard extends StatefulWidget {
  const MessageSenderCard({super.key});

  @override
  State<MessageSenderCard> createState() => _MessageSenderCardState();
}

class _MessageSenderCardState extends State<MessageSenderCard> {
  final _service = MessagingService();
  final _search = TextEditingController();
  final _title = TextEditingController();
  final _body = TextEditingController();
  List<MessageRecipient> _recipients = const [];
  MessageRecipient? _selected;
  bool _loading = false;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _loadRecipients('');
  }

  @override
  void dispose() {
    _search.dispose();
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedRecipient = _selected == null
        ? null
        : _recipientById(_recipients, _selected!.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _search,
          onChanged: _loadRecipients,
          decoration: const InputDecoration(
            labelText: 'ابحث عن لاعب / مدرب / حكم / إداري',
            prefixIcon: Icon(Icons.search_rounded),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_recipients.isEmpty)
          const Text(
            'لا توجد نتائج متاحة للإرسال حالياً.',
            textAlign: TextAlign.center,
          )
        else
          DropdownButtonFormField<MessageRecipient>(
            key: ValueKey(selectedRecipient?.id ?? 'empty-recipient'),
            initialValue: selectedRecipient,
            items: [
              for (final recipient in _recipients)
                DropdownMenuItem(
                  value: recipient,
                  child: Text(
                    '${recipient.name} - ${recipient.subtitle}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) => setState(() => _selected = value),
            decoration: const InputDecoration(
              labelText: 'المستلم',
              border: OutlineInputBorder(),
            ),
          ),
        const SizedBox(height: 10),
        TextField(
          controller: _title,
          decoration: const InputDecoration(
            labelText: 'عنوان الرسالة',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _body,
          minLines: 4,
          maxLines: 7,
          decoration: const InputDecoration(
            labelText: 'محتوى الرسالة',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _sending ? null : _send,
          icon: _sending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send_rounded),
          label: Text(_sending ? 'جاري الإرسال...' : 'إرسال الرسالة'),
        ),
      ],
    );
  }

  Future<void> _loadRecipients(String query) async {
    setState(() => _loading = true);
    try {
      final results = await _service.searchRecipients(query);
      final uniqueResults = _uniqueRecipients(results);
      if (!mounted) return;
      setState(() {
        _recipients = uniqueResults;
        final current = _selected == null
            ? null
            : _recipientById(uniqueResults, _selected!.id);
        _selected =
            current ?? (uniqueResults.isEmpty ? null : uniqueResults.first);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _recipients = const [];
        _selected = null;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    final recipient = _selected;
    if (recipient == null) {
      _message('اختر المستلم أولاً');
      return;
    }
    if (_title.text.trim().isEmpty || _body.text.trim().isEmpty) {
      _message('اكتب عنوان الرسالة ومحتواها');
      return;
    }

    setState(() => _sending = true);
    try {
      await _service.sendMessage(
        recipientId: recipient.id,
        title: _title.text,
        body: _body.text,
      );
      _title.clear();
      _body.clear();
      _message('تم إرسال الرسالة');
    } catch (_) {
      _message('تعذر إرسال الرسالة. تأكد من الصلاحية وحاول مرة أخرى.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  List<MessageRecipient> _uniqueRecipients(List<MessageRecipient> recipients) {
    final seen = <String>{};
    final unique = <MessageRecipient>[];
    for (final recipient in recipients) {
      final id = recipient.id.trim();
      if (id.isEmpty || seen.contains(id)) continue;
      seen.add(id);
      unique.add(recipient);
    }
    return unique;
  }

  MessageRecipient? _recipientById(
    List<MessageRecipient> recipients,
    String id,
  ) {
    for (final recipient in recipients) {
      if (recipient.id == id) return recipient;
    }
    return null;
  }
}
