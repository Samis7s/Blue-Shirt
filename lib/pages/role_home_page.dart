import 'package:flutter/material.dart';

import '../widgets/app_navigation_drawer.dart';
import '../widgets/app_page_route.dart';
import '../widgets/sign_out_confirmation.dart';

import '../services/account_deletion_service.dart';
import '../services/auth_routing_service.dart';
import '../services/biometric_login_service.dart';
import '../services/messaging_service.dart';
import 'club_dashboard_page.dart';
import 'committee_dashboard_page.dart';
import 'federation_dashboard_page.dart';
import 'home_page.dart';
import 'messages_page.dart';
import 'profile_page.dart';

class RoleHomePage extends StatelessWidget {
  final UserRoleSession session;

  const RoleHomePage({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    final canDeleteAccount =
        session.status == 'approved' &&
        ['player', 'coach', 'referee', 'club_admin'].contains(session.role);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F8FC),
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppHeaderButton(),
          title: const Text('حسابي'),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            _MessagesBell(uid: session.uid),
            IconButton(
              tooltip: 'تسجيل الخروج',
              onPressed: () async {
                final confirmed = await confirmSignOut(context);
                if (!confirmed) return;
                await AuthRoutingService().signOut();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  bluePageRoute(const HomePage()),
                  (_) => false,
                );
              },
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _AccountHero(session: session),
            const SizedBox(height: 16),
            _ActionCard(
              icon: Icons.person_rounded,
              title: 'البروفايل',
              subtitle: 'عرض وتعديل بيانات الحساب والرياضة والتواصل',
              color: const Color(0xFF147DFF),
              onTap: () {
                Navigator.push(
                  context,
                  bluePageRoute(ProfilePage(session: session)),
                );
              },
            ),
            if (session.role == 'federation_editor' &&
                session.scopeType == 'federation' &&
                session.scopeId.isNotEmpty)
              _ActionCard(
                icon: Icons.dashboard_customize_rounded,
                title: 'داشبورد الاتحاد',
                subtitle: 'تعديل محتوى صفحة الاتحاد وبيانات التواصل',
                color: const Color(0xFF00A676),
                onTap: () {
                  Navigator.push(
                    context,
                    bluePageRoute(
                      FederationDashboardPage(
                        federationId: session.scopeId,
                        session: session,
                      ),
                    ),
                  );
                },
              ),
            if (session.role == 'club_editor' &&
                session.scopeType == 'club' &&
                session.scopeId.isNotEmpty)
              _ActionCard(
                icon: Icons.dashboard_customize_rounded,
                title: 'داشبورد النادي',
                subtitle: 'تعديل محتوى صفحة النادي وبيانات التواصل',
                color: const Color(0xFF7C4DFF),
                onTap: () {
                  Navigator.push(
                    context,
                    bluePageRoute(
                      ClubDashboardPage(
                        clubId: session.scopeId,
                        session: session,
                      ),
                    ),
                  );
                },
              ),
            if (session.role == 'committee_editor' &&
                session.scopeType == 'committee' &&
                session.scopeId.isNotEmpty)
              _ActionCard(
                icon: Icons.dashboard_customize_rounded,
                title: 'داشبورد اللجنة',
                subtitle: 'تعديل محتوى صفحة اللجنة والجداول المرتبطة',
                color: const Color(0xFF075ED1),
                onTap: () {
                  Navigator.push(
                    context,
                    bluePageRoute(
                      CommitteeDashboardPage(
                        committeeId: session.scopeId,
                        session: session,
                      ),
                    ),
                  );
                },
              ),
            _StatusPanel(
              title: _titleForRole(session.role),
              status: _statusLabel(session.status),
              role: _roleLabel(session.role),
            ),
            if (canDeleteAccount) ...[
              const SizedBox(height: 12),
              _DeleteAccountCard(session: session),
            ],
          ],
        ),
      ),
    );
  }

  String _titleForRole(String role) {
    return switch (role) {
      'player' => 'صفحة اللاعب',
      'coach' => 'صفحة المدرب',
      'referee' => 'صفحة الحكم',
      'club_admin' => 'صفحة الإداري',
      'federation_editor' => 'داشبورد الاتحاد',
      'club_editor' => 'داشبورد النادي',
      'committee_editor' => 'داشبورد اللجنة',
      _ => 'حسابي',
    };
  }

  String _roleLabel(String role) {
    return switch (role) {
      'player' => 'اللاعب',
      'coach' => 'المدرب',
      'referee' => 'الحكم',
      'club_admin' => 'الإداري',
      'federation_editor' => 'موظف الاتحاد',
      'club_editor' => 'موظف النادي',
      'committee_editor' => 'موظف اللجنة',
      _ => 'المستخدم',
    };
  }

  String _statusLabel(String status) {
    return switch (status) {
      'approved' => 'مقبول',
      'rejected' => 'مرفوض',
      'pending' => 'قيد المراجعة',
      _ => status,
    };
  }
}

class _MessagesBell extends StatelessWidget {
  final String uid;

  const _MessagesBell({required this.uid});

  @override
  Widget build(BuildContext context) {
    final service = MessagingService();
    return StreamBuilder<int>(
      stream: service.watchUnreadCount(uid),
      initialData: 0,
      builder: (context, snapshot) {
        final count = snapshot.data ?? 0;
        return IconButton(
          tooltip: 'الرسائل',
          onPressed: () {
            Navigator.push(context, bluePageRoute(MessagesPage(uid: uid)));
          },
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_rounded),
              if (count > 0)
                PositionedDirectional(
                  top: -8,
                  end: -8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _DeleteAccountCard extends StatefulWidget {
  final UserRoleSession session;

  const _DeleteAccountCard({required this.session});

  @override
  State<_DeleteAccountCard> createState() => _DeleteAccountCardState();
}

class _DeleteAccountCardState extends State<_DeleteAccountCard> {
  final _service = AccountDeletionService();
  bool _isDeleting = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFCDD2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Color(0xFFD32F2F)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'منطقة حذف الحساب',
                  style: TextStyle(
                    color: Color(0xFFD32F2F),
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'حذف الحساب يزيل حسابك وطلبك وبياناتك الرياضية من التطبيق ولا يمكن التراجع عنه.',
            style: TextStyle(
              color: Color(0xFF7A2D2D),
              height: 1.6,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _isDeleting ? null : _confirmAndDelete,
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFD32F2F),
              side: const BorderSide(color: Color(0xFFD32F2F)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
            icon: _isDeleting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.delete_forever_rounded),
            label: Text(_isDeleting ? 'جاري حذف الحساب...' : 'حذف الحساب'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmAndDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => const _DeleteAccountDialog(),
    );
    if (confirmed != true) return;

    setState(() => _isDeleting = true);
    try {
      await _service.deleteCurrentAccount();
      await BiometricLoginService().clearLogin();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        bluePageRoute(const HomePage()),
        (_) => false,
      );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حذف الحساب بنجاح')));
    } on AccountDeletionException catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError('تعذر حذف الحساب حالياً');
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canDelete = _controller.text.trim() == 'حذف';
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Text('تأكيد حذف الحساب'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'سيتم حذف الحساب وكل بياناته من التطبيق. اكتب كلمة "حذف" للتأكيد.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'اكتب حذف',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: canDelete ? () => Navigator.pop(context, true) : null,
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف نهائي'),
          ),
        ],
      ),
    );
  }
}

class _AccountHero extends StatelessWidget {
  final UserRoleSession session;

  const _AccountHero({required this.session});

  @override
  Widget build(BuildContext context) {
    final name = session.displayName.trim().isEmpty
        ? 'مرحباً بك'
        : 'مرحباً ${session.displayName.trim()}';
    final initial = session.displayName.trim().isEmpty
        ? 'B'
        : session.displayName.trim()[0];

    return Container(
      padding: const EdgeInsets.all(18),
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
      child: Row(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.17),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
            ),
            child: Center(
              child: Text(
                initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 30,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _SmallPill(
                      icon: Icons.verified_user_rounded,
                      text: _statusLabel(session.status),
                    ),
                    _SmallPill(
                      icon: _iconForRole(session.role),
                      text: _roleLabel(session.role),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(String status) {
    return switch (status) {
      'approved' => 'مقبول',
      'rejected' => 'مرفوض',
      'pending' => 'قيد المراجعة',
      _ => status,
    };
  }

  String _roleLabel(String role) {
    return switch (role) {
      'player' => 'لاعب',
      'coach' => 'مدرب',
      'referee' => 'حكم',
      'club_admin' => 'إداري',
      'federation_editor' => 'موظف اتحاد',
      'club_editor' => 'موظف نادي',
      'committee_editor' => 'موظف لجنة',
      _ => role,
    };
  }

  IconData _iconForRole(String role) {
    return switch (role) {
      'coach' => Icons.sports_rounded,
      'referee' => Icons.rule_rounded,
      'club_admin' => Icons.manage_accounts_rounded,
      'federation_editor' => Icons.account_balance_rounded,
      'club_editor' => Icons.shield_rounded,
      'committee_editor' => Icons.emoji_events_rounded,
      _ => Icons.sports_soccer_rounded,
    };
  }
}

class _SmallPill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SmallPill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 15),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color.withValues(alpha: 0.14)),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.10),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF082846),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF607287),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_back_rounded, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPanel extends StatelessWidget {
  final String title;
  final String status;
  final String role;

  const _StatusPanel({
    required this.title,
    required this.status,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5EDF6)),
      ),
      child: Row(
        children: [
          const Icon(Icons.insights_rounded, color: Color(0xFF147DFF)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$title - $role - الحالة: $status',
              style: const TextStyle(
                color: Color(0xFF082846),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
