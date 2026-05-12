class Club {
  final String id;
  final String title;
  final String category;
  final String foundedYear;
  final String logoAsset;

  const Club({
    required this.id,
    required this.title,
    required this.category,
    required this.foundedYear,
    required this.logoAsset,
  });

  bool get hasLogo => logoAsset.isNotEmpty;
}

Club clubById(String id) {
  return clubs.firstWhere((club) => club.id == id);
}

String _clubCategory(String title) {
  if (title.contains('الفروسية') || title.contains('فروسيه')) {
    return 'الفروسية';
  }
  if (title.contains('المعاقين') ||
      title.contains('الإعاقة') ||
      title.contains('للمكفوفين') ||
      title.contains('للصم') ||
      title.contains('البصيره') ||
      title.contains('الارادة') ||
      title.contains('الطموح')) {
    return 'رياضة ذوي الإعاقة';
  }
  if (title.contains('السيارات') ||
      title.contains('المحركات') ||
      title.contains('الكارتينج') ||
      title.contains('الدراجات الآلية') ||
      title.contains('٩٦٥')) {
    return 'رياضات المحركات';
  }
  if (title.contains('البحري') ||
      title.contains('البحرية') ||
      title.contains('الغوص') ||
      title.contains('الانقاذ')) {
    return 'رياضات بحرية';
  }
  if (title.contains('الرماية')) return 'الرماية';
  if (title.contains('البولينغ')) return 'البولينغ';
  if (title.contains('الهجن')) return 'سباق الهجن';
  if (title.contains('الكريكيت')) return 'الكريكيت';
  if (title.contains('الألعاب الذهنية') || title.contains('الالعاب الذهنيه')) {
    return 'الألعاب الذهنية';
  }
  if (title.contains('الجولف')) return 'الجولف';
  if (title.contains('البيسبول')) return 'البيسبول';
  if (title.contains('الدراجات الهوائية')) return 'الدراجات الهوائية';
  if (title.contains('الترايثلون')) return 'الترايثلون';
  if (title.contains('الريشة الطائرة')) return 'الريشة الطائرة';
  if (title.contains('الألكترونية')) return 'الرياضات الإلكترونية';
  if (title.contains('الخماسي الحديث')) return 'الخماسي الحديث';
  if (title.contains('البادل')) return 'البادل';
  if (title.contains('الرياضات الجوية')) return 'رياضات جوية';
  if (title.contains('الألعاب الشتوية')) return 'ألعاب شتوية';
  if (title.contains('الفتاة') || title.contains('فتيات')) {
    return 'رياضة نسائية';
  }
  return 'نادي رياضي';
}

Club _club(String id, String title) {
  final logoAsset = id == 'kuwait_classic_car_racing_club'
      ? ''
      : 'assets/clubs/$id.png';
  return Club(
    id: id,
    title: title,
    category: _clubCategory(title),
    foundedYear: '1960',
    logoAsset: logoAsset,
  );
}

final clubs = [
  _club('disabled_kuwait_sports_club', 'النادي الكويتي الرياضي للمعاقين'),
  _club(
    'hawally_equestrian_sports_club',
    'نادي حولي للألعاب الرياضية و الفروسية',
  ),
  _club('equestrian_sports_club', 'نادي الفروسية للألعاب الرياضية و الفروسية'),
  _club('kuwait_karting_club', 'نادي الكويت للكارتينج'),
  _club('sheikh_sabah_alnasser_track', 'مضمار الشيخ صباح الناصر الصباح'),
  _club('alkout_equestrian_club', 'نادي الكوت لرياضة الفروسية'),
  _club('qadsia_club', 'نادي القادسيه'),
  _club('alarabi_club', 'نادي العربي'),
  _club(
    'kuwait_international_auto_motorcycle_club',
    'النادي الدولي الكويتي لرياضة السيارات و الدراجات الآلية',
  ),
  _club(
    'kuwait_world_motorsports_club',
    'النادي الكويتي العالمي لرياضة المحركات',
  ),
  _club('fatayat_aloyoun_club', 'نادي فتيات العيون'),
  _club('kuwait_sc', 'نادي الكويت'),
  _club('hunting_equestrian_club', 'نادي الصيد و الفروسية'),
  _club('kuwait_golf_club', 'نادي الجولف الكويتي'),
  _club('kazma_club', 'نادي كاظمة'),
  _club('fahaheel_club', 'نادي الفحيحيل'),
  _club('salmiya_club', 'نادي السالميه'),
  _club('alshabab_club', 'نادي الشباب'),
  _club('yarmouk_club', 'نادي اليرموك'),
  _club('alnasr_club', 'نادي النصر'),
  _club('altadamon_club', 'نادي التضامن'),
  _club('khaitan_club', 'نادي خيطان'),
  _club('marine_sports_club', 'نادي الرياضات البحرية'),
  _club('kuwait_sea_sports_club', 'النادي البحري الرياضي الكويتي'),
  _club('jahra_club', 'نادي الجهراء'),
  _club('alsahel_club', 'نادي الساحل'),
  _club('sulaibikhat_club', 'نادي الصليبخات'),
  _club('kuwait_deaf_sports_club', 'النادي الكويتي الرياضي للصم'),
  _club('alfatat_club', 'نادي الفتاة'),
  _club('challenge_disabled_sports_club', 'نادي التحدي الرياضي للمعاقين'),
  _club('warba_disabled_sports_club', 'نادي وربه الرياضي للمعاقين'),
  _club('kuwait_national_shooting_club', 'النادي الكويتي الوطني للرماية'),
  _club('baseball_sports_club', 'نادي البيسبول الرياضي'),
  _club(
    'basel_alsabah_racing_club',
    'نادي باسل سالم الصباح لسباق السيارات و الدراجات',
  ),
  _club('jahra_equestrian_club', 'نادي فروسيه الجهراء'),
  _club('kuwait_bowling_sports_club', 'نادي البولينغ الكويتي الرياضي'),
  _club('kuwait_diving_rescue_club', 'النادي الكويتي للغوص و الانقاذ'),
  _club('kuwait_camel_racing_club', 'النادي الكويتي لسباق الهجن'),
  _club('kuwait_shooting_sports_club', 'نادي الرماية الكويتي الرياضي'),
  _club('kuwait_cricket_club', 'النادي الكويتي للكريكيت'),
  _club('kuwait_mind_games_club', 'النادي الكويتي للالعاب الذهنيه'),
  _club('masayel_equestrian_club', 'نادي المسايل للفروسية'),
  _club('burgan_club', 'نادي برقان'),
  _club('salwa_alsabah_club', 'نادي سلوى الصباح'),
  _club('farwaniya_equestrian_club', 'نادي فروسية الفروانية'),
  _club('alqurain_club', 'نادي القرين'),
  _club('ahmadi_equestrian_club', 'نادي الأحمدي للفروسية'),
  _club('mubarak_alkabeer_equestrian_club', 'نادي مبارك الكبير للفروسية'),
  _club(
    'altomouh_intellectual_disability_club',
    'نادي الطموح الرياضي لذوي الإعاقة الذهنية',
  ),
  _club('pigeons_birds_hobby_club', 'نادي هواة الحمام و الطيور الرياضي'),
  _club('mind_games_sports_club', 'نادي الألعاب الذهنية الرياضي'),
  _club('kuwait_winter_games_club', 'النادي الكويتي للألعاب الشتوية'),
  _club(
    'albidaa_equestrian_sports_club',
    'نادي البدع للألعاب الرياضية و الفروسية',
  ),
  _club(
    'jabriya_equestrian_sports_club',
    'نادي الجابرية للألعاب الرياضية و الفروسية',
  ),
  _club('mubarak_alkabeer_disabled_club', 'نادي مبارك الكبير للمعاقين'),
  _club('albaseera_blind_sports_club', 'نادي البصيره الرياضي للمكفوفين'),
  _club('alerada_disabled_sports_club', 'نادي الارادة الرياضي للمعاقين'),
  _club('club_965_motors', 'نادي ٩٦٥ للمحركات'),
  _club(
    'kuwait_auto_motorcycle_sports_club',
    'النادي الكويتي الرياضي للسيارات و الدراجات الآلية',
  ),
  _club('kuwait_cycling_club', 'النادي الكويتي للدراجات الهوائية'),
  _club('forsan_jleeb_equestrian_club', 'نادي فرسان جليب الشيوخ للفروسية'),
  _club('alsakb_equestrian_club', 'نادي السكب لرياضات الفروسية'),
  _club(
    'abdullah_almubarak_equestrian_club',
    'نادي ضاحية عبدالله المبارك لرياضة الفروسية',
  ),
  _club('nabdh_equestrian_club', 'نادي نبض لرياضة الفروسية'),
  _club('kuwait_triathlon_club', 'النادي الكويتي للترايثلون'),
  _club('kuwait_badminton_club', 'النادي الكويتي للريشة الطائرة'),
  _club(
    'inspire_kuwait_auto_motorcycle_club',
    'نادي انسباير الكويتي للسيارات و الدراجات الآلية',
  ),
  _club(
    'riders_equestrian_sports_club',
    'نادي رايدرز للألعاب الرياضية. و الفروسية',
  ),
  _club('fakhr_alajyal_equestrian_club', 'نادي فخر الأجيال لرياضة الفروسية'),
  _club('kuwait_esports_club', 'النادي الكويتي للرياضات الألكترونية'),
  _club('kuwait_modern_pentathlon_club', 'النادي الكويتي للخماسي الحديث'),
  _club(
    'kuwait_classic_car_racing_club',
    'النادي الكويتي الرياضي لسباق السيارات الكلاسيكية',
  ),
  _club('kuwait_padel_club', 'نادي البادل الكويتي'),
  _club('bayan_kuwait_shooting_club', 'نادي بيان الكويتي للرماية'),
  _club('kuwait_equestrian_club', 'نادي الكويت للفروسية'),
  _club('kuwait_international_equestrian_club', 'نادي الكويت الدولي للفروسية'),
  _club(
    'wafra_equestrian_sports_club',
    'نادي الوفره للالعاب الرياضيه و الفروسيه',
  ),
  _club(
    'subhan_equestrian_sports_club',
    'نادي صبحان للألعاب الرياضية و الفروسية',
  ),
  _club('kuwait_air_sports_club', 'النادي الكويتي للرياضات الجوية'),
];
