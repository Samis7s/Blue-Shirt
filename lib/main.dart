import 'package:flutter/material.dart';
import 'pages/clubs_page.dart';
import 'pages/unions_page.dart';
import 'pages/news_page.dart';
import 'pages/broadcast_page.dart';
import 'pages/youth_center_page.dart';
import 'pages/olympic_committee_page.dart';
import 'pages/paralympic_committee_page.dart';
import 'pages/kuwait_sports_page.dart';
import 'pages/blue_stock_page.dart';
import 'pages/blue_store_page.dart';
import 'pages/live_page.dart';
import 'pages/store_page.dart';
import 'pages/account_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 3;
  int? _hoveredIndex;
  final TextEditingController _searchController = TextEditingController();
  List<_SearchResult> _searchResults = [];
  final List<_SearchResult> _allItems = [
    _SearchResult('الأندية', Icons.sports_soccer, ClubsPage()),
    _SearchResult('الاتحادات', Icons.groups, UnionsPage()),
    _SearchResult('الأخبار', Icons.newspaper, NewsPage()),
  ];

  void _onSearchChanged(String value) {
    setState(() {
      _searchResults = value.isEmpty
          ? []
          : _allItems.where((item) => item.title.contains(value)).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  final List<Widget> _navPages = [
     AccountPage(),
     StorePage(),
     LivePage(),
    _MainHomeContent(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _navPages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'حسابي'),
          BottomNavigationBarItem(icon: Icon(Icons.store), label: 'المتجر'),
          BottomNavigationBarItem(icon: Icon(Icons.live_tv), label: 'البث المباشر'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required BuildContext context,
    required Icon icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: icon,
      title: Text(title, style: const TextStyle(fontSize: 16)),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      hoverColor: Colors.grey.withOpacity(0.1),
    );
  }

  Widget _iconBox(BuildContext context,
      {required IconData icon,
      required Color color,
      required String label,
      required Widget page,
      required int index}) {
    final isHovered = _hoveredIndex == index;
    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredIndex = index),
      onExit: (_) => setState(() => _hoveredIndex = null),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => page),
            );
          },
          borderRadius: BorderRadius.circular(16),
          splashColor: color.withOpacity(0.15),
          highlightColor: color.withOpacity(0.07),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 90,
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: isHovered ? color.withOpacity(0.08) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.3), width: 2),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.10),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  duration: const Duration(milliseconds: 200),
                  scale: isHovered ? 1.13 : 1.0,
                  child: Icon(icon, size: 36, color: color),
                ),
                const SizedBox(height: 10),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: isHovered ? FontWeight.bold : FontWeight.w500,
                    color: isHovered ? color : Colors.black87,
                  ),
                  child: Text(label, textAlign: TextAlign.center),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MainHomeContent extends StatelessWidget {
  const _MainHomeContent();

  @override
  Widget build(BuildContext context) {
    final state = context.findAncestorStateOfType<_HomePageState>();
    final _searchController = state?._searchController;
    final _searchResults = state?._searchResults ?? [];
    final _onSearchChanged = state?._onSearchChanged;
    final _iconBox = state?._iconBox;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الرئيسية'),
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
              ),
              child: const Center(
                child: Text(
                  'القائمة',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            state!._buildDrawerItem(
              context: context,
              icon: const Icon(Icons.sports_soccer, color: Colors.blue),
              title: 'الأندية',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ClubsPage()),
                );
              },
            ),
            const Divider(),
            state._buildDrawerItem(
              context: context,
              icon: const Icon(Icons.groups, color: Colors.green),
              title: 'الاتحادات',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const UnionsPage()),
                );
              },
            ),
            const Divider(),
            state._buildDrawerItem(
              context: context,
              icon: const Icon(Icons.newspaper, color: Colors.orange),
              title: 'الأخبار',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const NewsPage()),
                );
              },
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.withOpacity(0.1),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // شريط البحث في أعلى الصفحة
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'ابحث عن صفحة...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // شريط الصور القابل للتمرير (ستايل إعلانات)
                SizedBox(
                  height: 170,
                  child: PageView.builder(
                    controller: PageController(viewportFraction: 0.88),
                    itemCount: 5,
                    itemBuilder: (context, i) {
                      final imageUrls = [
                        'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=800&q=80',
                        'https://images.unsplash.com/photo-1519125323398-675f0ddb6308?auto=format&fit=crop&w=800&q=80',
                        'https://images.unsplash.com/photo-1465101046530-73398c7f28ca?auto=format&fit=crop&w=800&q=80',
                        'https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?auto=format&fit=crop&w=800&q=80',
                        'https://images.unsplash.com/photo-1465101178521-c1a9136a3b99?auto=format&fit=crop&w=800&q=80',
                      ];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Image.network(
                            imageUrls[i],
                            width: double.infinity,
                            height: 160,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, progress) => progress == null
                                ? child
                                : Container(
                                    width: double.infinity,
                                    height: 160,
                                    color: Colors.grey.shade200,
                                    child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                  ),
                            errorBuilder: (context, error, stack) => Container(
                              width: double.infinity,
                              height: 160,
                              color: Colors.grey.shade300,
                              child: const Icon(Icons.broken_image, size: 40, color: Colors.grey),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                // نتائج البحث
                if (_searchResults.isNotEmpty)
                  SizedBox(
                    height: 300,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final result = _searchResults[index];
                        return ListTile(
                          leading: Icon(result.icon, color: Colors.blue),
                          title: Text(result.title),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => result.page),
                            );
                          },
                        );
                      },
                    ),
                  ),
                if (_searchResults.isEmpty && _iconBox != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: GridView.count(
                      crossAxisCount: 3,
                      mainAxisSpacing: 18,
                      crossAxisSpacing: 8,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _iconBox(
                          context,
                          icon: Icons.sports_soccer,
                          color: Colors.blue,
                          label: 'الأندية',
                          page: const ClubsPage(),
                          index: 0,
                        ),
                        _iconBox(
                          context,
                          icon: Icons.groups,
                          color: Colors.green,
                          label: 'الاتحادات',
                          page: const UnionsPage(),
                          index: 1,
                        ),
                        _iconBox(
                          context,
                          icon: Icons.newspaper,
                          color: Colors.orange,
                          label: 'الأخبار',
                          page: const NewsPage(),
                          index: 2,
                        ),
                        _iconBox(
                          context,
                          icon: Icons.live_tv,
                          color: Colors.red,
                          label: 'البث',
                          page: const BroadcastPage(),
                          index: 3,
                        ),
                        _iconBox(
                          context,
                          icon: Icons.sports_gymnastics,
                          color: Colors.teal,
                          label: 'مركز الشباب',
                          page: const YouthCenterPage(),
                          index: 4,
                        ),
                        _iconBox(
                          context,
                          icon: Icons.emoji_events,
                          color: Colors.amber,
                          label: 'اللجنة الأولمبية',
                          page: const OlympicCommitteePage(),
                          index: 5,
                        ),
                        _iconBox(
                          context,
                          icon: Icons.accessible_forward,
                          color: Colors.purple,
                          label: 'اللجنة البارالمبية',
                          page: const ParalympicCommitteePage(),
                          index: 6,
                        ),
                        _iconBox(
                          context,
                          icon: Icons.flag,
                          color: Colors.indigo,
                          label: 'الرياضة في الكويت',
                          page: const KuwaitSportsPage(),
                          index: 7,
                        ),
                        _iconBox(
                          context,
                          icon: Icons.bookmark,
                          color: Colors.blueGrey,
                          label: 'Blue Stock',
                          page: const BlueStockPage(),
                          index: 8,
                        ),
                        _iconBox(
                          context,
                          icon: Icons.store,
                          color: Colors.deepOrange,
                          label: 'Blue Store',
                          page: const BlueStorePage(),
                          index: 9,
                        ),
                      ],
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

class _SearchResult {
  final String title;
  final IconData icon;
  final Widget page;
  const _SearchResult(this.title, this.icon, this.page);
}