import 'package:supabase_flutter/supabase_flutter.dart';

import '../pages/clubs/club_data.dart';
import '../pages/federations/federation_data.dart';

class SupabaseReferenceService {
  SupabaseReferenceService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<Federation>> fetchFederations() async {
    final rows = await _client
        .from('federations')
        .select('id,title,category,founded_year,logo_path,sort_order')
        .order('sort_order');

    return rows.map(_federationFromRow).toList();
  }

  Future<List<Club>> fetchClubs() async {
    final rows = await _client
        .from('clubs')
        .select('id,title,category,founded_year,logo_path,sort_order')
        .order('sort_order');

    return rows.map(_clubFromRow).toList();
  }

  Federation _federationFromRow(Map<String, dynamic> row) {
    final id = _readText(row, 'id');
    final local = _localFederationById(id);

    return Federation(
      id: id,
      title: _readText(row, 'title', fallback: local?.title ?? ''),
      category: _readText(row, 'category', fallback: local?.category ?? ''),
      foundedYear: _readText(
        row,
        'founded_year',
        fallback: local?.foundedYear ?? 'غير متوفر',
      ),
      logoAsset: _readText(row, 'logo_path', fallback: local?.logoAsset ?? ''),
      description: local?.description ?? '',
    );
  }

  Club _clubFromRow(Map<String, dynamic> row) {
    final id = _readText(row, 'id');
    final local = _localClubById(id);

    return Club(
      id: id,
      title: _readText(row, 'title', fallback: local?.title ?? ''),
      category: _readText(row, 'category', fallback: local?.category ?? ''),
      foundedYear: _readText(
        row,
        'founded_year',
        fallback: local?.foundedYear ?? '1960',
      ),
      logoAsset: _readText(row, 'logo_path', fallback: local?.logoAsset ?? ''),
    );
  }

  Federation? _localFederationById(String id) {
    for (final federation in federations) {
      if (federation.id == id) return federation;
    }
    return null;
  }

  Club? _localClubById(String id) {
    for (final club in clubs) {
      if (club.id == id) return club;
    }
    return null;
  }

  String _readText(
    Map<String, dynamic> row,
    String key, {
    String fallback = '',
  }) {
    final value = row[key];
    if (value == null) return fallback;
    final text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }
}
