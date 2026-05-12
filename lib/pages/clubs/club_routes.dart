import 'package:flutter/widgets.dart';

import 'pages/disabled_kuwait_sports_club_page.dart';
import 'pages/hawally_equestrian_sports_club_page.dart';
import 'pages/equestrian_sports_club_page.dart';
import 'pages/kuwait_karting_club_page.dart';
import 'pages/sheikh_sabah_alnasser_track_page.dart';
import 'pages/alkout_equestrian_club_page.dart';
import 'pages/qadsia_club_page.dart';
import 'pages/alarabi_club_page.dart';
import 'pages/kuwait_international_auto_motorcycle_club_page.dart';
import 'pages/kuwait_world_motorsports_club_page.dart';
import 'pages/fatayat_aloyoun_club_page.dart';
import 'pages/kuwait_sc_page.dart';
import 'pages/hunting_equestrian_club_page.dart';
import 'pages/kuwait_golf_club_page.dart';
import 'pages/kazma_club_page.dart';
import 'pages/fahaheel_club_page.dart';
import 'pages/salmiya_club_page.dart';
import 'pages/alshabab_club_page.dart';
import 'pages/yarmouk_club_page.dart';
import 'pages/alnasr_club_page.dart';
import 'pages/altadamon_club_page.dart';
import 'pages/khaitan_club_page.dart';
import 'pages/marine_sports_club_page.dart';
import 'pages/kuwait_sea_sports_club_page.dart';
import 'pages/jahra_club_page.dart';
import 'pages/alsahel_club_page.dart';
import 'pages/sulaibikhat_club_page.dart';
import 'pages/kuwait_deaf_sports_club_page.dart';
import 'pages/alfatat_club_page.dart';
import 'pages/challenge_disabled_sports_club_page.dart';
import 'pages/warba_disabled_sports_club_page.dart';
import 'pages/kuwait_national_shooting_club_page.dart';
import 'pages/baseball_sports_club_page.dart';
import 'pages/basel_alsabah_racing_club_page.dart';
import 'pages/jahra_equestrian_club_page.dart';
import 'pages/kuwait_bowling_sports_club_page.dart';
import 'pages/kuwait_diving_rescue_club_page.dart';
import 'pages/kuwait_camel_racing_club_page.dart';
import 'pages/kuwait_shooting_sports_club_page.dart';
import 'pages/kuwait_cricket_club_page.dart';
import 'pages/kuwait_mind_games_club_page.dart';
import 'pages/masayel_equestrian_club_page.dart';
import 'pages/burgan_club_page.dart';
import 'pages/salwa_alsabah_club_page.dart';
import 'pages/farwaniya_equestrian_club_page.dart';
import 'pages/alqurain_club_page.dart';
import 'pages/ahmadi_equestrian_club_page.dart';
import 'pages/mubarak_alkabeer_equestrian_club_page.dart';
import 'pages/altomouh_intellectual_disability_club_page.dart';
import 'pages/pigeons_birds_hobby_club_page.dart';
import 'pages/mind_games_sports_club_page.dart';
import 'pages/kuwait_winter_games_club_page.dart';
import 'pages/albidaa_equestrian_sports_club_page.dart';
import 'pages/jabriya_equestrian_sports_club_page.dart';
import 'pages/mubarak_alkabeer_disabled_club_page.dart';
import 'pages/albaseera_blind_sports_club_page.dart';
import 'pages/alerada_disabled_sports_club_page.dart';
import 'pages/club_965_motors_page.dart';
import 'pages/kuwait_auto_motorcycle_sports_club_page.dart';
import 'pages/kuwait_cycling_club_page.dart';
import 'pages/forsan_jleeb_equestrian_club_page.dart';
import 'pages/alsakb_equestrian_club_page.dart';
import 'pages/abdullah_almubarak_equestrian_club_page.dart';
import 'pages/nabdh_equestrian_club_page.dart';
import 'pages/kuwait_triathlon_club_page.dart';
import 'pages/kuwait_badminton_club_page.dart';
import 'pages/inspire_kuwait_auto_motorcycle_club_page.dart';
import 'pages/riders_equestrian_sports_club_page.dart';
import 'pages/fakhr_alajyal_equestrian_club_page.dart';
import 'pages/kuwait_esports_club_page.dart';
import 'pages/kuwait_modern_pentathlon_club_page.dart';
import 'pages/kuwait_classic_car_racing_club_page.dart';
import 'pages/kuwait_padel_club_page.dart';
import 'pages/bayan_kuwait_shooting_club_page.dart';
import 'pages/kuwait_equestrian_club_page.dart';
import 'pages/kuwait_international_equestrian_club_page.dart';
import 'pages/wafra_equestrian_sports_club_page.dart';
import 'pages/subhan_equestrian_sports_club_page.dart';
import 'pages/kuwait_air_sports_club_page.dart';

Widget clubPageFor(String id) {
  return switch (id) {
    'disabled_kuwait_sports_club' => DisabledKuwaitSportsClubPage(),
    'hawally_equestrian_sports_club' => HawallyEquestrianSportsClubPage(),
    'equestrian_sports_club' => EquestrianSportsClubPage(),
    'kuwait_karting_club' => KuwaitKartingClubPage(),
    'sheikh_sabah_alnasser_track' => SheikhSabahAlnasserTrackPage(),
    'alkout_equestrian_club' => AlkoutEquestrianClubPage(),
    'qadsia_club' => QadsiaClubPage(),
    'alarabi_club' => AlarabiClubPage(),
    'kuwait_international_auto_motorcycle_club' =>
      KuwaitInternationalAutoMotorcycleClubPage(),
    'kuwait_world_motorsports_club' => KuwaitWorldMotorsportsClubPage(),
    'fatayat_aloyoun_club' => FatayatAloyounClubPage(),
    'kuwait_sc' => KuwaitScPage(),
    'hunting_equestrian_club' => HuntingEquestrianClubPage(),
    'kuwait_golf_club' => KuwaitGolfClubPage(),
    'kazma_club' => KazmaClubPage(),
    'fahaheel_club' => FahaheelClubPage(),
    'salmiya_club' => SalmiyaClubPage(),
    'alshabab_club' => AlshababClubPage(),
    'yarmouk_club' => YarmoukClubPage(),
    'alnasr_club' => AlnasrClubPage(),
    'altadamon_club' => AltadamonClubPage(),
    'khaitan_club' => KhaitanClubPage(),
    'marine_sports_club' => MarineSportsClubPage(),
    'kuwait_sea_sports_club' => KuwaitSeaSportsClubPage(),
    'jahra_club' => JahraClubPage(),
    'alsahel_club' => AlsahelClubPage(),
    'sulaibikhat_club' => SulaibikhatClubPage(),
    'kuwait_deaf_sports_club' => KuwaitDeafSportsClubPage(),
    'alfatat_club' => AlfatatClubPage(),
    'challenge_disabled_sports_club' => ChallengeDisabledSportsClubPage(),
    'warba_disabled_sports_club' => WarbaDisabledSportsClubPage(),
    'kuwait_national_shooting_club' => KuwaitNationalShootingClubPage(),
    'baseball_sports_club' => BaseballSportsClubPage(),
    'basel_alsabah_racing_club' => BaselAlsabahRacingClubPage(),
    'jahra_equestrian_club' => JahraEquestrianClubPage(),
    'kuwait_bowling_sports_club' => KuwaitBowlingSportsClubPage(),
    'kuwait_diving_rescue_club' => KuwaitDivingRescueClubPage(),
    'kuwait_camel_racing_club' => KuwaitCamelRacingClubPage(),
    'kuwait_shooting_sports_club' => KuwaitShootingSportsClubPage(),
    'kuwait_cricket_club' => KuwaitCricketClubPage(),
    'kuwait_mind_games_club' => KuwaitMindGamesClubPage(),
    'masayel_equestrian_club' => MasayelEquestrianClubPage(),
    'burgan_club' => BurganClubPage(),
    'salwa_alsabah_club' => SalwaAlsabahClubPage(),
    'farwaniya_equestrian_club' => FarwaniyaEquestrianClubPage(),
    'alqurain_club' => AlqurainClubPage(),
    'ahmadi_equestrian_club' => AhmadiEquestrianClubPage(),
    'mubarak_alkabeer_equestrian_club' => MubarakAlkabeerEquestrianClubPage(),
    'altomouh_intellectual_disability_club' =>
      AltomouhIntellectualDisabilityClubPage(),
    'pigeons_birds_hobby_club' => PigeonsBirdsHobbyClubPage(),
    'mind_games_sports_club' => MindGamesSportsClubPage(),
    'kuwait_winter_games_club' => KuwaitWinterGamesClubPage(),
    'albidaa_equestrian_sports_club' => AlbidaaEquestrianSportsClubPage(),
    'jabriya_equestrian_sports_club' => JabriyaEquestrianSportsClubPage(),
    'mubarak_alkabeer_disabled_club' => MubarakAlkabeerDisabledClubPage(),
    'albaseera_blind_sports_club' => AlbaseeraBlindSportsClubPage(),
    'alerada_disabled_sports_club' => AleradaDisabledSportsClubPage(),
    'club_965_motors' => Club965MotorsPage(),
    'kuwait_auto_motorcycle_sports_club' =>
      KuwaitAutoMotorcycleSportsClubPage(),
    'kuwait_cycling_club' => KuwaitCyclingClubPage(),
    'forsan_jleeb_equestrian_club' => ForsanJleebEquestrianClubPage(),
    'alsakb_equestrian_club' => AlsakbEquestrianClubPage(),
    'abdullah_almubarak_equestrian_club' =>
      AbdullahAlmubarakEquestrianClubPage(),
    'nabdh_equestrian_club' => NabdhEquestrianClubPage(),
    'kuwait_triathlon_club' => KuwaitTriathlonClubPage(),
    'kuwait_badminton_club' => KuwaitBadmintonClubPage(),
    'inspire_kuwait_auto_motorcycle_club' =>
      InspireKuwaitAutoMotorcycleClubPage(),
    'riders_equestrian_sports_club' => RidersEquestrianSportsClubPage(),
    'fakhr_alajyal_equestrian_club' => FakhrAlajyalEquestrianClubPage(),
    'kuwait_esports_club' => KuwaitEsportsClubPage(),
    'kuwait_modern_pentathlon_club' => KuwaitModernPentathlonClubPage(),
    'kuwait_classic_car_racing_club' => KuwaitClassicCarRacingClubPage(),
    'kuwait_padel_club' => KuwaitPadelClubPage(),
    'bayan_kuwait_shooting_club' => BayanKuwaitShootingClubPage(),
    'kuwait_equestrian_club' => KuwaitEquestrianClubPage(),
    'kuwait_international_equestrian_club' =>
      KuwaitInternationalEquestrianClubPage(),
    'wafra_equestrian_sports_club' => WafraEquestrianSportsClubPage(),
    'subhan_equestrian_sports_club' => SubhanEquestrianSportsClubPage(),
    'kuwait_air_sports_club' => KuwaitAirSportsClubPage(),
    _ => DisabledKuwaitSportsClubPage(),
  };
}
