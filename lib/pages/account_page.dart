import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/auth_routing_service.dart';
import '../widgets/app_navigation_drawer.dart';
import '../widgets/app_page_route.dart';

import 'account_type_selection_page.dart';
import 'admin_dashboard_page.dart';
import 'club_dashboard_page.dart';
import 'committee_dashboard_page.dart';
import 'federation_dashboard_page.dart';
import 'login_page.dart';
import 'role_home_page.dart';

const _deepBlue = Color(0xFF064C86);
const _royalBlue = Color(0xFF147DFF);
const _pageBg = Color(0xFFF6F8FD);
const _ink = Color(0xFF082846);
const _muted = Color(0xFF607287);

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _service = AuthRoutingService();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: StreamBuilder<AuthState>(
        stream: _service.authStateChanges,
        builder: (context, authSnapshot) {
          final currentUser = Supabase.instance.client.auth.currentUser;
          final user = authSnapshot.data?.session?.user ?? currentUser;
          if (authSnapshot.connectionState == ConnectionState.waiting &&
              user == null) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (user == null) {
            return const _SignedOutAccountView();
          }

          return FutureBuilder<UserRoleSession?>(
            future: _service.currentSession(),
            builder: (context, sessionSnapshot) {
              if (sessionSnapshot.hasError) {
                return const _SignedOutAccountView();
              }
              if (!sessionSnapshot.hasData) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              final session = sessionSnapshot.data;
              if (session == null) {
                return const _SignedOutAccountView();
              }

              return _signedInPageFor(session);
            },
          );
        },
      ),
    );
  }

  Widget _signedInPageFor(UserRoleSession session) {
    if (session.role == 'admin') {
      return const AdminDashboardPage();
    }
    if (session.role == 'federation_editor' &&
        session.scopeType == 'federation' &&
        session.scopeId.isNotEmpty) {
      return FederationDashboardPage(
        federationId: session.scopeId,
        session: session,
      );
    }
    if (session.role == 'club_editor' &&
        session.scopeType == 'club' &&
        session.scopeId.isNotEmpty) {
      return ClubDashboardPage(clubId: session.scopeId, session: session);
    }
    if (session.role == 'committee_editor' &&
        session.scopeType == 'committee' &&
        session.scopeId.isNotEmpty) {
      return CommitteeDashboardPage(
        committeeId: session.scopeId,
        session: session,
      );
    }
    return RoleHomePage(session: session);
  }
}

class _SignedOutAccountView extends StatelessWidget {
  const _SignedOutAccountView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        leading: const AppHeaderButton(),
        title: const Text('حسابي'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          const _AccountBackground(),
          SafeArea(
            top: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 52,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: const _SignedOutAccountCard(),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SignedOutAccountCard extends StatelessWidget {
  const _SignedOutAccountCard();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutQuart,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 22 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(34),
              border: Border.all(color: Colors.white.withValues(alpha: 0.82)),
              boxShadow: [
                BoxShadow(
                  color: _deepBlue.withValues(alpha: 0.14),
                  blurRadius: 34,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: Column(
              children: [
                const _AccountAvatar(),
                const SizedBox(height: 22),
                Text(
                  'حساب Blue Shirt',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: _ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'سجل دخولك ليتم توجيهك تلقائياً إلى صفحتك حسب نوع الحساب، أو أنشئ حساباً جديداً وأرسل طلبك للمراجعة.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _muted,
                    fontWeight: FontWeight.w700,
                    height: 1.75,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 20),
                const _FeatureStrip(),
                const SizedBox(height: 24),
                SizedBox(
                  height: 56,
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: _royalBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(19),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      Navigator.push(context, bluePageRoute(const LoginPage()));
                    },
                    icon: const Icon(Icons.login_rounded),
                    label: const Text(
                      'تسجيل الدخول',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 54,
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _deepBlue,
                      side: BorderSide(
                        color: _deepBlue.withValues(alpha: 0.28),
                        width: 1.4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(19),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        bluePageRoute(const AccountTypeSelectionPage()),
                      );
                    },
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text(
                      'تسجيل حساب جديد',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _SecurityNote(),
        ],
      ),
    );
  }
}

class _AccountAvatar extends StatelessWidget {
  const _AccountAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 118,
      height: 118,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [_deepBlue, _royalBlue],
        ),
        borderRadius: BorderRadius.circular(36),
        boxShadow: [
          BoxShadow(
            color: _royalBlue.withValues(alpha: 0.30),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(29),
          border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
        ),
        child: const Icon(
          Icons.account_circle_rounded,
          color: Colors.white,
          size: 78,
        ),
      ),
    );
  }
}

class _FeatureStrip extends StatelessWidget {
  const _FeatureStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F8FC),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5EDF6)),
      ),
      child: const Row(
        children: [
          Expanded(
            child: _MiniFeature(
              icon: Icons.verified_user_rounded,
              label: 'اعتماد',
            ),
          ),
          Expanded(
            child: _MiniFeature(
              icon: Icons.folder_copy_rounded,
              label: 'أرشفة',
            ),
          ),
          Expanded(
            child: _MiniFeature(
              icon: Icons.sports_soccer_rounded,
              label: 'رياضة',
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniFeature extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MiniFeature({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: _royalBlue, size: 22),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(
            color: _ink,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _SecurityNote extends StatelessWidget {
  const _SecurityNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.76),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5EDF6)),
      ),
      child: const Row(
        children: [
          Icon(Icons.lock_rounded, color: _deepBlue, size: 19),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'بياناتك محفوظة وتتم مراجعة طلبات التسجيل من لوحة الأدمن.',
              style: TextStyle(color: _muted, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountBackground extends StatelessWidget {
  const _AccountBackground();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 210,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [_deepBlue, _royalBlue],
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(42),
              bottomRight: Radius.circular(42),
            ),
          ),
        ),
        const Expanded(child: SizedBox()),
      ],
    );
  }
}
