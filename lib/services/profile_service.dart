import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  final SupabaseClient _client;

  ProfileService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Future<UserProfileData> loadProfile({
    required String uid,
    required String role,
  }) async {
    final userRow = await _client
        .from('profiles')
        .select()
        .eq('id', uid)
        .maybeSingle();
    final profileRow = await _client
        .from('athlete_profiles')
        .select('*, federations(title), clubs(title)')
        .eq('profile_id', uid)
        .maybeSingle();

    return UserProfileData(
      uid: uid,
      role: role,
      userData: _userData(userRow),
      profileData: _profileData(profileRow),
    );
  }

  Future<void> updateProfile({
    required String uid,
    required String role,
    required Map<String, dynamic> userUpdates,
    required Map<String, dynamic> profileUpdates,
  }) async {
    if (userUpdates.isNotEmpty) {
      await _client
          .from('profiles')
          .update({
            if (userUpdates['displayName'] != null)
              'display_name': userUpdates['displayName'],
            if (userUpdates['phone'] != null) 'phone': userUpdates['phone'],
          })
          .eq('id', uid);
    }

    if (profileUpdates.isEmpty) return;

    final federationId = await _idByTitle(
      table: 'federations',
      title: profileUpdates['federationName']?.toString() ?? '',
    );
    final clubId = await _idByTitle(
      table: 'clubs',
      title: profileUpdates['clubName']?.toString() ?? '',
    );
    final existing = await _client
        .from('athlete_profiles')
        .select('extra_info')
        .eq('profile_id', uid)
        .maybeSingle();
    final extraInfo =
        (existing?['extra_info'] as Map?)?.cast<String, dynamic>() ?? {};
    final sportInfo =
        (extraInfo['sportInfo'] as Map?)?.cast<String, dynamic>() ?? {};

    await _client
        .from('athlete_profiles')
        .update({
          'full_name': profileUpdates['fullName']?.toString() ?? '',
          'birth_date': _dateOrNull(profileUpdates['birthDate']),
          'nationality': profileUpdates['nationality']?.toString() ?? '',
          'education': profileUpdates['education']?.toString() ?? '',
          'workplace': profileUpdates['workplace']?.toString() ?? '',
          'sport_type': profileUpdates['sportType']?.toString() ?? '',
          if (federationId != null) 'federation_id': federationId,
          if (clubId != null) 'club_id': clubId,
          'contact_info': profileUpdates['contactInfo'] ?? {},
          'extra_info': {
            ...extraInfo,
            'sportInfo': {
              ...sportInfo,
              'sportType': profileUpdates['sportType']?.toString() ?? '',
              'federationName':
                  profileUpdates['federationName']?.toString() ?? '',
              'clubName': profileUpdates['clubName']?.toString() ?? '',
            },
          },
        })
        .eq('profile_id', uid);
  }

  Future<String?> _idByTitle({
    required String table,
    required String title,
  }) async {
    if (title.trim().isEmpty) return null;
    final row = await _client
        .from(table)
        .select('id')
        .eq('title', title.trim())
        .maybeSingle();
    return row?['id']?.toString();
  }

  Map<String, dynamic> _userData(Map<String, dynamic>? row) {
    if (row == null) return {};
    return {
      'displayName': row['display_name']?.toString() ?? '',
      'phone': row['phone']?.toString() ?? '',
      'email': row['email']?.toString() ?? '',
      'civilId': row['civil_id']?.toString() ?? '',
      'status': row['status']?.toString() ?? '',
    };
  }

  Map<String, dynamic> _profileData(Map<String, dynamic>? row) {
    if (row == null) return {};
    final contactInfo =
        (row['contact_info'] as Map?)?.cast<String, dynamic>() ?? {};
    final extraInfo =
        (row['extra_info'] as Map?)?.cast<String, dynamic>() ?? {};
    final sportInfo =
        (extraInfo['sportInfo'] as Map?)?.cast<String, dynamic>() ?? {};
    final federation =
        (row['federations'] as Map?)?.cast<String, dynamic>() ?? {};
    final club = (row['clubs'] as Map?)?.cast<String, dynamic>() ?? {};

    return {
      'fullName': row['full_name']?.toString() ?? '',
      'civilId': '',
      'gender': row['gender']?.toString() ?? '',
      'birthDate': row['birth_date']?.toString() ?? '',
      'nationality': row['nationality']?.toString() ?? '',
      'education': row['education']?.toString() ?? '',
      'workplace': row['workplace']?.toString() ?? '',
      'sportType': row['sport_type']?.toString().isNotEmpty == true
          ? row['sport_type'].toString()
          : sportInfo['sportType']?.toString() ?? '',
      'federationName': federation['title']?.toString().isNotEmpty == true
          ? federation['title'].toString()
          : sportInfo['federationName']?.toString() ?? '',
      'clubName': club['title']?.toString().isNotEmpty == true
          ? club['title'].toString()
          : sportInfo['clubName']?.toString() ?? '',
      'contactInfo': contactInfo,
      'sportInfo': sportInfo,
    };
  }

  String? _dateOrNull(dynamic value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }
}

class UserProfileData {
  final String uid;
  final String role;
  final Map<String, dynamic> userData;
  final Map<String, dynamic> profileData;

  const UserProfileData({
    required this.uid,
    required this.role,
    required this.userData,
    required this.profileData,
  });
}
