import 'package:supabase_flutter/supabase_flutter.dart';

class PublicProfileService {
  final SupabaseClient _client;

  PublicProfileService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Future<List<PublicProfileSummary>> searchProfiles(String query) async {
    final clean = query.trim();
    if (clean.length < 2) return const [];

    final rows = await _client.rpc(
      'search_public_profiles',
      params: {'search_text': clean},
    );

    return [
      for (final row in rows)
        PublicProfileSummary.fromRow((row as Map).cast<String, dynamic>()),
    ];
  }

  Future<PublicProfileDetails?> loadProfile(String profileId) async {
    final rows = await _client.rpc(
      'get_public_profile',
      params: {'target_profile_id': profileId},
    );
    if (rows is! List || rows.isEmpty) return null;
    return PublicProfileDetails.fromRow(
      (rows.first as Map).cast<String, dynamic>(),
    );
  }
}

class PublicProfileSummary {
  final String id;
  final String name;
  final String role;
  final String sportType;
  final String sportJob;
  final String federationName;
  final String clubName;

  const PublicProfileSummary({
    required this.id,
    required this.name,
    required this.role,
    required this.sportType,
    required this.sportJob,
    required this.federationName,
    required this.clubName,
  });

  factory PublicProfileSummary.fromRow(Map<String, dynamic> row) {
    final extra = (row['extra_info'] as Map?)?.cast<String, dynamic>() ?? {};
    final sportInfo =
        (extra['sportInfo'] as Map?)?.cast<String, dynamic>() ?? {};
    final federation =
        (row['federations'] as Map?)?.cast<String, dynamic>() ?? {};
    final club = (row['clubs'] as Map?)?.cast<String, dynamic>() ?? {};
    final federationTitle =
        row['federation_title']?.toString() ?? federation['title']?.toString();
    final clubTitle =
        row['club_title']?.toString() ?? club['title']?.toString();

    return PublicProfileSummary(
      id: row['profile_id']?.toString() ?? '',
      name: row['full_name']?.toString() ?? '',
      role: row['profile_type']?.toString() ?? '',
      sportType: row['sport_type']?.toString().isNotEmpty == true
          ? row['sport_type'].toString()
          : sportInfo['sportType']?.toString() ?? '',
      sportJob: row['sport_job']?.toString().isNotEmpty == true
          ? row['sport_job'].toString()
          : sportInfo['sportJob']?.toString() ?? '',
      federationName: federationTitle?.isNotEmpty == true
          ? federationTitle!
          : sportInfo['federationName']?.toString() ?? '',
      clubName: clubTitle?.isNotEmpty == true
          ? clubTitle!
          : sportInfo['clubName']?.toString() ?? '',
    );
  }

  String get roleLabel {
    return switch (role) {
      'coach' => 'مدرب',
      'referee' => 'حكم',
      _ => 'لاعب',
    };
  }

  String get subtitle {
    final parts = [
      roleLabel,
      if (sportType.trim().isNotEmpty) sportType.trim(),
      if (federationName.trim().isNotEmpty) federationName.trim(),
      if (clubName.trim().isNotEmpty) clubName.trim(),
    ];
    return parts.join(' - ');
  }
}

class PublicProfileDetails extends PublicProfileSummary {
  final String gender;
  final String birthDate;
  final String nationality;
  final String sportsNotes;
  final String roleExperience;
  final String trainingExperience;
  final String trainedPlayers;
  final List<Map<String, dynamic>> achievements;

  const PublicProfileDetails({
    required super.id,
    required super.name,
    required super.role,
    required super.sportType,
    required super.sportJob,
    required super.federationName,
    required super.clubName,
    required this.gender,
    required this.birthDate,
    required this.nationality,
    required this.sportsNotes,
    required this.roleExperience,
    required this.trainingExperience,
    required this.trainedPlayers,
    required this.achievements,
  });

  factory PublicProfileDetails.fromRow(Map<String, dynamic> row) {
    final summary = PublicProfileSummary.fromRow(row);
    final extra = (row['extra_info'] as Map?)?.cast<String, dynamic>() ?? {};
    final sportInfo =
        (extra['sportInfo'] as Map?)?.cast<String, dynamic>() ?? {};
    final achievementRows = row['achievements'] is List
        ? [
            for (final item in row['achievements'])
              if (item is Map) item.cast<String, dynamic>(),
          ]
        : <Map<String, dynamic>>[];

    return PublicProfileDetails(
      id: summary.id,
      name: summary.name,
      role: summary.role,
      sportType: summary.sportType,
      sportJob: summary.sportJob,
      federationName: summary.federationName,
      clubName: summary.clubName,
      gender: row['gender']?.toString() ?? '',
      birthDate: row['birth_date']?.toString() ?? '',
      nationality: row['nationality']?.toString() ?? '',
      sportsNotes: sportInfo['sportsNotes']?.toString() ?? '',
      roleExperience: sportInfo['roleExperience']?.toString() ?? '',
      trainingExperience: sportInfo['trainingExperience']?.toString() ?? '',
      trainedPlayers: sportInfo['trainedPlayers']?.toString() ?? '',
      achievements: achievementRows,
    );
  }
}
