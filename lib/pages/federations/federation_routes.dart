import 'package:flutter/widgets.dart';

import 'federation_data.dart';
import 'pages/aquatics_federation_page.dart';
import 'pages/athletics_federation_page.dart';
import 'pages/basketball_federation_page.dart';
import 'pages/bowling_federation_page.dart';
import 'pages/boxing_federation_page.dart';
import 'pages/cycling_federation_page.dart';
import 'pages/equestrian_federation_page.dart';
import 'pages/fencing_federation_page.dart';
import 'pages/football_federation_page.dart';
import 'pages/gymnastics_federation_page.dart';
import 'pages/handball_federation_page.dart';
import 'pages/judo_federation_page.dart';
import 'pages/school_sports_federation_page.dart';
import 'pages/shooting_federation_page.dart';
import 'pages/sports_for_all_federation_page.dart';
import 'pages/squash_federation_page.dart';
import 'pages/table_tennis_federation_page.dart';
import 'pages/taekwondo_federation_page.dart';
import 'pages/tennis_federation_page.dart';
import 'pages/volleyball_federation_page.dart';
import 'pages/weightlifting_federation_page.dart';

Widget buildFederationPage(Federation federation) {
  return switch (federation.id) {
    'football' => const FootballFederationPage(),
    'basketball' => const BasketballFederationPage(),
    'volleyball' => const VolleyballFederationPage(),
    'tennis' => const TennisFederationPage(),
    'aquatics' => const AquaticsFederationPage(),
    'cycling' => const CyclingFederationPage(),
    'weightlifting' => const WeightliftingFederationPage(),
    'equestrian' => const EquestrianFederationPage(),
    'athletics' => const AthleticsFederationPage(),
    'handball' => const HandballFederationPage(),
    'judo' => const JudoFederationPage(),
    'boxing' => const BoxingFederationPage(),
    'taekwondo' => const TaekwondoFederationPage(),
    'shooting' => const ShootingFederationPage(),
    'fencing' => const FencingFederationPage(),
    'school_sports' => const SchoolSportsFederationPage(),
    'gymnastics' => const GymnasticsFederationPage(),
    'squash' => const SquashFederationPage(),
    'table_tennis' => const TableTennisFederationPage(),
    'bowling' => const BowlingFederationPage(),
    'sports_for_all' => const SportsForAllFederationPage(),
    _ => const FootballFederationPage(),
  };
}
