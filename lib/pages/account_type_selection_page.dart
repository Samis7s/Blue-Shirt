import 'package:flutter/material.dart';

import '../widgets/app_navigation_drawer.dart';
import '../widgets/app_page_route.dart';

import 'player_registration_page.dart';

class AccountTypeSelectionPage extends StatelessWidget {
  const AccountTypeSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      _AccountTypeData(
        role: 'player',
        icon: Icons.sports_soccer_rounded,
        title: 'لاعب',
        subtitle: 'ملف رياضي كامل، صحة، سفر، إنجازات ومستندات',
        color: const Color(0xFF147DFF),
      ),
      _AccountTypeData(
        role: 'coach',
        icon: Icons.sports_rounded,
        title: 'مدرب',
        subtitle: 'خبرات تدريبية، شهادات، أندية ولاعبين',
        color: const Color(0xFF00A676),
      ),
      _AccountTypeData(
        role: 'referee',
        icon: Icons.rule_rounded,
        title: 'حكم',
        subtitle: 'بيانات التحكيم والبطولات الرسمية',
        color: const Color(0xFFFF9D1B),
      ),
      _AccountTypeData(
        role: 'club_admin',
        icon: Icons.manage_accounts_rounded,
        title: 'إداري',
        subtitle: 'خبرة إدارية رياضية وبيانات اعتماد',
        color: const Color(0xFF7C4DFF),
      ),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F8FC),
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppBackButton(),
          title: const Text('تسجيل حساب جديد'),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
                child: _RegisterHero(
                  onVisitorTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('نموذج الزائر راح نضيفه لاحقاً'),
                      ),
                    );
                  },
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = constraints.crossAxisExtent > 720
                      ? 2
                      : 1;
                  return SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      mainAxisExtent: 154,
                    ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final item = items[index];
                      return _AccountTypeCard(
                        data: item,
                        index: index,
                        onTap: () {
                          Navigator.push(
                            context,
                            bluePageRoute(
                              PlayerRegistrationPage(role: item.role),
                            ),
                          );
                        },
                      );
                    }, childCount: items.length),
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

class _RegisterHero extends StatelessWidget {
  final VoidCallback onVisitorTap;

  const _RegisterHero({required this.onVisitorTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF073B75), Color(0xFF147DFF)],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064C86).withValues(alpha: 0.18),
            blurRadius: 32,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.24),
                  ),
                ),
                child: const Icon(
                  Icons.how_to_reg_rounded,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'اختر نوع الحساب',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'كل فئة لها نموذجها ومسار مراجعتها داخل بلو شيرت',
                      style: TextStyle(
                        color: Color(0xDDEAF7FF),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white.withValues(alpha: 0.34)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: onVisitorTap,
            icon: const Icon(Icons.visibility_rounded),
            label: const Text('التسجيل كزائر'),
          ),
        ],
      ),
    );
  }
}

class _AccountTypeCard extends StatelessWidget {
  final _AccountTypeData data;
  final int index;
  final VoidCallback onTap;

  const _AccountTypeCard({
    required this.data,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + (index * 70)),
      curve: Curves.easeOutQuart,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - value)),
            child: child,
          ),
        );
      },
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: data.color.withValues(alpha: 0.14)),
            boxShadow: [
              BoxShadow(
                color: data.color.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: data.color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(data.icon, color: data.color, size: 34),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF082846),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF607287),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.arrow_back_rounded, color: data.color),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountTypeData {
  final String role;
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _AccountTypeData({
    required this.role,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });
}
