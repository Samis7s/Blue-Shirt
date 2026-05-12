import 'package:flutter/material.dart';

import '../widgets/app_navigation_drawer.dart';

const _blue = Color(0xFF143F82);
const _deep = Color(0xFF0F2B5F);
const _soft = Color(0xFFE8F3FF);

class YouthCenterPage extends StatefulWidget {
  const YouthCenterPage({super.key});

  @override
  State<YouthCenterPage> createState() => _YouthCenterPageState();
}

class _YouthCenterPageState extends State<YouthCenterPage> {
  bool _showFields = true;

  static const fields = [
    'الجهراء',
    'الصليبية',
    'النزهة',
    'المنقف',
    'بيان',
    'مبارك الكبير',
    'السرة',
    'كيفان',
    'الصباحية',
    'الصليبخات',
    'الفحيحيل',
    'مشرف',
  ];

  static const centers = [
    'الشامية',
    'جليب الشيوخ',
    'الجهراء',
    'الصباحية',
    'العارضية',
    'القادسية',
    'الفيحاء',
    'الدعية',
    'قرطبة',
    'القصور',
    'جابر الأحمد',
  ];

  @override
  Widget build(BuildContext context) {
    final items = _showFields ? fields : centers;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        backgroundColor: Colors.white,
        appBar: AppBar(
          leading: const AppHeaderButton(),
          title: const Text('مراكز الشباب'),
        ),
        body: ListView(
          children: [
            const _YouthHero(),
            const SizedBox(height: 24),
            Center(
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: const Color(0xFFD6E8FA),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF9BC2E6)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SegmentButton(
                      text: 'الساحات',
                      selected: _showFields,
                      onTap: () => setState(() => _showFields = true),
                    ),
                    _SegmentButton(
                      text: 'مراكز الشباب',
                      selected: !_showFields,
                      onTap: () => setState(() => _showFields = false),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 28, 18, 34),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _showFields ? 'الساحات الرياضية' : 'مراكز الشباب',
                        style: const TextStyle(
                          color: _deep,
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 18),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final columns = constraints.maxWidth >= 760 ? 5 : 2;
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: items.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 1.8,
                                ),
                            itemBuilder: (_, index) =>
                                _YouthTile(title: items[index]),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _YouthHero extends StatelessWidget {
  const _YouthHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 54, 18, 48),
      decoration: const BoxDecoration(color: _blue),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white24),
            ),
            child: const Text(
              'الرياضة في الكويت',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'مراكز الشباب والساحات',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'اكتشف أقرب مركز شباب أو ساحة رياضية في منطقتك',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, height: 1.7),
          ),
          const SizedBox(height: 28),
          const Wrap(
            spacing: 14,
            runSpacing: 14,
            alignment: WrapAlignment.center,
            children: [
              _HeroCount('12', 'ساحة رياضية'),
              _HeroCount('11', 'مركز شباب'),
              _HeroCount('23', 'موقع إجمالي'),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroCount extends StatelessWidget {
  final String count;
  final String label;
  const _HeroCount(this.count, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 92,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(label, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback onTap;
  const _SegmentButton({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 190,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? _blue : const Color(0xFF101827),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? Colors.white : _blue,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _YouthTile extends StatelessWidget {
  final String title;
  const _YouthTile({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _soft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF9BC2E6)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFF9BC2E6),
            child: Image.asset('assets/home_boxes/youth_centers.webp'),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(color: _deep, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}
