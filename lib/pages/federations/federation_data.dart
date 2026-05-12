class Federation {
  final String id;
  final String title;
  final String category;
  final String foundedYear;
  final String logoAsset;
  final String description;

  const Federation({
    required this.id,
    required this.title,
    required this.category,
    required this.foundedYear,
    required this.logoAsset,
    required this.description,
  });
}

Federation federationById(String id) {
  return federations.firstWhere((federation) => federation.id == id);
}

const federations = [
  Federation(
    id: 'football',
    title: 'الاتحاد الكويتي لكرة القدم',
    category: 'كرة القدم',
    foundedYear: '1952',
    logoAsset: 'assets/federations/football.png',
    description:
        'الاتحاد الكويتي لكرة القدم هو الجهة المنظمة للعبة كرة القدم في دولة الكويت، ويشرف على المنتخبات الوطنية والمسابقات المحلية والأندية المنتسبة. هذه الصفحة ستكون مركزاً لعرض أخبار الاتحاد، بطولاته، بيانات الأندية، المنتخب، واللوائح الرسمية المرتبطة بكرة القدم الكويتية.',
  ),
  Federation(
    id: 'basketball',
    title: 'الاتحاد الكويتي لكرة السلة',
    category: 'كرة السلة',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/basketball.png',
    description:
        'صفحة خاصة بالاتحاد الكويتي لكرة السلة، مهيأة لعرض الأخبار والجداول وقوائم اللاعبين والأندية.',
  ),
  Federation(
    id: 'volleyball',
    title: 'الاتحاد الكويتي للكرة الطائرة',
    category: 'الكرة الطائرة',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/volleyball.png',
    description:
        'صفحة الاتحاد الكويتي للكرة الطائرة، وستكون مركزاً لبيانات الاتحاد والفرق والفعاليات القادمة.',
  ),
  Federation(
    id: 'tennis',
    title: 'الاتحاد الكويتي للتنس',
    category: 'التنس',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/tennis.png',
    description:
        'صفحة الاتحاد الكويتي للتنس، مخصصة لعرض أخبار اللعبة والبطولات واللاعبين في المرحلة القادمة.',
  ),
  Federation(
    id: 'aquatics',
    title: 'الاتحاد الكويتي للألعاب المائية',
    category: 'الألعاب المائية',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/aquatics.png',
    description:
        'صفحة الاتحاد الكويتي للألعاب المائية، وتضم لاحقاً معلومات السباحة والأنشطة والبرامج الرسمية.',
  ),
  Federation(
    id: 'cycling',
    title: 'إتحاد الدراجات الهوائية',
    category: 'الدراجات الهوائية',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/cycling.png',
    description:
        'صفحة إتحاد الدراجات الهوائية، جاهزة لبيانات السباقات واللاعبين والأندية والفعاليات.',
  ),
  Federation(
    id: 'weightlifting',
    title: 'الاتحاد الكويتي لرفع الأثقال',
    category: 'رفع الأثقال',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/weightlifting.png',
    description:
        'صفحة الاتحاد الكويتي لرفع الأثقال، وسيتم ربطها لاحقاً ببيانات الرياضيين والبطولات.',
  ),
  Federation(
    id: 'equestrian',
    title: 'الاتحاد الكويتي للفروسية',
    category: 'الفروسية',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/equestrian.png',
    description:
        'صفحة الاتحاد الكويتي للفروسية، لعرض الأخبار والفعاليات والبطولات الخاصة برياضة الفروسية.',
  ),
  Federation(
    id: 'athletics',
    title: 'الاتحاد الكويتي لألعاب القوى',
    category: 'ألعاب القوى',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/athletics.png',
    description:
        'صفحة الاتحاد الكويتي لألعاب القوى، مهيأة لبيانات اللاعبين والنتائج والبطولات.',
  ),
  Federation(
    id: 'handball',
    title: 'الاتحاد الكويتي لكرة اليد',
    category: 'كرة اليد',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/handball.png',
    description:
        'صفحة الاتحاد الكويتي لكرة اليد، وستضم لاحقاً الأخبار والجداول والأندية المنتسبة.',
  ),
  Federation(
    id: 'judo',
    title: 'الاتحاد الكويتي للجودو',
    category: 'الجودو',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/judo.png',
    description:
        'صفحة الاتحاد الكويتي للجودو، مخصصة لبيانات اللعبة والرياضيين والبطولات.',
  ),
  Federation(
    id: 'boxing',
    title: 'الاتحاد الكويتي للملاكمة',
    category: 'الملاكمة',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/boxing.png',
    description:
        'صفحة الاتحاد الكويتي للملاكمة، وستعرض لاحقاً الأخبار واللاعبين والفعاليات الرسمية.',
  ),
  Federation(
    id: 'taekwondo',
    title: 'الاتحاد الكويتي للتيكواندو',
    category: 'التيكواندو',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/taekwondo.png',
    description:
        'صفحة الاتحاد الكويتي للتيكواندو، مهيأة لعرض بيانات اللاعبين والبطولات والأخبار.',
  ),
  Federation(
    id: 'shooting',
    title: 'الاتحاد الكويتي للرماية',
    category: 'الرماية',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/shooting.png',
    description:
        'صفحة الاتحاد الكويتي للرماية، وستضم لاحقاً الفعاليات والنتائج والبطولات.',
  ),
  Federation(
    id: 'fencing',
    title: 'الاتحاد الكويتي للمبارزة',
    category: 'المبارزة',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/fencing.png',
    description:
        'صفحة الاتحاد الكويتي للمبارزة، جاهزة لاستقبال بيانات الاتحاد واللاعبين والبطولات.',
  ),
  Federation(
    id: 'school_sports',
    title: 'اتحاد الرياضي المدرسي والتعليم العالي',
    category: 'الرياضة المدرسية والتعليم العالي',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/school_sports.png',
    description:
        'صفحة اتحاد الرياضي المدرسي والتعليم العالي، وتخدم نشاطات الرياضة المدرسية والجامعية.',
  ),
  Federation(
    id: 'gymnastics',
    title: 'الاتحاد الكويتي للجمباز',
    category: 'الجمباز',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/gymnastics.png',
    description:
        'صفحة الاتحاد الكويتي للجمباز، مهيأة لعرض أخبار اللعبة والرياضيين والبطولات.',
  ),
  Federation(
    id: 'squash',
    title: 'اتحاد الإسكواش',
    category: 'الإسكواش',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/squash.png',
    description:
        'صفحة اتحاد الإسكواش، وستضم لاحقاً بيانات اللاعبين والبطولات والأندية المشاركة.',
  ),
  Federation(
    id: 'table_tennis',
    title: 'الاتحاد الكويتي لتنس الطاولة',
    category: 'تنس الطاولة',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/table_tennis.png',
    description:
        'صفحة الاتحاد الكويتي لتنس الطاولة، لعرض الأخبار والجداول وبيانات الرياضيين.',
  ),
  Federation(
    id: 'bowling',
    title: 'الاتحاد الكويتي للبولينغ',
    category: 'البولينغ',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/bowling.png',
    description:
        'صفحة الاتحاد الكويتي للبولينغ، وستكون مركزاً للأخبار والبطولات والنتائج.',
  ),
  Federation(
    id: 'sports_for_all',
    title: 'اتحاد الرياضه للجميع',
    category: 'الرياضة للجميع',
    foundedYear: 'غير متوفر',
    logoAsset: 'assets/federations/sports_for_all.png',
    description:
        'صفحة اتحاد الرياضه للجميع، مخصصة للأنشطة والبرامج الرياضية المجتمعية.',
  ),
];
