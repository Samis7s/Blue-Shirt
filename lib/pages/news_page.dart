import 'package:flutter/material.dart';

import '../widgets/app_navigation_drawer.dart';

const _deep = Color(0xFF064C86);
const _blue = Color(0xFF075ED1);

class NewsPage extends StatelessWidget {
  const NewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        backgroundColor: const Color(0xFFF6FAFE),
        appBar: AppBar(
          leading: const AppHeaderButton(),
          title: const Text('الأخبار الرياضية'),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 26, 18, 36),
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [_deep, _blue]),
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Column(
                children: [
                  Icon(Icons.newspaper_rounded, color: Colors.white, size: 58),
                  SizedBox(height: 18),
                  Text(
                    'الأخبار الرياضية',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'تابع أخبار الأزرق داخل الكويت وحول العالم',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 760;
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: wide ? 3 : 1,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: wide ? 1.1 : 2.8,
                  children: const [
                    _NewsSectionCard(
                      title: 'أخبار الأزرق بالكويت',
                      icon: Icons.flag_rounded,
                    ),
                    _NewsSectionCard(
                      title: 'أخبار الأزرق بالعالم',
                      icon: Icons.public_rounded,
                    ),
                    _NewsSectionCard(
                      title: 'أرشيف الأزرق',
                      icon: Icons.archive_rounded,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _NewsSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  const _NewsSectionCard({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => _EmptyNewsPage(title: title)),
      ),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: _deep.withValues(alpha: 0.09),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: _blue, size: 42),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _deep,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyNewsPage extends StatelessWidget {
  final String title;
  const _EmptyNewsPage({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(title)),
    );
  }
}
