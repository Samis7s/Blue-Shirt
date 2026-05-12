import 'package:flutter/material.dart';

import '../services/auth_routing_service.dart';
import '../widgets/app_navigation_drawer.dart';
import '../widgets/board_members_editor.dart';
import '../widgets/message_sender_card.dart';
import '../widgets/organization_tables_editor.dart';
import '../widgets/sign_out_confirmation.dart';
import 'committees/committee_data.dart';
import 'home_page.dart';

class CommitteeDashboardPage extends StatelessWidget {
  final String committeeId;
  final String? internalCommitteeId;
  final UserRoleSession? session;

  const CommitteeDashboardPage({
    super.key,
    required this.committeeId,
    this.internalCommitteeId,
    this.session,
  });

  @override
  Widget build(BuildContext context) {
    final parsed = committeeId.contains('__')
        ? parseCommitteePageId(committeeId)
        : (
            parent: committeeById(committeeId),
            internal: internalCommitteeId == null
                ? null
                : internalCommitteeById(internalCommitteeId!),
          );
    final committee = parsed.parent;
    final internalCommittee = parsed.internal;
    final pageId = committeePageId(committee.id, internalCommittee?.id);
    final pageTitle = internalCommittee == null
        ? 'الصفحة العامة - ${committee.title}'
        : '${internalCommittee.title} - ${committee.title}';
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppHeaderButton(),
          title: Text('داشبورد $pageTitle'),
          actions: [
            IconButton(
              tooltip: 'تسجيل الخروج',
              onPressed: () async {
                final confirmed = await confirmSignOut(context);
                if (!confirmed) return;
                await AuthRoutingService().signOut();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const HomePage()),
                  (_) => false,
                );
              },
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _DashboardHeader(
              committee: committee,
              internalCommittee: internalCommittee,
            ),
            const SizedBox(height: 14),
            _SectionCard(
              title: 'أبطالنا',
              icon: Icons.workspace_premium_rounded,
              child: const Text(
                'تم تجهيز هذا القسم ليكون قابل للتعديل من موظف اللجنة. سنربطه بجدول الأبطال في الخطوة التالية عند تحديد حقول البطل المطلوبة.',
                style: TextStyle(height: 1.7),
              ),
            ),
            _SectionCard(
              title: 'إرسال رسالة',
              icon: Icons.mark_email_unread_rounded,
              child: const MessageSenderCard(),
            ),
            _SectionCard(
              title: 'مجلس الإدارة',
              icon: Icons.groups_3_rounded,
              child: BoardMembersEditor(
                ownerType: 'committee',
                ownerId: pageId,
              ),
            ),
            _SectionCard(
              title: 'الإنجازات والبطولات',
              icon: Icons.emoji_events_rounded,
              child: OrganizationAchievementsEditor(
                ownerType: 'committee',
                ownerId: pageId,
              ),
            ),
            _SectionCard(
              title: 'القوانين والشعارات',
              icon: Icons.article_rounded,
              child: OrganizationDocumentsEditor(
                ownerType: 'committee',
                ownerId: pageId,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  final SportsCommittee committee;
  final InternalSportsCommittee? internalCommittee;

  const _DashboardHeader({required this.committee, this.internalCommittee});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: Colors.white,
              child: Image.asset(committee.logoAsset, fit: BoxFit.contain),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    internalCommittee?.title ?? committee.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    internalCommittee == null
                        ? 'تعديل الصفحة العامة للجنة'
                        : 'الصلاحية محصورة داخل ${committee.title}',
                    style: const TextStyle(color: Color(0xFF647887)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF0C75BC)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
