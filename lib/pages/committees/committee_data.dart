import 'package:flutter/material.dart';

class SportsCommittee {
  final String id;
  final String title;
  final String subtitle;
  final String logoAsset;
  final String heroIcon;
  final String description;
  final String gamesTitle;
  final IconData icon;

  const SportsCommittee({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.logoAsset,
    required this.heroIcon,
    required this.description,
    required this.gamesTitle,
    required this.icon,
  });
}

class InternalSportsCommittee {
  final String id;
  final String title;

  const InternalSportsCommittee({required this.id, required this.title});
}

const sportsCommittees = [
  SportsCommittee(
    id: 'olympic_committee',
    title: 'اللجنة الأولمبية الكويتية',
    subtitle: 'الرياضة تجمعنا',
    logoAsset: 'assets/home_boxes/olympic.webp',
    heroIcon: '⚪⚪⚪',
    gamesTitle: 'الألعاب الأولمبية',
    icon: Icons.emoji_events_rounded,
    description:
        'صفحة اللجنة الأولمبية الكويتية تجمع الأخبار والمحتوى الرسمي والنوادي الرياضية والأبطال واللجان المرتبطة بالحركة الأولمبية في الكويت.',
  ),
  SportsCommittee(
    id: 'paralympic_committee',
    title: 'اللجنة البارالمبية الكويتية',
    subtitle: 'طموح بلا حدود',
    logoAsset: 'assets/home_boxes/paralympic.webp',
    heroIcon: '♿',
    gamesTitle: 'الألعاب البارالمبية',
    icon: Icons.accessible_forward_rounded,
    description:
        'صفحة اللجنة البارالمبية الكويتية مخصصة لرياضات أصحاب الهمم، وتعرض الأبطال والنوادي والإنجازات واللجان المرتبطة بالرياضة البارالمبية.',
  ),
];

SportsCommittee committeeById(String id) {
  return sportsCommittees.firstWhere((committee) => committee.id == id);
}

const internalSportsCommittees = [
  InternalSportsCommittee(id: 'muay_thai', title: 'اللجنة الكويتية للمواي تاي'),
  InternalSportsCommittee(
    id: 'wushu_kung_fu',
    title: 'اللجنة الكويتية للوشو كونغ فو',
  ),
  InternalSportsCommittee(
    id: 'kickboxing',
    title: 'اللجنة الكويتية للكيك بوكسينغ',
  ),
  InternalSportsCommittee(id: 'jiujitsu', title: 'اللجنة الكويتية للوججيتسو'),
  InternalSportsCommittee(
    id: 'speed_ball',
    title: 'اللجنة الكويتية لكرة السرعة',
  ),
  InternalSportsCommittee(id: 'wrestling', title: 'اللجنة الكويتية للمصارعة'),
  InternalSportsCommittee(id: 'polo', title: 'اللجنة الكويتية للبوليو'),
  InternalSportsCommittee(id: 'free_jump', title: 'اللجنة الكويتية للقفز الحر'),
  InternalSportsCommittee(
    id: 'powerlifting',
    title: 'اللجنة الكويتية للقوة البدنية',
  ),
  InternalSportsCommittee(
    id: 'wing_chun',
    title: 'اللجنة الكويتية للوينغ تشون',
  ),
  InternalSportsCommittee(
    id: 'equestrian_endurance',
    title: 'اللجنة الكويتية لرياضة تخطي الحواجز وقدرة التحمل',
  ),
  InternalSportsCommittee(
    id: 'esports',
    title: 'اللجنة الكويتية للألعاب الإلكترونية',
  ),
  InternalSportsCommittee(id: 'kurash', title: 'اللجنة الكويتية للكوراش'),
  InternalSportsCommittee(
    id: 'throwing_self_defense',
    title: 'اللجنة الكويتية لقوة الرمي والدفاع عن النفس',
  ),
  InternalSportsCommittee(
    id: 'american_football',
    title: 'اللجنة الكويتية لكرة القدم الأمريكية',
  ),
  InternalSportsCommittee(id: 'dodgeball', title: 'اللجنة الكويتية للدج بول'),
  InternalSportsCommittee(id: 'teqball', title: 'اللجنة الكويتية للتكبول'),
  InternalSportsCommittee(
    id: 'rc_cars',
    title: 'اللجنة الكويتية للسيارات اللاسلكية',
  ),
  InternalSportsCommittee(
    id: 'kyokushin_traditional_karate',
    title: 'اللجنة الكويتية للكيكوشن كاراتيه والكاراتيه الموحد والتقليدي',
  ),
  InternalSportsCommittee(id: 'shidokan', title: 'اللجنة الكويتية للشيدوكان'),
  InternalSportsCommittee(
    id: 'billiards_snooker',
    title: 'اللجنة الكويتية للبلياردو والسنوكر',
  ),
  InternalSportsCommittee(
    id: 'kiteboarding',
    title: 'اللجنة الكويتية لكايت بوردينغ',
  ),
  InternalSportsCommittee(id: 'climbing', title: 'اللجنة الكويتية للتسلق'),
  InternalSportsCommittee(
    id: 'air_walking',
    title: 'اللجنة الكويتية لرياضة هواء المشي',
  ),
  InternalSportsCommittee(id: 'baby_foot', title: 'اللجنة الكويتية للبيبي فوت'),
  InternalSportsCommittee(
    id: 'small_goal',
    title: 'اللجنة الكويتية للهدف الصغير',
  ),
  InternalSportsCommittee(id: 'falconers', title: 'لجنة الصقارين الكويتية'),
  InternalSportsCommittee(
    id: 'bodybuilding',
    title: 'اللجنة الكويتية لكمال الأجسام',
  ),
];

InternalSportsCommittee internalCommitteeById(String id) {
  return internalSportsCommittees.firstWhere((committee) => committee.id == id);
}

String committeePageId(
  String parentCommitteeId, [
  String? internalCommitteeId,
]) {
  if (internalCommitteeId == null || internalCommitteeId.isEmpty) {
    return '${parentCommitteeId}__public';
  }
  return '${parentCommitteeId}__$internalCommitteeId';
}

({SportsCommittee parent, InternalSportsCommittee? internal})
parseCommitteePageId(String value) {
  final parts = value.split('__');
  final parent = committeeById(parts.first);
  if (parts.length < 2 || parts[1] == 'public') {
    return (parent: parent, internal: null);
  }
  return (parent: parent, internal: internalCommitteeById(parts[1]));
}
