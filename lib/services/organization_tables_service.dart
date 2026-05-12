import 'package:supabase_flutter/supabase_flutter.dart';

class OrganizationTablesService {
  final SupabaseClient _client;

  OrganizationTablesService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Stream<List<OrganizationAchievement>> watchAchievements({
    required String ownerType,
    required String ownerId,
  }) {
    return Stream<Object?>.periodic(const Duration(seconds: 5))
        .startWith(null)
        .asyncMap(
          (_) => getAchievements(ownerType: ownerType, ownerId: ownerId),
        );
  }

  Stream<List<OrganizationDocument>> watchDocuments({
    required String ownerType,
    required String ownerId,
  }) {
    return Stream<Object?>.periodic(const Duration(seconds: 5))
        .startWith(null)
        .asyncMap((_) => getDocuments(ownerType: ownerType, ownerId: ownerId));
  }

  Future<List<OrganizationAchievement>> getAchievements({
    required String ownerType,
    required String ownerId,
  }) async {
    final rows = await _selectOwnerRows(
      table: 'organization_achievements',
      ownerType: ownerType,
      ownerId: ownerId,
    );
    final items = [
      for (final row in rows.whereType<Map>())
        OrganizationAchievement.fromSupabase(row.cast<String, dynamic>()),
    ];
    items.sort(_sortRecords);
    return items;
  }

  Future<List<OrganizationDocument>> getDocuments({
    required String ownerType,
    required String ownerId,
  }) async {
    final rows = await _selectOwnerRows(
      table: 'organization_documents',
      ownerType: ownerType,
      ownerId: ownerId,
    );
    final items = [
      for (final row in rows.whereType<Map>())
        OrganizationDocument.fromSupabase(row.cast<String, dynamic>()),
    ];
    items.sort(_sortRecords);
    return items;
  }

  Future<void> addAchievement({
    required String ownerType,
    required String ownerId,
    required String year,
    required String achievement,
  }) async {
    final nextOrder = await _nextSortOrder(
      table: 'organization_achievements',
      ownerType: ownerType,
      ownerId: ownerId,
    );
    await _client
        .from('organization_achievements')
        .insert({
          'owner_type': ownerType,
          'year': year.trim(),
          'achievement': achievement.trim(),
          'sort_order': nextOrder,
          'created_by': _client.auth.currentUser?.id,
          if (ownerType == 'federation') 'federation_id': ownerId,
          if (ownerType == 'club') 'club_id': ownerId,
          if (ownerType == 'committee') 'committee_id': ownerId,
        })
        .select()
        .single();
  }

  Future<void> addDocument({
    required String ownerType,
    required String ownerId,
    required String title,
    required String pdfUrl,
  }) async {
    final nextOrder = await _nextSortOrder(
      table: 'organization_documents',
      ownerType: ownerType,
      ownerId: ownerId,
    );
    await _client
        .from('organization_documents')
        .insert({
          'owner_type': ownerType,
          'title': title.trim(),
          'pdf_url': pdfUrl.trim(),
          'sort_order': nextOrder,
          'created_by': _client.auth.currentUser?.id,
          if (ownerType == 'federation') 'federation_id': ownerId,
          if (ownerType == 'club') 'club_id': ownerId,
          if (ownerType == 'committee') 'committee_id': ownerId,
        })
        .select()
        .single();
  }

  Future<void> deleteAchievement(String id) async {
    await _client.from('organization_achievements').delete().eq('id', id);
  }

  Future<void> deleteDocument(String id) async {
    await _client.from('organization_documents').delete().eq('id', id);
  }

  Future<List<dynamic>> _selectOwnerRows({
    required String table,
    required String ownerType,
    required String ownerId,
  }) {
    final query = _client.from(table).select().eq('owner_type', ownerType);
    return _ownerQuery(
      query,
      ownerType,
      ownerId,
    ).order('sort_order').order('created_at');
  }

  Future<int> _nextSortOrder({
    required String table,
    required String ownerType,
    required String ownerId,
  }) async {
    final query = _client
        .from(table)
        .select('sort_order')
        .eq('owner_type', ownerType);
    final rows = await _ownerQuery(
      query,
      ownerType,
      ownerId,
    ).order('sort_order', ascending: false).limit(1);
    if (rows.isEmpty) return 0;
    final current = rows.first['sort_order'];
    final order = current is int
        ? current
        : int.tryParse(current?.toString() ?? '');
    return (order ?? -1) + 1;
  }

  int _sortRecords(_OrganizationRecord a, _OrganizationRecord b) {
    final orderCompare = a.sortOrder.compareTo(b.sortOrder);
    if (orderCompare != 0) return orderCompare;
    return a.createdAt.compareTo(b.createdAt);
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

abstract class _OrganizationRecord {
  int get sortOrder;
  DateTime get createdAt;
}

class OrganizationAchievement implements _OrganizationRecord {
  final String id;
  final String year;
  final String achievement;
  @override
  final int sortOrder;
  @override
  final DateTime createdAt;

  const OrganizationAchievement({
    required this.id,
    required this.year,
    required this.achievement,
    required this.sortOrder,
    required this.createdAt,
  });

  factory OrganizationAchievement.fromSupabase(Map<String, dynamic> data) {
    return OrganizationAchievement(
      id: data['id']?.toString() ?? '',
      year: data['year']?.toString() ?? '',
      achievement: data['achievement']?.toString() ?? '',
      sortOrder: _intValue(data['sort_order']),
      createdAt: _dateValue(data['created_at']),
    );
  }
}

class OrganizationDocument implements _OrganizationRecord {
  final String id;
  final String title;
  final String pdfUrl;
  @override
  final int sortOrder;
  @override
  final DateTime createdAt;

  const OrganizationDocument({
    required this.id,
    required this.title,
    required this.pdfUrl,
    required this.sortOrder,
    required this.createdAt,
  });

  factory OrganizationDocument.fromSupabase(Map<String, dynamic> data) {
    return OrganizationDocument(
      id: data['id']?.toString() ?? '',
      title: data['title']?.toString() ?? '',
      pdfUrl: data['pdf_url']?.toString() ?? '',
      sortOrder: _intValue(data['sort_order']),
      createdAt: _dateValue(data['created_at']),
    );
  }
}

int _intValue(Object? value) {
  return value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;
}

DateTime _dateValue(Object? value) {
  return DateTime.tryParse(value?.toString() ?? '') ??
      DateTime.fromMillisecondsSinceEpoch(0);
}

extension _StartWith<T> on Stream<T> {
  Stream<T> startWith(T value) async* {
    yield value;
    yield* this;
  }
}
