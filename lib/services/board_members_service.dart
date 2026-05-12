import 'package:supabase_flutter/supabase_flutter.dart';

class BoardMembersService {
  final SupabaseClient _client;

  BoardMembersService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Stream<List<BoardMember>> watchBoardMembers({
    required String ownerType,
    required String ownerId,
  }) {
    return Stream<Object?>.periodic(const Duration(seconds: 5))
        .startWith(null)
        .asyncMap(
          (_) => getBoardMembers(ownerType: ownerType, ownerId: ownerId),
        );
  }

  Future<List<BoardMember>> getBoardMembers({
    required String ownerType,
    required String ownerId,
  }) async {
    final query = _client
        .from('board_members')
        .select()
        .eq('owner_type', ownerType);
    final rows = await _ownerQuery(
      query,
      ownerType,
      ownerId,
    ).order('sort_order').order('created_at');

    final members = [
      for (final row in rows.whereType<Map>())
        BoardMember.fromSupabase(row.cast<String, dynamic>()),
    ];
    members.sort((a, b) {
      final orderCompare = a.sortOrder.compareTo(b.sortOrder);
      if (orderCompare != 0) return orderCompare;
      return a.createdAt.compareTo(b.createdAt);
    });
    return members;
  }

  Future<BoardMember> addBoardMember({
    required String ownerType,
    required String ownerId,
    required String position,
    required String memberName,
    required int sortOrder,
  }) async {
    final nextSortOrder = await _nextSortOrder(
      ownerType: ownerType,
      ownerId: ownerId,
      fallback: sortOrder,
    );
    final row = {
      'owner_type': ownerType,
      'position': position.trim(),
      'member_name': memberName.trim(),
      'sort_order': nextSortOrder,
      'created_by': _client.auth.currentUser?.id,
      if (ownerType == 'federation') 'federation_id': ownerId,
      if (ownerType == 'club') 'club_id': ownerId,
      if (ownerType == 'committee') 'committee_id': ownerId,
    };
    final inserted = await _client
        .from('board_members')
        .insert(row)
        .select()
        .single();
    return BoardMember.fromSupabase(inserted);
  }

  Future<int> _nextSortOrder({
    required String ownerType,
    required String ownerId,
    required int fallback,
  }) async {
    final query = _client
        .from('board_members')
        .select('sort_order')
        .eq('owner_type', ownerType);
    final rows = await _ownerQuery(
      query,
      ownerType,
      ownerId,
    ).order('sort_order', ascending: false).limit(1);
    if (rows.isEmpty) return fallback;
    final current = rows.first['sort_order'];
    final currentOrder = current is int
        ? current
        : int.tryParse(current?.toString() ?? '');
    return (currentOrder ?? fallback - 1) + 1;
  }

  Future<void> deleteBoardMember(String id) async {
    await _client.from('board_members').delete().eq('id', id);
  }

  PostgrestFilterBuilder<List<dynamic>> _ownerQuery(
    PostgrestFilterBuilder<List<dynamic>> query,
    String ownerType,
    String ownerId,
  ) {
    return switch (ownerType) {
      'federation' => query.eq('federation_id', ownerId),
      'committee' => query.eq('committee_id', ownerId),
      _ => query.eq('club_id', ownerId),
    };
  }
}

class BoardMember {
  final String id;
  final String position;
  final String memberName;
  final int sortOrder;
  final DateTime createdAt;

  const BoardMember({
    required this.id,
    required this.position,
    required this.memberName,
    required this.sortOrder,
    required this.createdAt,
  });

  factory BoardMember.fromSupabase(Map<String, dynamic> data) {
    return BoardMember(
      id: data['id']?.toString() ?? '',
      position: data['position']?.toString() ?? '',
      memberName: data['member_name']?.toString() ?? '',
      sortOrder: data['sort_order'] is int
          ? data['sort_order'] as int
          : int.tryParse(data['sort_order']?.toString() ?? '') ?? 0,
      createdAt:
          DateTime.tryParse(data['created_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

extension _StartWith<T> on Stream<T> {
  Stream<T> startWith(T value) async* {
    yield value;
    yield* this;
  }
}
