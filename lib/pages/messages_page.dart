import 'package:flutter/material.dart';

import '../services/messaging_service.dart';

const _brandBlue = Color(0xFF0C75BC);
const _deepBlue = Color(0xFF064C86);
const _pageBg = Color(0xFFF5F8FC);

class MessagesPage extends StatelessWidget {
  final String uid;

  const MessagesPage({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    final service = MessagingService();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _pageBg,
        appBar: AppBar(
          title: const Text('الرسائل'),
          centerTitle: true,
          backgroundColor: _deepBlue,
          foregroundColor: Colors.white,
        ),
        body: StreamBuilder<List<UserMessage>>(
          stream: service.watchMessages(uid),
          initialData: const [],
          builder: (context, snapshot) {
            final messages = snapshot.data ?? const <UserMessage>[];
            if (snapshot.connectionState == ConnectionState.waiting &&
                messages.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (messages.isEmpty) {
              return const _EmptyMessages();
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final message = messages[index];
                return _MessageTile(
                  message: message,
                  onTap: () async {
                    if (message.isUnread) {
                      await service.markRead(message.id);
                    }
                    if (!context.mounted) return;
                    await showDialog<void>(
                      context: context,
                      builder: (_) => _MessageDialog(message: message),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _MessageTile extends StatelessWidget {
  final UserMessage message;
  final VoidCallback onTap;

  const _MessageTile({required this.message, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: message.isUnread
                  ? _brandBlue.withValues(alpha: 0.35)
                  : const Color(0xFFE1EDF5),
            ),
            boxShadow: [
              BoxShadow(
                color: _deepBlue.withValues(alpha: 0.06),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    backgroundColor: _brandBlue.withValues(alpha: 0.12),
                    child: const Icon(Icons.notifications_rounded),
                  ),
                  if (message.isUnread)
                    PositionedDirectional(
                      top: -2,
                      end: -2,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _deepBlue,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      message.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF52616F),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageDialog extends StatelessWidget {
  final UserMessage message;

  const _MessageDialog({required this.message});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: Text(message.title),
        content: SingleChildScrollView(
          child: Text(message.body, style: const TextStyle(height: 1.7)),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('تم'),
          ),
        ],
      ),
    );
  }
}

class _EmptyMessages extends StatelessWidget {
  const _EmptyMessages();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_none_rounded, color: _brandBlue, size: 52),
            SizedBox(height: 12),
            Text(
              'لا توجد رسائل حالياً',
              style: TextStyle(color: _deepBlue, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
    );
  }
}
