import 'package:flutter/material.dart';

import '../widgets/app_navigation_drawer.dart';

const _deep = Color(0xFF123E7C);
const _blue = Color(0xFF173F83);

class KuwaitSportsPage extends StatelessWidget {
  const KuwaitSportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        backgroundColor: const Color(0xFFF7FBFF),
        appBar: AppBar(
          leading: const AppHeaderButton(),
          title: const Text('الرياضة في الكويت'),
        ),
        body: ListView(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 64, 18, 70),
              decoration: const BoxDecoration(color: _blue),
              child: const Column(
                children: [
                  Icon(Icons.show_chart_rounded, color: Colors.white, size: 58),
                  SizedBox(height: 28),
                  Text(
                    'الرياضة الكويتية',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'توثيق التاريخ الرياضي للكويت',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 22),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 42),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 850 ? 4 : 2;
                  return GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: columns,
                    crossAxisSpacing: 30,
                    mainAxisSpacing: 22,
                    childAspectRatio: 0.78,
                    children: const [
                      _LibraryCard(
                        title: 'المكتبة الفوتوغرافية',
                        text:
                            'تضم كل الصور التاريخية القديمة والحديثة لتوثيق تاريخ الرياضة الكويتي ومعالجة وترميم الصور القديمة',
                        icon: Icons.image_rounded,
                      ),
                      _LibraryCard(
                        title: 'مكتبة الفيديو والأفلام',
                        text:
                            'تضم كل المباريات واللقاءات القديمة وذلك لتوثيق تاريخ الرياضة الكويتي ومعالجة وترميم الأفلام القديمة',
                        icon: Icons.play_arrow_rounded,
                      ),
                      _LibraryCard(
                        title: 'مكتبة القوانين الرياضية',
                        text:
                            'مكتبة تضم شرح لكل الألعاب الرياضية الأولمبية والقوانين المتعلقة بكل لعبة',
                        icon: Icons.article_rounded,
                      ),
                      _LibraryCard(
                        title: 'مكتبة الأرشيف الرياضي',
                        text:
                            'قسم خاص يضم الوثائق والمستندات التاريخية والأرشيف الكامل للرياضة الكويتية عبر العصور',
                        icon: Icons.inventory_2_rounded,
                      ),
                    ],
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

class _LibraryCard extends StatefulWidget {
  final String title;
  final String text;
  final IconData icon;

  const _LibraryCard({
    required this.title,
    required this.text,
    required this.icon,
  });

  @override
  State<_LibraryCard> createState() => _LibraryCardState();
}

class _LibraryCardState extends State<_LibraryCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.03 : 1,
        duration: const Duration(milliseconds: 180),
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => _EmptyLibraryPage(title: widget.title),
              ),
            );
          },
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: _deep.withValues(alpha: 0.07),
                  blurRadius: 26,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, color: const Color(0xFF5C8CFF), size: 42),
                const SizedBox(height: 28),
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF192232),
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  widget.text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF5A6575),
                    height: 1.65,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyLibraryPage extends StatelessWidget {
  final String title;
  const _EmptyLibraryPage({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(title)),
    );
  }
}
