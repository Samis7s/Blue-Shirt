import 'package:supabase_flutter/supabase_flutter.dart';

import '../pages/clubs/club_data.dart';
import '../pages/federations/federation_data.dart';
import 'supabase_reference_service.dart';

class AffiliatedEntitiesService {
  final SupabaseClient _client;
  final SupabaseReferenceService _referenceService;

  AffiliatedEntitiesService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client,
      _referenceService = SupabaseReferenceService(client: client);

  Stream<List<Club>> watchClubsForFederation(String federationId) {
    return Stream<Object?>.periodic(
      const Duration(seconds: 8),
    ).startWith(null).asyncMap((_) => getClubsForFederation(federationId));
  }

  Stream<List<Federation>> watchFederationsForClub(String clubId) {
    return Stream<Object?>.periodic(
      const Duration(seconds: 8),
    ).startWith(null).asyncMap((_) => getFederationsForClub(clubId));
  }

  Future<List<Club>> getClubsForFederation(String federationId) async {
    final rows = await _client
        .from('federation_clubs')
        .select('club_id, created_at')
        .eq('federation_id', federationId)
        .order('created_at');
    final clubIds = [
      for (final row in rows.whereType<Map>()) row['club_id']?.toString() ?? '',
    ].where((id) => id.isNotEmpty).toList();
    if (clubIds.isEmpty) return const [];

    final refs = await _safeFetchClubs();
    return [
      for (final id in clubIds)
        if (_clubById(refs, id) != null) _clubById(refs, id)!,
    ];
  }

  Future<List<Federation>> getFederationsForClub(String clubId) async {
    final rows = await _client
        .from('federation_clubs')
        .select('federation_id, created_at')
        .eq('club_id', clubId)
        .order('created_at');
    final federationIds = [
      for (final row in rows.whereType<Map>())
        row['federation_id']?.toString() ?? '',
    ].where((id) => id.isNotEmpty).toList();
    if (federationIds.isEmpty) return const [];

    final refs = await _safeFetchFederations();
    return [
      for (final id in federationIds)
        if (_federationById(refs, id) != null) _federationById(refs, id)!,
    ];
  }

  Future<List<Club>> _safeFetchClubs() async {
    try {
      final remote = await _referenceService.fetchClubs();
      return remote.isEmpty ? clubs : remote;
    } catch (_) {
      return clubs;
    }
  }

  Future<List<Federation>> _safeFetchFederations() async {
    try {
      final remote = await _referenceService.fetchFederations();
      return remote.isEmpty ? federations : remote;
    } catch (_) {
      return federations;
    }
  }

  Club? _clubById(List<Club> items, String id) {
    for (final club in items) {
      if (club.id == id) return club;
    }
    return null;
  }

  Federation? _federationById(List<Federation> items, String id) {
    for (final federation in items) {
      if (federation.id == id) return federation;
    }
    return null;
  }
}

extension _StartWith<T> on Stream<T> {
  Stream<T> startWith(T value) async* {
    yield value;
    yield* this;
  }
}
