import 'club_data.dart';
import '../federations/federation_data.dart';

const Map<String, List<String>> federationClubIds = {
  'football': [
    'alnasr_club',
    'salmiya_club',
    'alshabab_club',
    'altadamon_club',
    'jahra_club',
    'alsahel_club',
    'sulaibikhat_club',
    'fahaheel_club',
    'alqurain_club',
    'yarmouk_club',
    'burgan_club',
    'qadsia_club',
    'alarabi_club',
    'kuwait_sc',
    'kazma_club',
    'khaitan_club',
  ],
  'equestrian': [
    'jabriya_equestrian_sports_club',
    'riders_equestrian_sports_club',
    'hawally_equestrian_sports_club',
    'wafra_equestrian_sports_club',
    'abdullah_almubarak_equestrian_club',
    'albidaa_equestrian_sports_club',
    'nabdh_equestrian_club',
    'alkout_equestrian_club',
    'fakhr_alajyal_equestrian_club',
    'alsakb_equestrian_club',
    'forsan_jleeb_equestrian_club',
    'kuwait_international_equestrian_club',
    'kuwait_equestrian_club',
    'mubarak_alkabeer_equestrian_club',
    'masayel_equestrian_club',
    'ahmadi_equestrian_club',
    'jahra_equestrian_club',
    'farwaniya_equestrian_club',
    'hunting_equestrian_club',
    'equestrian_sports_club',
    'kuwait_camel_racing_club',
    'subhan_equestrian_sports_club',
  ],
  'shooting': [
    'kuwait_national_shooting_club',
    'kuwait_shooting_sports_club',
    'bayan_kuwait_shooting_club',
  ],
};

String? federationIdForTitle(String? title) {
  if (title == null) return null;
  for (final federation in federations) {
    if (federation.title == title) return federation.id;
  }
  return null;
}

Club? clubByNullableId(String id) {
  for (final club in clubs) {
    if (club.id == id) return club;
  }
  return null;
}

List<Club> clubsForFederationTitle(String? federationTitle) {
  final federationId = federationIdForTitle(federationTitle);
  final clubIds = federationClubIds[federationId];
  if (clubIds == null) {
    final assignedClubIds = federationClubIds.values
        .expand((ids) => ids)
        .toSet();
    return clubs.where((club) => !assignedClubIds.contains(club.id)).toList();
  }
  return [
    for (final clubId in clubIds)
      if (clubByNullableId(clubId) != null) clubByNullableId(clubId)!,
  ];
}

String? validClubTitleForFederation(
  String? federationTitle,
  String? clubTitle,
) {
  if (clubTitle == null || clubTitle.trim().isEmpty) return null;
  final allowedTitles = clubsForFederationTitle(
    federationTitle,
  ).map((club) => club.title).toSet();
  return allowedTitles.contains(clubTitle) ? clubTitle : null;
}
