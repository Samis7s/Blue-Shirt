import 'package:flutter/material.dart';

import '../widgets/app_navigation_drawer.dart';

const _brandBlue = Color(0xFF0C75BC);
const _deepBlue = Color(0xFF064C86);
const _pageBackground = Color(0xFFF4F8FB);

class AcademiesPrivateClubsPage extends StatefulWidget {
  const AcademiesPrivateClubsPage({super.key});

  @override
  State<AcademiesPrivateClubsPage> createState() =>
      _AcademiesPrivateClubsPageState();
}

class _AcademiesPrivateClubsPageState extends State<AcademiesPrivateClubsPage> {
  final _search = TextEditingController();
  String _query = '';

  static const items = [
    'نادي 1',
    'نادي 2',
    'نادي 3',
    'أكاديمية 1',
    'أكاديمية 2',
    'أكاديمية 3',
  ];

  List<String> get _filtered => items
      .where(
        (item) =>
            item.replaceAll('أ', 'ا').contains(_query.replaceAll('أ', 'ا')),
      )
      .toList();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        backgroundColor: _pageBackground,
        appBar: AppBar(
          leading: const AppHeaderButton(),
          title: const Text('الأكاديميات و الأندية الخاصة'),
        ),
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 52, 18, 46),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [_deepBlue, _brandBlue]),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.school_rounded, color: Colors.white, size: 58),
                    SizedBox(height: 16),
                    Text(
                      'الأكاديميات و الأندية الخاصة',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 31,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'دليل مبدئي للأكاديميات والأندية الخاصة',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: TextField(
                      controller: _search,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        hintText: 'ابحث عن النادي أو الأكاديمية',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  _search.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(Icons.close),
                              ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 34),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.crossAxisExtent >= 900
                      ? 4
                      : constraints.crossAxisExtent >= 620
                      ? 3
                      : 2;
                  return SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (_, index) => _AcademyCard(title: _filtered[index]),
                      childCount: _filtered.length,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.86,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AcademyCard extends StatelessWidget {
  final String title;
  const _AcademyCard({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _brandBlue.withValues(alpha: 0.16)),
        boxShadow: [
          BoxShadow(
            color: _deepBlue.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/home_boxes/academies.webp',
            width: 78,
            height: 78,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _deepBlue,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
