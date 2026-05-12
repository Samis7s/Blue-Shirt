import 'package:supabase_flutter/supabase_flutter.dart';

class MessagingService {
  final SupabaseClient _client;

  MessagingService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Stream<int> watchUnreadCount(String uid) {
    return Stream<Object?>.periodic(
      const Duration(seconds: 8),
    ).startWith(null).asyncMap((_) => unreadCount(uid));
  }

  Stream<List<UserMessage>> watchMessages(String uid) {
    return Stream<Object?>.periodic(
      const Duration(seconds: 8),
    ).startWith(null).asyncMap((_) => getMessages(uid));
  }

  Future<int> unreadCount(String uid) async {
    final rows = await _client
        .from('user_messages')
        .select('id')
        .eq('recipient_id', uid)
        .filter('read_at', 'is', null);
    return rows.length;
  }

  Future<List<UserMessage>> getMessages(String uid) async {
    final rows = await _client
        .from('user_messages')
        .select()
        .eq('recipient_id', uid)
        .order('created_at', ascending: false);
    return [
      for (final row in rows.whereType<Map>())
        UserMessage.fromSupabase(row.cast<String, dynamic>()),
    ];
  }

  Future<void> markRead(String messageId) async {
    await _client
        .from('user_messages')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', messageId);
  }

  Future<List<MessageRecipient>> searchRecipients(String query) async {
    final rows = await _client.rpc(
      'search_message_recipients',
      params: {'search_text': query.trim()},
    );
    return [
      for (final row in rows)
        MessageRecipient.fromSupabase((row as Map).cast<String, dynamic>()),
    ];
  }

  Future<void> sendMessage({
    required String recipientId,
    required String title,
    required String body,
  }) async {
    await _client.rpc(
      'send_user_message',
      params: {
        'target_profile_id': recipientId,
        'message_title': title.trim(),
        'message_body': body.trim(),
      },
    );
  }
}

class UserMessage {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime? readAt;

  const UserMessage({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.readAt,
  });

  bool get isUnread => readAt == null;

  factory UserMessage.fromSupabase(Map<String, dynamic> data) {
    return UserMessage(
      id: data['id']?.toString() ?? '',
      title: data['title']?.toString() ?? '',
      body: data['body']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(data['created_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      readAt: DateTime.tryParse(data['read_at']?.toString() ?? ''),
    );
  }
}

class MessageRecipient {
  final String id;
  final String name;
  final String role;
  final String email;
  final String federationTitle;
  final String clubTitle;

  const MessageRecipient({
    required this.id,
    required this.name,
    required this.role,
    required this.email,
    required this.federationTitle,
    required this.clubTitle,
  });

  factory MessageRecipient.fromSupabase(Map<String, dynamic> data) {
    return MessageRecipient(
      id: data['profile_id']?.toString() ?? '',
      name: data['full_name']?.toString() ?? '',
      role: data['profile_type']?.toString() ?? '',
      email: data['email']?.toString() ?? '',
      federationTitle: data['federation_title']?.toString() ?? '',
      clubTitle: data['club_title']?.toString() ?? '',
    );
  }

  String get roleLabel {
    return switch (role) {
      'coach' => 'مدرب',
      'referee' => 'حكم',
      'club_admin' => 'إداري',
      _ => 'لاعب',
    };
  }

  String get subtitle {
    final parts = [
      roleLabel,
      if (federationTitle.trim().isNotEmpty) federationTitle.trim(),
      if (clubTitle.trim().isNotEmpty) clubTitle.trim(),
    ];
    return parts.join(' - ');
  }
}

extension _StartWith<T> on Stream<T> {
  Stream<T> startWith(T value) async* {
    yield value;
    yield* this;
  }
}
