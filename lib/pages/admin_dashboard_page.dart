import 'dart:convert';

import 'package:flutter/material.dart';

import '../widgets/app_navigation_drawer.dart';
import '../widgets/message_sender_card.dart';
import '../widgets/sign_out_confirmation.dart';

import '../services/admin_service.dart';
import '../services/auth_routing_service.dart';
import 'club_dashboard_page.dart';
import 'committee_dashboard_page.dart';
import 'committees/committee_data.dart';
import 'clubs/club_data.dart';
import 'clubs/federation_club_links.dart';
import 'federation_dashboard_page.dart';
import 'federations/federation_data.dart';
import 'home_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class AdminMessagesPage extends StatelessWidget {
  const AdminMessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('إرسال رسالة')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: const [MessageSenderCard()],
        ),
      ),
    );
  }
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final _service = AdminService();
  String _status = 'pending';

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppHeaderButton(),
          title: const Text('لوحة تحكم الأدمن'),
          centerTitle: true,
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
        body: StreamBuilder<AdminQuerySnapshot>(
          stream: _service.watchRegistrationRequests(_status),
          builder: (context, snapshot) {
            return CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _AdminActionTile(
                        icon: Icons.account_balance_rounded,
                        title: 'إدارة صفحات الاتحادات',
                        subtitle: 'الدخول كأدمن وتعديل محتوى أي اتحاد',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const FederationAdminListPage(),
                            ),
                          );
                        },
                      ),
                      _AdminActionTile(
                        icon: Icons.person_add_alt_1_rounded,
                        title: 'إضافة موظف اتحاد',
                        subtitle: 'إنشاء حساب يقدر يعدل صفحة اتحاد واحد فقط',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const CreateFederationEmployeePage(),
                            ),
                          );
                        },
                      ),
                      _AdminActionTile(
                        icon: Icons.manage_accounts_rounded,
                        title: 'موظفين الاتحادات',
                        subtitle:
                            'عرض موظفي الاتحادات وإدارة الصلاحيات وكلمة المرور',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const FederationEmployeesPage(),
                            ),
                          );
                        },
                      ),
                      _AdminActionTile(
                        icon: Icons.shield_rounded,
                        title: 'إدارة صفحات الأندية',
                        subtitle: 'الدخول كأدمن وتعديل محتوى أي نادي',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ClubAdminListPage(),
                            ),
                          );
                        },
                      ),
                      _AdminActionTile(
                        icon: Icons.emoji_events_rounded,
                        title: 'إدارة صفحات اللجان',
                        subtitle: 'الدخول كأدمن وتعديل محتوى أي لجنة',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const CommitteeAdminListPage(),
                            ),
                          );
                        },
                      ),
                      _AdminActionTile(
                        icon: Icons.person_add_alt_1_rounded,
                        title: 'إضافة موظف لجنة',
                        subtitle: 'إنشاء حساب يقدر يعدل صفحة لجنة واحدة فقط',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const CreateCommitteeEmployeePage(),
                            ),
                          );
                        },
                      ),
                      _AdminActionTile(
                        icon: Icons.person_add_alt_1_rounded,
                        title: 'إضافة موظف نادي',
                        subtitle: 'إنشاء حساب يقدر يعدل صفحة نادي واحد فقط',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const CreateClubEmployeePage(),
                            ),
                          );
                        },
                      ),
                      _AdminActionTile(
                        icon: Icons.admin_panel_settings_rounded,
                        title: 'موظفين الأندية',
                        subtitle:
                            'قسم منفصل لموظفي الأندية وصلاحياتهم وكلمات المرور',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ClubEmployeesPage(),
                            ),
                          );
                        },
                      ),
                      _AdminActionTile(
                        icon: Icons.mark_email_unread_rounded,
                        title: 'إرسال رسالة',
                        subtitle:
                            'إرسال رسالة مباشرة للاعب أو مدرب أو حكم أو إداري',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AdminMessagesPage(),
                            ),
                          );
                        },
                      ),
                    ]),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'pending',
                          label: Text('قيد المراجعة'),
                        ),
                        ButtonSegment(value: 'approved', label: Text('مقبول')),
                        ButtonSegment(value: 'rejected', label: Text('مرفوض')),
                      ],
                      selected: {_status},
                      onSelectionChanged: (selected) {
                        setState(() => _status = selected.first);
                      },
                    ),
                  ),
                ),
                if (snapshot.hasError)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: _StateMessage(
                      icon: Icons.error_outline,
                      text: 'تعذر تحميل الطلبات. تأكد أن الحساب أدمن.',
                    ),
                  )
                else if (!snapshot.hasData)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (snapshot.data!.docs.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: _StateMessage(
                      icon: Icons.inbox_outlined,
                      text: 'لا توجد طلبات في هذه الحالة',
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 18),
                    sliver: SliverList.separated(
                      itemCount: snapshot.data!.docs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final doc = snapshot.data!.docs[index];
                        final data = doc.data();
                        final submittedData =
                            (data['submittedData'] as Map?)
                                ?.cast<String, dynamic>() ??
                            {};
                        final uid = data['uid']?.toString() ?? '';
                        final role = data['role']?.toString() ?? '';
                        final name =
                            submittedData['fullName']?.toString() ?? 'بدون اسم';
                        final sport =
                            submittedData['sportType']?.toString() ??
                            'غير محدد';

                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(child: Text('${index + 1}')),
                            title: Text(name),
                            subtitle: Text('${_roleLabel(role)} - $sport'),
                            trailing: const Icon(Icons.chevron_left),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      RegistrationRequestDetailsPage(
                                        requestId: doc.id,
                                        uid: uid,
                                        role: role,
                                        requestData: data,
                                      ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _roleLabel(String role) {
    return switch (role) {
      'player' => 'لاعب',
      'coach' => 'مدرب',
      'referee' => 'حكم',
      'club_admin' => 'إداري',
      _ => role,
    };
  }
}

class _AdminActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AdminActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_left),
        onTap: onTap,
      ),
    );
  }
}

class FederationEmployeesPage extends StatelessWidget {
  const FederationEmployeesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = AdminService();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppBackButton(),
          title: const Text('موظفين الاتحادات'),
        ),
        body: StreamBuilder<AdminQuerySnapshot>(
          stream: service.watchFederationEmployees(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const _StateMessage(
                icon: Icons.error_outline_rounded,
                text: 'تعذر تحميل موظفي الاتحادات',
              );
            }

            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final employees = snapshot.data!.docs;
            if (employees.isEmpty) {
              return const _StateMessage(
                icon: Icons.manage_accounts_outlined,
                text: 'لا يوجد موظفين اتحادات حالياً',
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: employees.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final doc = employees[index];
                final data = doc.data();
                final federationId = _federationIdFromScope(data['scope']);
                final federation = _federationByNullableId(federationId);
                final name = data['displayName']?.toString() ?? 'بدون اسم';
                final email = data['email']?.toString() ?? '';

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: federation == null
                          ? const Icon(Icons.account_balance_rounded)
                          : Image.asset(
                              federation.logoAsset,
                              fit: BoxFit.contain,
                            ),
                    ),
                    title: Text(name),
                    subtitle: Text(
                      '${federation?.title ?? 'اتحاد غير محدد'}\n$email',
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FederationEmployeeDetailsPage(
                            uid: doc.id,
                            data: data,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class FederationEmployeeDetailsPage extends StatefulWidget {
  final String uid;
  final Map<String, dynamic> data;

  const FederationEmployeeDetailsPage({
    super.key,
    required this.uid,
    required this.data,
  });

  @override
  State<FederationEmployeeDetailsPage> createState() =>
      _FederationEmployeeDetailsPageState();
}

class _FederationEmployeeDetailsPageState
    extends State<FederationEmployeeDetailsPage> {
  final _service = AdminService();
  bool _isChangingPassword = false;
  bool _isDeleting = false;

  @override
  Widget build(BuildContext context) {
    final name = widget.data['displayName']?.toString() ?? 'بدون اسم';
    final email = widget.data['email']?.toString() ?? '';
    final federationId = _federationIdFromScope(widget.data['scope']);
    final federation = _federationByNullableId(federationId);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppBackButton(),
          title: const Text('تفاصيل موظف الاتحاد'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.white,
                      child: federation == null
                          ? const Icon(Icons.account_balance_rounded, size: 34)
                          : Image.asset(federation.logoAsset),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(email, textAlign: TextAlign.center),
                    const SizedBox(height: 6),
                    Text(
                      federation?.title ?? 'اتحاد غير محدد',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF0C75BC)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.lock_reset_rounded),
                title: const Text('تغيير كلمة المرور'),
                subtitle: const Text(
                  'تعيين كلمة مرور جديدة مباشرة بدون إرسال رابط',
                ),
                trailing: _isChangingPassword
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_left),
                onTap: _isChangingPassword ? null : _changePassword,
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.delete_forever_rounded,
                  color: Colors.red,
                ),
                title: const Text('حذف حساب الموظف من التطبيق'),
                subtitle: const Text(
                  'يلغي صلاحية الدخول للداشبورد فوراً، ويحذف Auth عند تفعيل دالة Supabase.',
                ),
                trailing: _isDeleting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_left),
                onTap: _isDeleting ? null : _confirmDelete,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _changePassword() async {
    final newPassword = await showDialog<String>(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        final confirmController = TextEditingController();
        final formKey = GlobalKey<FormState>();

        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تغيير كلمة المرور'),
            content: Form(
              key: formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PasswordField(
                    controller: controller,
                    label: 'كلمة المرور الجديدة',
                    autofocus: true,
                    onChanged: (_) {
                      if (confirmController.text.isNotEmpty) {
                        formKey.currentState?.validate();
                      }
                    },
                    validator: (value) {
                      if (value == null || value.length < 6) {
                        return 'كلمة المرور يجب أن تكون 6 أحرف أو أكثر';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _PasswordField(
                    controller: confirmController,
                    label: 'تأكيد كلمة المرور',
                    validator: (value) {
                      if (value != controller.text) {
                        return 'كلمة المرور غير مطابقة';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  Navigator.pop(context, controller.text);
                },
                child: const Text('تغيير'),
              ),
            ],
          ),
        );
      },
    );

    if (newPassword == null) return;

    setState(() => _isChangingPassword = true);
    try {
      await _service.updateFederationEmployeePassword(
        uid: widget.uid,
        password: newPassword,
      );
      _showMessage('تم تغيير كلمة مرور الموظف بنجاح');
    } on AdminServiceException catch (error) {
      _showMessage(error.message);
    } catch (_) {
      _showMessage('تعذر تغيير كلمة المرور. تأكد أن دالة Supabase مفعلة.');
    } finally {
      if (mounted) setState(() => _isChangingPassword = false);
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('حذف موظف الاتحاد؟'),
          content: const Text(
            'سيتم إلغاء صلاحية هذا الموظف من التطبيق ولن يستطيع دخول الداشبورد.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    setState(() => _isDeleting = true);
    try {
      await _service.revokeFederationEmployee(widget.uid);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حذف موظف الاتحاد من التطبيق')),
      );
    } catch (_) {
      _showMessage('تعذر حذف موظف الاتحاد');
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

Federation? _federationByNullableId(String id) {
  for (final federation in federations) {
    if (federation.id == id) return federation;
  }
  return null;
}

String _federationIdFromScope(dynamic scope) {
  if (scope is Map) {
    return scope['id']?.toString() ?? '';
  }
  if (scope is String) {
    return scope.trim();
  }
  return '';
}

class CreateFederationEmployeePage extends StatefulWidget {
  const CreateFederationEmployeePage({super.key});

  @override
  State<CreateFederationEmployeePage> createState() =>
      _CreateFederationEmployeePageState();
}

class _CreateFederationEmployeePageState
    extends State<CreateFederationEmployeePage> {
  final _formKey = GlobalKey<FormState>();
  final _service = AdminService();
  final _displayName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  Federation _selectedFederation = federations.first;
  bool _isCreating = false;

  @override
  void dispose() {
    _displayName.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppBackButton(),
          title: const Text('إضافة موظف اتحاد'),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(
                          Icons.person_add_alt_1_rounded,
                          color: Color(0xFF0C75BC),
                          size: 64,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'إنشاء حساب موظف اتحاد',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _displayName,
                          decoration: const InputDecoration(
                            labelText: 'اسم الموظف',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.badge_rounded),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'أدخل اسم الموظف';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'البريد الإلكتروني',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.email_rounded),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'أدخل البريد الإلكتروني';
                            }
                            if (!value.contains('@')) {
                              return 'أدخل بريد إلكتروني صحيح';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        _PasswordField(
                          controller: _password,
                          label: 'كلمة المرور',
                          prefixIcon: Icons.lock_rounded,
                          validator: (value) {
                            if (value == null || value.length < 6) {
                              return 'كلمة المرور يجب أن تكون 6 أحرف أو أكثر';
                            }
                            return null;
                          },
                          onChanged: (_) {
                            if (_confirmPassword.text.isNotEmpty) {
                              _formKey.currentState?.validate();
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        _PasswordField(
                          controller: _confirmPassword,
                          label: 'تأكيد كلمة المرور',
                          prefixIcon: Icons.lock_outline_rounded,
                          validator: (value) {
                            if (value != _password.text) {
                              return 'كلمة المرور غير مطابقة';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<Federation>(
                          initialValue: _selectedFederation,
                          decoration: const InputDecoration(
                            labelText: 'الاتحاد',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.account_balance_rounded),
                          ),
                          items: [
                            for (final federation in federations)
                              DropdownMenuItem(
                                value: federation,
                                child: Text(federation.title),
                              ),
                          ],
                          onChanged: _isCreating
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() => _selectedFederation = value);
                                  }
                                },
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: _isCreating ? null : _createEmployee,
                          icon: _isCreating
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.person_add_rounded),
                          label: Text(
                            _isCreating
                                ? 'جاري إنشاء الحساب...'
                                : 'إنشاء موظف الاتحاد',
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'الموظف سيتم تقييده بهذا الاتحاد فقط: ${_selectedFederation.title}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFF5A6A75)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _createEmployee() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isCreating = true);

    try {
      await _service.createFederationEmployee(
        email: _email.text,
        password: _password.text,
        displayName: _displayName.text,
        federationId: _selectedFederation.id,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم إنشاء موظف ${_selectedFederation.title} بنجاح'),
        ),
      );
      _displayName.clear();
      _email.clear();
      _password.clear();
      _confirmPassword.clear();
    } on AdminServiceException catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError('تعذر إنشاء الموظف. تأكد أن حسابك أدمن وأن Supabase مهيأ.');
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class FederationAdminListPage extends StatelessWidget {
  const FederationAdminListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppBackButton(),
          title: const Text('إدارة صفحات الاتحادات'),
        ),
        body: ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: federations.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final federation = federations[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Image.asset(federation.logoAsset, fit: BoxFit.contain),
                ),
                title: Text(federation.title),
                subtitle: Text(federation.category),
                trailing: const Icon(Icons.chevron_left),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          FederationDashboardPage(federationId: federation.id),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class ClubEmployeesPage extends StatelessWidget {
  const ClubEmployeesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = AdminService();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppBackButton(),
          title: const Text('موظفين الأندية'),
        ),
        body: StreamBuilder<AdminQuerySnapshot>(
          stream: service.watchClubEmployees(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const _StateMessage(
                icon: Icons.error_outline_rounded,
                text: 'تعذر تحميل موظفي الأندية',
              );
            }

            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final employees = snapshot.data!.docs;
            if (employees.isEmpty) {
              return const _StateMessage(
                icon: Icons.manage_accounts_outlined,
                text: 'لا يوجد موظفين أندية حالياً',
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: employees.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final doc = employees[index];
                final data = doc.data();
                final clubId = _scopeIdFromValue(data['scope']);
                final club = _clubByNullableId(clubId);
                final name = data['displayName']?.toString() ?? 'بدون اسم';
                final email = data['email']?.toString() ?? '';

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: club?.hasLogo == true
                          ? Image.asset(club!.logoAsset, fit: BoxFit.contain)
                          : const Icon(Icons.shield_rounded),
                    ),
                    title: Text(name),
                    subtitle: Text('${club?.title ?? 'نادي غير محدد'}\n$email'),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ClubEmployeeDetailsPage(uid: doc.id, data: data),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class ClubEmployeeDetailsPage extends StatefulWidget {
  final String uid;
  final Map<String, dynamic> data;

  const ClubEmployeeDetailsPage({
    super.key,
    required this.uid,
    required this.data,
  });

  @override
  State<ClubEmployeeDetailsPage> createState() =>
      _ClubEmployeeDetailsPageState();
}

class _ClubEmployeeDetailsPageState extends State<ClubEmployeeDetailsPage> {
  final _service = AdminService();
  bool _isChangingPassword = false;
  bool _isDeleting = false;

  @override
  Widget build(BuildContext context) {
    final name = widget.data['displayName']?.toString() ?? 'بدون اسم';
    final email = widget.data['email']?.toString() ?? '';
    final clubId = _scopeIdFromValue(widget.data['scope']);
    final club = _clubByNullableId(clubId);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppBackButton(),
          title: const Text('تفاصيل موظف النادي'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.white,
                      child: club?.hasLogo == true
                          ? Image.asset(club!.logoAsset, fit: BoxFit.contain)
                          : const Icon(Icons.shield_rounded, size: 34),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(email, textAlign: TextAlign.center),
                    const SizedBox(height: 6),
                    Text(
                      club?.title ?? 'نادي غير محدد',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF0C75BC)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.lock_reset_rounded),
                title: const Text('تغيير كلمة المرور'),
                subtitle: const Text(
                  'تعيين كلمة مرور جديدة مباشرة بدون إرسال رابط',
                ),
                trailing: _isChangingPassword
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_left),
                onTap: _isChangingPassword ? null : _changePassword,
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.delete_forever_rounded,
                  color: Colors.red,
                ),
                title: const Text('حذف حساب الموظف من التطبيق'),
                subtitle: const Text(
                  'يلغي صلاحية الدخول لداشبورد النادي فوراً.',
                ),
                trailing: _isDeleting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_left),
                onTap: _isDeleting ? null : _confirmDelete,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _changePassword() async {
    final newPassword = await showDialog<String>(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        final confirmController = TextEditingController();
        final formKey = GlobalKey<FormState>();

        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تغيير كلمة المرور'),
            content: Form(
              key: formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PasswordField(
                    controller: controller,
                    label: 'كلمة المرور الجديدة',
                    autofocus: true,
                    onChanged: (_) {
                      if (confirmController.text.isNotEmpty) {
                        formKey.currentState?.validate();
                      }
                    },
                    validator: (value) {
                      if (value == null || value.length < 6) {
                        return 'كلمة المرور يجب أن تكون 6 أحرف أو أكثر';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _PasswordField(
                    controller: confirmController,
                    label: 'تأكيد كلمة المرور',
                    validator: (value) {
                      if (value != controller.text) {
                        return 'كلمة المرور غير مطابقة';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  Navigator.pop(context, controller.text);
                },
                child: const Text('تغيير'),
              ),
            ],
          ),
        );
      },
    );

    if (newPassword == null) return;

    setState(() => _isChangingPassword = true);
    try {
      await _service.updateClubEmployeePassword(
        uid: widget.uid,
        password: newPassword,
      );
      _showMessage('تم تغيير كلمة مرور موظف النادي بنجاح');
    } on AdminServiceException catch (error) {
      _showMessage(error.message);
    } catch (_) {
      _showMessage('تعذر تغيير كلمة المرور. تأكد أن دالة Supabase مفعلة.');
    } finally {
      if (mounted) setState(() => _isChangingPassword = false);
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('حذف موظف النادي؟'),
          content: const Text(
            'سيتم إلغاء صلاحية هذا الموظف من التطبيق ولن يستطيع دخول الداشبورد.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    setState(() => _isDeleting = true);
    try {
      await _service.revokeClubEmployee(widget.uid);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حذف موظف النادي من التطبيق')),
      );
    } catch (_) {
      _showMessage('تعذر حذف موظف النادي');
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class CreateClubEmployeePage extends StatefulWidget {
  const CreateClubEmployeePage({super.key});

  @override
  State<CreateClubEmployeePage> createState() => _CreateClubEmployeePageState();
}

class _CreateClubEmployeePageState extends State<CreateClubEmployeePage> {
  final _formKey = GlobalKey<FormState>();
  final _service = AdminService();
  final _displayName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  Club _selectedClub = clubs.first;
  bool _isCreating = false;

  @override
  void dispose() {
    _displayName.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppBackButton(),
          title: const Text('إضافة موظف نادي'),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(
                          Icons.person_add_alt_1_rounded,
                          color: Color(0xFF0C75BC),
                          size: 64,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'إنشاء حساب موظف نادي',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _displayName,
                          decoration: const InputDecoration(
                            labelText: 'اسم الموظف',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.badge_rounded),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'أدخل اسم الموظف';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'البريد الإلكتروني',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.email_rounded),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'أدخل البريد الإلكتروني';
                            }
                            if (!value.contains('@')) {
                              return 'أدخل بريد إلكتروني صحيح';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        _PasswordField(
                          controller: _password,
                          label: 'كلمة المرور',
                          prefixIcon: Icons.lock_rounded,
                          validator: (value) {
                            if (value == null || value.length < 6) {
                              return 'كلمة المرور يجب أن تكون 6 أحرف أو أكثر';
                            }
                            return null;
                          },
                          onChanged: (_) {
                            if (_confirmPassword.text.isNotEmpty) {
                              _formKey.currentState?.validate();
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        _PasswordField(
                          controller: _confirmPassword,
                          label: 'تأكيد كلمة المرور',
                          prefixIcon: Icons.lock_outline_rounded,
                          validator: (value) {
                            if (value != _password.text) {
                              return 'كلمة المرور غير مطابقة';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<Club>(
                          initialValue: _selectedClub,
                          decoration: const InputDecoration(
                            labelText: 'النادي',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.shield_rounded),
                          ),
                          items: [
                            for (final club in clubs)
                              DropdownMenuItem(
                                value: club,
                                child: Text(club.title),
                              ),
                          ],
                          onChanged: _isCreating
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() => _selectedClub = value);
                                  }
                                },
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: _isCreating ? null : _createEmployee,
                          icon: _isCreating
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.person_add_rounded),
                          label: Text(
                            _isCreating
                                ? 'جاري إنشاء الحساب...'
                                : 'إنشاء موظف النادي',
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'الموظف سيتم تقييده بهذا النادي فقط: ${_selectedClub.title}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFF5A6A75)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _createEmployee() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isCreating = true);

    try {
      await _service.createClubEmployee(
        email: _email.text,
        password: _password.text,
        displayName: _displayName.text,
        clubId: _selectedClub.id,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم إنشاء موظف ${_selectedClub.title} بنجاح')),
      );
      _displayName.clear();
      _email.clear();
      _password.clear();
      _confirmPassword.clear();
    } on AdminServiceException catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError('تعذر إنشاء الموظف. تأكد أن حسابك أدمن وأن Supabase مهيأ.');
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class ClubAdminListPage extends StatelessWidget {
  const ClubAdminListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppBackButton(),
          title: const Text('إدارة صفحات الأندية'),
        ),
        body: ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: clubs.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final club = clubs[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: club.hasLogo
                      ? Image.asset(club.logoAsset, fit: BoxFit.contain)
                      : const Icon(Icons.shield_rounded),
                ),
                title: Text(club.title),
                subtitle: Text(club.category),
                trailing: const Icon(Icons.chevron_left),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ClubDashboardPage(clubId: club.id),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class CommitteeAdminListPage extends StatelessWidget {
  const CommitteeAdminListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppBackButton(),
          title: const Text('إدارة صفحات اللجان'),
        ),
        body: ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: sportsCommittees.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final committee = sportsCommittees[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Image.asset(committee.logoAsset, fit: BoxFit.contain),
                ),
                title: Text(committee.title),
                subtitle: Text(committee.subtitle),
                trailing: const Icon(Icons.chevron_left),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          CommitteeAdminScopePage(committee: committee),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class CommitteeAdminScopePage extends StatelessWidget {
  final SportsCommittee committee;

  const CommitteeAdminScopePage({super.key, required this.committee});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text('إدارة ${committee.title}'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFEAF5FC),
                  child: Image.asset(committee.logoAsset, fit: BoxFit.contain),
                ),
                title: const Text('تعديل الصفحة العامة للجنة'),
                subtitle: Text(committee.title),
                trailing: const Icon(Icons.chevron_left),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          CommitteeDashboardPage(committeeId: committee.id),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'اللجان الداخلية',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            for (final internalCommittee in internalSportsCommittees)
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEAF5FC),
                    child: Icon(
                      Icons.account_tree_rounded,
                      color: Color(0xFF0C75BC),
                    ),
                  ),
                  title: Text(internalCommittee.title),
                  subtitle: Text('تابعة إلى ${committee.title}'),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CommitteeDashboardPage(
                          committeeId: committee.id,
                          internalCommitteeId: internalCommittee.id,
                        ),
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

class CreateCommitteeEmployeePage extends StatefulWidget {
  const CreateCommitteeEmployeePage({super.key});

  @override
  State<CreateCommitteeEmployeePage> createState() =>
      _CreateCommitteeEmployeePageState();
}

class _CreateCommitteeEmployeePageState
    extends State<CreateCommitteeEmployeePage> {
  final _formKey = GlobalKey<FormState>();
  final _service = AdminService();
  final _displayName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  SportsCommittee _selectedCommittee = sportsCommittees.first;
  InternalSportsCommittee _selectedInternalCommittee =
      internalSportsCommittees.first;
  bool _isCreating = false;

  @override
  void dispose() {
    _displayName.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppBackButton(),
          title: const Text('إضافة موظف لجنة'),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(
                          Icons.person_add_alt_1_rounded,
                          color: Color(0xFF0C75BC),
                          size: 64,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'إنشاء حساب موظف لجنة',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _displayName,
                          decoration: const InputDecoration(
                            labelText: 'اسم الموظف',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.badge_rounded),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'أدخل اسم الموظف';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'البريد الإلكتروني',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.email_rounded),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'أدخل البريد الإلكتروني';
                            }
                            if (!value.contains('@')) {
                              return 'أدخل بريد إلكتروني صحيح';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        _PasswordField(
                          controller: _password,
                          label: 'كلمة المرور',
                          prefixIcon: Icons.lock_rounded,
                          validator: (value) {
                            if (value == null || value.length < 6) {
                              return 'كلمة المرور يجب أن تكون 6 أحرف أو أكثر';
                            }
                            return null;
                          },
                          onChanged: (_) {
                            if (_confirmPassword.text.isNotEmpty) {
                              _formKey.currentState?.validate();
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        _PasswordField(
                          controller: _confirmPassword,
                          label: 'تأكيد كلمة المرور',
                          prefixIcon: Icons.lock_outline_rounded,
                          validator: (value) {
                            if (value != _password.text) {
                              return 'كلمة المرور غير مطابقة';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<SportsCommittee>(
                          initialValue: _selectedCommittee,
                          decoration: const InputDecoration(
                            labelText: 'اللجنة الأم',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.emoji_events_rounded),
                          ),
                          items: [
                            for (final committee in sportsCommittees)
                              DropdownMenuItem(
                                value: committee,
                                child: Text(committee.title),
                              ),
                          ],
                          onChanged: _isCreating
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() => _selectedCommittee = value);
                                  }
                                },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<InternalSportsCommittee>(
                          initialValue: _selectedInternalCommittee,
                          decoration: const InputDecoration(
                            labelText: 'اللجنة الداخلية',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.account_tree_rounded),
                          ),
                          items: [
                            for (final committee in internalSportsCommittees)
                              DropdownMenuItem(
                                value: committee,
                                child: Text(committee.title),
                              ),
                          ],
                          onChanged: _isCreating
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(
                                      () => _selectedInternalCommittee = value,
                                    );
                                  }
                                },
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: _isCreating ? null : _createEmployee,
                          icon: _isCreating
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.person_add_rounded),
                          label: Text(
                            _isCreating
                                ? 'جاري إنشاء الحساب...'
                                : 'إنشاء موظف اللجنة',
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'الموظف سيتم تقييده فقط بـ ${_selectedInternalCommittee.title} داخل ${_selectedCommittee.title}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFF5A6A75)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _createEmployee() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isCreating = true);

    try {
      await _service.createCommitteeEmployee(
        email: _email.text,
        password: _password.text,
        displayName: _displayName.text,
        committeeId: committeePageId(
          _selectedCommittee.id,
          _selectedInternalCommittee.id,
        ),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تم إنشاء موظف ${_selectedInternalCommittee.title} بنجاح',
          ),
        ),
      );
      _displayName.clear();
      _email.clear();
      _password.clear();
      _confirmPassword.clear();
    } on AdminServiceException catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError('تعذر إنشاء الموظف. تأكد أن حسابك أدمن وأن Supabase مهيأ.');
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

Club? _clubByNullableId(String id) {
  for (final club in clubs) {
    if (club.id == id) return club;
  }
  return null;
}

String _scopeIdFromValue(dynamic scope) {
  if (scope is Map) {
    return scope['id']?.toString() ?? '';
  }
  if (scope is String) {
    return scope.trim();
  }
  return '';
}

class RegistrationRequestDetailsPage extends StatefulWidget {
  final String requestId;
  final String uid;
  final String role;
  final Map<String, dynamic> requestData;

  const RegistrationRequestDetailsPage({
    super.key,
    required this.requestId,
    required this.uid,
    required this.role,
    required this.requestData,
  });

  @override
  State<RegistrationRequestDetailsPage> createState() =>
      _RegistrationRequestDetailsPageState();
}

class _RegistrationRequestDetailsPageState
    extends State<RegistrationRequestDetailsPage> {
  final _service = AdminService();
  bool _isUpdating = false;
  bool _isSavingProfile = false;
  bool _isDeletingAccount = false;

  @override
  Widget build(BuildContext context) {
    final status = widget.requestData['status']?.toString() ?? 'pending';
    final submittedData =
        (widget.requestData['submittedData'] as Map?)
            ?.cast<String, dynamic>() ??
        {};

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppBackButton(),
          title: const Text('تفاصيل طلب التسجيل'),
        ),
        body: FutureBuilder<AdminDocumentSnapshot>(
          future: _service.getRoleProfile(widget.uid, widget.role),
          builder: (context, snapshot) {
            final profile = snapshot.data?.data() ?? {};
            final hasProfile = profile.isNotEmpty;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _DetailsSection(
                  title: 'ملخص الطلب',
                  rows: {
                    'الحالة': _statusLabel(status),
                    'نوع الحساب': _roleLabel(widget.role),
                    'الاسم': submittedData['fullName']?.toString() ?? '',
                    'البريد': submittedData['email']?.toString() ?? '',
                    'الهاتف': submittedData['phone']?.toString() ?? '',
                    'نوع الرياضة': submittedData['sportType']?.toString() ?? '',
                    'الاتحاد':
                        submittedData['federationName']?.toString() ?? '',
                    'النادي': submittedData['clubName']?.toString() ?? '',
                  },
                ),
                if (hasProfile) ...[
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const Icon(Icons.edit_note_rounded),
                      title: const Text('تعديل بيانات المستخدم'),
                      subtitle: const Text(
                        'الأدمن يقدر يعدل بيانات الطلب والبروفايل بالكامل',
                      ),
                      trailing: const Icon(Icons.chevron_left_rounded),
                      onTap: _isSavingProfile
                          ? null
                          : () => _showEditProfileSheet(profile, submittedData),
                    ),
                  ),
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    color: const Color(0xFFFFF5F5),
                    child: ListTile(
                      leading: const Icon(
                        Icons.delete_forever_rounded,
                        color: Colors.red,
                      ),
                      title: const Text(
                        'حذف حساب المستخدم',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text(
                        'حذف الحساب وبياناته وطلباته من التطبيق نهائياً',
                      ),
                      trailing: _isDeletingAccount
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.chevron_left_rounded),
                      onTap: _isDeletingAccount ? null : _confirmDeleteAccount,
                    ),
                  ),
                  _DetailsSection(
                    title: 'البيانات الأساسية',
                    rows: {
                      'الاسم': profile['fullName']?.toString() ?? '',
                      'الهاتف': profile['phone']?.toString() ?? '',
                      'البريد': profile['email']?.toString() ?? '',
                      'الرقم المدني': profile['civilId']?.toString() ?? '',
                      'الجنس': profile['gender']?.toString() ?? '',
                      'تاريخ الميلاد': profile['birthDate']?.toString() ?? '',
                      'الفئة العمرية': profile['ageGroup']?.toString() ?? '',
                      'الجنسية': profile['nationality']?.toString() ?? '',
                      'المؤهل الدراسي': profile['education']?.toString() ?? '',
                      'مكان العمل': profile['workplace']?.toString() ?? '',
                    },
                  ),
                  _DetailsSection(
                    title: 'الخبرة الرياضية',
                    rows: {
                      'نوع الرياضة': profile['sportType']?.toString() ?? '',
                      'الاتحاد': profile['federationName']?.toString() ?? '',
                      'النادي': profile['clubName']?.toString() ?? '',
                      'المسمى الرياضي': profile['sportJob']?.toString() ?? '',
                    },
                  ),
                  _DocumentsSection(
                    documents:
                        (profile['documents'] as Map?)
                            ?.cast<String, dynamic>() ??
                        {},
                  ),
                ],
                const SizedBox(height: 16),
                if (status == 'pending')
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _isUpdating ? null : _approve,
                          icon: const Icon(Icons.check),
                          label: const Text('موافقة'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isUpdating ? null : _reject,
                          icon: const Icon(Icons.close),
                          label: const Text('رفض'),
                        ),
                      ),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _showEditProfileSheet(
    Map<String, dynamic> profile,
    Map<String, dynamic> submittedData,
  ) async {
    final contactInfo =
        (profile['contactInfo'] as Map?)?.cast<String, dynamic>() ?? {};
    final fullName = TextEditingController(
      text: _profileText(profile, submittedData, 'fullName'),
    );
    final phone = TextEditingController(
      text: _profileText(profile, submittedData, 'phone'),
    );
    final civilId = TextEditingController(
      text: _profileText(profile, submittedData, 'civilId'),
    );
    final birthDate = TextEditingController(
      text: profile['birthDate']?.toString() ?? '',
    );
    final ageGroup = TextEditingController(
      text: profile['ageGroup']?.toString() ?? '',
    );
    final nationality = TextEditingController(
      text: profile['nationality']?.toString() ?? '',
    );
    final education = TextEditingController(
      text: profile['education']?.toString() ?? '',
    );
    final workplace = TextEditingController(
      text: profile['workplace']?.toString() ?? '',
    );
    final sportType = TextEditingController(
      text: _profileText(profile, submittedData, 'sportType'),
    );
    final sportJob = TextEditingController(
      text: profile['sportJob']?.toString() ?? '',
    );
    final sportsNotes = TextEditingController(
      text: profile['sportsNotes']?.toString() ?? '',
    );
    final roleExperience = TextEditingController(
      text: profile['roleExperience']?.toString() ?? '',
    );
    final trainingExperience = TextEditingController(
      text: profile['trainingExperience']?.toString() ?? '',
    );
    final trainedPlayers = TextEditingController(
      text: profile['trainedPlayers']?.toString() ?? '',
    );
    final criminalRecordDetails = TextEditingController(
      text: profile['criminalRecordDetails']?.toString() ?? '',
    );
    final instagram = TextEditingController(
      text: contactInfo['instagram']?.toString() ?? '',
    );
    final x = TextEditingController(text: contactInfo['x']?.toString() ?? '');
    final snapchat = TextEditingController(
      text: contactInfo['snapchat']?.toString() ?? '',
    );
    final tiktok = TextEditingController(
      text: contactInfo['tiktok']?.toString() ?? '',
    );
    final otherContact = TextEditingController(
      text: contactInfo['other']?.toString() ?? '',
    );
    final healthInfo =
        (profile['healthInfo'] as Map?)?.cast<String, dynamic>() ?? {};
    final travelInfo =
        (profile['travelInfo'] as Map?)?.cast<String, dynamic>() ?? {};
    final bloodType = TextEditingController(
      text: healthInfo['bloodType']?.toString() ?? '',
    );
    final height = TextEditingController(
      text: healthInfo['height']?.toString() ?? '',
    );
    final weight = TextEditingController(
      text: healthInfo['weight']?.toString() ?? '',
    );
    final weightUnit = TextEditingController(
      text: healthInfo['weightUnit']?.toString() ?? '',
    );
    final allergyDetails = TextEditingController(
      text: healthInfo['allergyDetails']?.toString() ?? '',
    );
    final chronicDiseaseDetails = TextEditingController(
      text: healthInfo['chronicDiseaseDetails']?.toString() ?? '',
    );
    final surgeryDetails = TextEditingController(
      text: healthInfo['surgeryDetails']?.toString() ?? '',
    );
    final injuryName = TextEditingController(
      text: healthInfo['injuryName']?.toString() ?? '',
    );
    final injuryDate = TextEditingController(
      text: healthInfo['injuryDate']?.toString() ?? '',
    );
    final dopingPenaltyDetails = TextEditingController(
      text: healthInfo['dopingPenaltyDetails']?.toString() ?? '',
    );
    final passportNumber = TextEditingController(
      text: travelInfo['passportNumber']?.toString() ?? '',
    );
    final passportExpiry = TextEditingController(
      text: travelInfo['passportExpiry']?.toString() ?? '',
    );
    final policyNumber = TextEditingController(
      text: travelInfo['policyNumber']?.toString() ?? '',
    );
    final policyExpiry = TextEditingController(
      text: travelInfo['policyExpiry']?.toString() ?? '',
    );
    final travelInsuranceNumber = TextEditingController(
      text: travelInfo['travelInsuranceNumber']?.toString() ?? '',
    );
    final travelInsuranceExpiry = TextEditingController(
      text: travelInfo['travelInsuranceExpiry']?.toString() ?? '',
    );
    final visaNumber = TextEditingController(
      text: travelInfo['visaNumber']?.toString() ?? '',
    );
    final visaExpiry = TextEditingController(
      text: travelInfo['visaExpiry']?.toString() ?? '',
    );
    final experienceJson = TextEditingController(
      text: _encodeJson(profile['experienceSummary'] ?? const []),
    );
    final achievementsJson = TextEditingController(
      text: _encodeJson(profile['achievements'] ?? const []),
    );
    final documentsJson = TextEditingController(
      text: _encodeJson(profile['documents'] ?? const {}),
    );

    String? gender = profile['gender']?.toString().isNotEmpty == true
        ? profile['gender'].toString()
        : null;
    if (gender != 'ذكر' && gender != 'أنثى') gender = null;
    bool isMinor = profile['isMinor'] == true;
    bool hasCriminalRecord = profile['hasCriminalRecord'] == true;
    bool hasAllergy = healthInfo['hasAllergy'] == true;
    bool hasChronicDisease = healthInfo['hasChronicDisease'] == true;
    bool hadSurgery = healthInfo['hadSurgery'] == true;
    bool hadInjury = healthInfo['hadInjury'] == true;
    bool hadDopingPenalty = healthInfo['hadDopingPenalty'] == true;
    bool declarationAccepted = profile['dataDeclarationAccepted'] == true;
    String? federationName = _profileText(
      profile,
      submittedData,
      'federationName',
    );
    if (federationName.isEmpty) federationName = null;
    if (!federations.any((federation) => federation.title == federationName)) {
      federationName = null;
    }
    String? clubName = validClubTitleForFederation(
      federationName,
      _profileText(profile, submittedData, 'clubName'),
    );
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              final clubOptions = clubsForFederationTitle(federationName);
              return Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
                ),
                child: Form(
                  key: formKey,
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.manage_accounts_rounded,
                            color: Colors.blue.shade700,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'تعديل بيانات المستخدم',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _sheetTitle(context, 'البيانات الأساسية'),
                      _adminEditField(fullName, 'الاسم الكامل', required: true),
                      _adminEditField(phone, 'الهاتف'),
                      _adminEditField(civilId, 'الرقم المدني'),
                      DropdownButtonFormField<String>(
                        initialValue: gender,
                        decoration: const InputDecoration(labelText: 'الجنس'),
                        items: const [
                          DropdownMenuItem(value: 'ذكر', child: Text('ذكر')),
                          DropdownMenuItem(value: 'أنثى', child: Text('أنثى')),
                        ],
                        onChanged: (value) =>
                            setSheetState(() => gender = value),
                      ),
                      const SizedBox(height: 10),
                      _adminEditField(birthDate, 'تاريخ الميلاد'),
                      _adminEditField(ageGroup, 'الفئة العمرية'),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('أقل من السن القانوني'),
                        value: isMinor,
                        onChanged: (value) =>
                            setSheetState(() => isMinor = value),
                      ),
                      _adminEditField(nationality, 'الجنسية'),
                      _adminEditField(education, 'المؤهل الدراسي'),
                      _adminEditField(workplace, 'مكان العمل'),
                      const SizedBox(height: 8),
                      _sheetTitle(context, 'معلومات التواصل'),
                      _adminEditField(instagram, 'إنستغرام'),
                      _adminEditField(x, 'إكس'),
                      _adminEditField(snapchat, 'سناب شات'),
                      _adminEditField(tiktok, 'تيك توك'),
                      _adminEditField(otherContact, 'وسائل تواصل أخرى'),
                      const SizedBox(height: 8),
                      _sheetTitle(context, 'الخبرة الرياضية'),
                      _adminEditField(sportType, 'نوع الرياضة'),
                      DropdownButtonFormField<String>(
                        initialValue: federationName,
                        decoration: const InputDecoration(labelText: 'الاتحاد'),
                        isExpanded: true,
                        items: federations
                            .map(
                              (federation) => DropdownMenuItem(
                                value: federation.title,
                                child: Text(federation.title),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setSheetState(() {
                            federationName = value;
                            clubName = validClubTitleForFederation(
                              federationName,
                              clubName,
                            );
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: clubName,
                        decoration: const InputDecoration(labelText: 'النادي'),
                        isExpanded: true,
                        items: clubOptions
                            .map(
                              (club) => DropdownMenuItem(
                                value: club.title,
                                child: Text(club.title),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setSheetState(() => clubName = value),
                      ),
                      _adminEditField(sportJob, 'المسمى الوظيفي الرياضي'),
                      _adminEditField(
                        sportsNotes,
                        'ملاحظات أخرى للخبرة الرياضية',
                        maxLines: 3,
                      ),
                      _adminEditField(
                        roleExperience,
                        'الخبرة الرياضية / التحكيمية / الإدارية',
                        maxLines: 3,
                      ),
                      _adminEditField(
                        trainingExperience,
                        'مختصر عن الخبرة التدريبية',
                        maxLines: 3,
                      ),
                      _adminEditField(
                        trainedPlayers,
                        'أبرز اللاعبين تم تدريبهم',
                        maxLines: 3,
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'سبق وتمت إدانته بجريمة مخلة بالشرف والأمانة',
                        ),
                        value: hasCriminalRecord,
                        onChanged: (value) =>
                            setSheetState(() => hasCriminalRecord = value),
                      ),
                      _adminEditField(
                        criminalRecordDetails,
                        'تفاصيل الإدانة',
                        maxLines: 2,
                      ),
                      _adminJsonField(
                        experienceJson,
                        'مختصر الخبرات الرياضية JSON',
                        isList: true,
                      ),
                      _adminJsonField(
                        achievementsJson,
                        'الإنجازات والبطولات JSON',
                        isList: true,
                      ),
                      const SizedBox(height: 8),
                      _sheetTitle(context, 'المعلومات الصحية'),
                      _adminEditField(bloodType, 'فصيلة الدم'),
                      _adminEditField(
                        height,
                        'الطول',
                        keyboardType: TextInputType.number,
                      ),
                      _adminEditField(
                        weight,
                        'الوزن',
                        keyboardType: TextInputType.number,
                      ),
                      _adminEditField(weightUnit, 'وحدة الوزن'),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('لديه حساسية'),
                        value: hasAllergy,
                        onChanged: (value) =>
                            setSheetState(() => hasAllergy = value),
                      ),
                      _adminEditField(allergyDetails, 'تفاصيل الحساسية'),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('لديه أمراض مزمنة'),
                        value: hasChronicDisease,
                        onChanged: (value) =>
                            setSheetState(() => hasChronicDisease = value),
                      ),
                      _adminEditField(
                        chronicDiseaseDetails,
                        'تفاصيل الأمراض المزمنة',
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('أجرى عملية جراحية'),
                        value: hadSurgery,
                        onChanged: (value) =>
                            setSheetState(() => hadSurgery = value),
                      ),
                      _adminEditField(surgeryDetails, 'تفاصيل العملية'),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('تعرض لإصابة'),
                        value: hadInjury,
                        onChanged: (value) =>
                            setSheetState(() => hadInjury = value),
                      ),
                      _adminEditField(injuryName, 'اسم الإصابة'),
                      _adminEditField(injuryDate, 'تاريخ الإصابة'),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('لديه عقوبة منشطات'),
                        value: hadDopingPenalty,
                        onChanged: (value) =>
                            setSheetState(() => hadDopingPenalty = value),
                      ),
                      _adminEditField(
                        dopingPenaltyDetails,
                        'تفاصيل عقوبة المنشطات',
                      ),
                      const SizedBox(height: 8),
                      _sheetTitle(context, 'بيانات السفر'),
                      _adminEditField(passportNumber, 'رقم جواز السفر'),
                      _adminEditField(passportExpiry, 'تاريخ انتهاء الجواز'),
                      _adminEditField(policyNumber, 'رقم البوليصة'),
                      _adminEditField(policyExpiry, 'تاريخ انتهاء البوليصة'),
                      _adminEditField(
                        travelInsuranceNumber,
                        'رقم التأمين الصحي',
                      ),
                      _adminEditField(
                        travelInsuranceExpiry,
                        'تاريخ انتهاء التأمين الصحي',
                      ),
                      _adminEditField(visaNumber, 'رقم التأشيرة'),
                      _adminEditField(visaExpiry, 'تاريخ انتهاء التأشيرة'),
                      const SizedBox(height: 8),
                      _sheetTitle(context, 'المستندات والإقرار'),
                      _adminJsonField(
                        documentsJson,
                        'المستندات والروابط JSON',
                        isList: false,
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('أقر بأن البيانات صحيحة'),
                        value: declarationAccepted,
                        onChanged: (value) =>
                            setSheetState(() => declarationAccepted = value),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _isSavingProfile
                            ? null
                            : () async {
                                if (!formKey.currentState!.validate()) return;
                                final experiences = _decodeJsonList(
                                  experienceJson.text,
                                );
                                final achievements = _decodeJsonList(
                                  achievementsJson.text,
                                );
                                final documents = _decodeJsonMap(
                                  documentsJson.text,
                                );
                                if (experiences == null ||
                                    achievements == null ||
                                    documents == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'تأكد من صحة حقول JSON قبل الحفظ',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                setSheetState(() => _isSavingProfile = true);
                                final saved = await _saveAdminProfileEdit(
                                  updates: {
                                    'fullName': fullName.text,
                                    'phone': phone.text,
                                    'email':
                                        profile['email']?.toString() ??
                                        submittedData['email']?.toString() ??
                                        '',
                                    'civilId': civilId.text,
                                    'gender': gender ?? '',
                                    'birthDate': birthDate.text,
                                    'ageGroup': ageGroup.text,
                                    'isMinor': isMinor,
                                    'nationality': nationality.text,
                                    'education': education.text,
                                    'workplace': workplace.text,
                                    'sportType': sportType.text,
                                    'sportJob': sportJob.text,
                                    'federationName': federationName ?? '',
                                    'clubName': clubName ?? '',
                                    'sportsNotes': sportsNotes.text,
                                    'roleExperience': roleExperience.text,
                                    'trainingExperience':
                                        trainingExperience.text,
                                    'trainedPlayers': trainedPlayers.text,
                                    'hasCriminalRecord': hasCriminalRecord,
                                    'criminalRecordDetails':
                                        criminalRecordDetails.text,
                                    'experienceSummary': experiences,
                                    'achievements': achievements,
                                    'healthInfo': {
                                      'bloodType': bloodType.text.trim(),
                                      'height': height.text.trim(),
                                      'weight': weight.text.trim(),
                                      'weightUnit': weightUnit.text.trim(),
                                      'hasAllergy': hasAllergy,
                                      'allergyDetails': allergyDetails.text
                                          .trim(),
                                      'hasChronicDisease': hasChronicDisease,
                                      'chronicDiseaseDetails':
                                          chronicDiseaseDetails.text.trim(),
                                      'hadSurgery': hadSurgery,
                                      'surgeryDetails': surgeryDetails.text
                                          .trim(),
                                      'hadInjury': hadInjury,
                                      'injuryName': injuryName.text.trim(),
                                      'injuryDate': injuryDate.text.trim(),
                                      'hadDopingPenalty': hadDopingPenalty,
                                      'dopingPenaltyDetails':
                                          dopingPenaltyDetails.text.trim(),
                                    },
                                    'travelInfo': {
                                      'passportNumber': passportNumber.text
                                          .trim(),
                                      'passportExpiry': passportExpiry.text
                                          .trim(),
                                      'policyNumber': policyNumber.text.trim(),
                                      'policyExpiry': policyExpiry.text.trim(),
                                      'travelInsuranceNumber':
                                          travelInsuranceNumber.text.trim(),
                                      'travelInsuranceExpiry':
                                          travelInsuranceExpiry.text.trim(),
                                      'visaNumber': visaNumber.text.trim(),
                                      'visaExpiry': visaExpiry.text.trim(),
                                    },
                                    'documents': documents,
                                    'dataDeclarationAccepted':
                                        declarationAccepted,
                                    'contactInfo': {
                                      'instagram': instagram.text.trim(),
                                      'x': x.text.trim(),
                                      'snapchat': snapchat.text.trim(),
                                      'tiktok': tiktok.text.trim(),
                                      'other': otherContact.text.trim(),
                                    },
                                  },
                                );
                                if (!context.mounted) return;
                                if (saved) {
                                  Navigator.pop(sheetContext);
                                } else {
                                  setSheetState(() => _isSavingProfile = false);
                                }
                              },
                        icon: _isSavingProfile
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_rounded),
                        label: const Text('حفظ التعديل'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );

    fullName.dispose();
    phone.dispose();
    civilId.dispose();
    birthDate.dispose();
    ageGroup.dispose();
    nationality.dispose();
    education.dispose();
    workplace.dispose();
    sportType.dispose();
    sportJob.dispose();
    sportsNotes.dispose();
    roleExperience.dispose();
    trainingExperience.dispose();
    trainedPlayers.dispose();
    criminalRecordDetails.dispose();
    instagram.dispose();
    x.dispose();
    snapchat.dispose();
    tiktok.dispose();
    otherContact.dispose();
    bloodType.dispose();
    height.dispose();
    weight.dispose();
    weightUnit.dispose();
    allergyDetails.dispose();
    chronicDiseaseDetails.dispose();
    surgeryDetails.dispose();
    injuryName.dispose();
    injuryDate.dispose();
    dopingPenaltyDetails.dispose();
    passportNumber.dispose();
    passportExpiry.dispose();
    policyNumber.dispose();
    policyExpiry.dispose();
    travelInsuranceNumber.dispose();
    travelInsuranceExpiry.dispose();
    visaNumber.dispose();
    visaExpiry.dispose();
    experienceJson.dispose();
    achievementsJson.dispose();
    documentsJson.dispose();
  }

  Widget _adminEditField(
    TextEditingController controller,
    String label, {
    bool required = false,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(labelText: label),
        validator: required
            ? (value) {
                if ((value ?? '').trim().isEmpty) return 'هذا الحقل مطلوب';
                return null;
              }
            : null,
      ),
    );
  }

  Widget _adminJsonField(
    TextEditingController controller,
    String label, {
    required bool isList,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        minLines: 4,
        maxLines: 8,
        textDirection: TextDirection.ltr,
        decoration: InputDecoration(
          labelText: label,
          alignLabelWithHint: true,
          helperText: isList
              ? 'يجب أن تكون القيمة قائمة JSON مثل []'
              : 'يجب أن تكون القيمة كائن JSON مثل {}',
        ),
        validator: (value) {
          final decoded = _decodeJson(value ?? '');
          if (isList && decoded is! List) return 'أدخل قائمة JSON صحيحة';
          if (!isList && decoded is! Map) return 'أدخل كائن JSON صحيح';
          return null;
        },
      ),
    );
  }

  Widget _sheetTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Colors.blue.shade700,
        ),
      ),
    );
  }

  String _encodeJson(Object? value) {
    return const JsonEncoder.withIndent('  ').convert(value);
  }

  Object? _decodeJson(String value) {
    try {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return null;
      return jsonDecode(trimmed);
    } catch (_) {
      return null;
    }
  }

  List<dynamic>? _decodeJsonList(String value) {
    final decoded = _decodeJson(value);
    return decoded is List ? decoded : null;
  }

  Map<String, dynamic>? _decodeJsonMap(String value) {
    final decoded = _decodeJson(value);
    if (decoded is Map) return decoded.cast<String, dynamic>();
    return null;
  }

  Future<bool> _saveAdminProfileEdit({
    required Map<String, dynamic> updates,
  }) async {
    try {
      await _service.updateUserProfile(
        uid: widget.uid,
        requestId: widget.requestId,
        updates: updates,
      );
      if (!mounted) return false;
      setState(() {});
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حفظ بيانات المستخدم')));
      return true;
    } catch (_) {
      if (!mounted) return false;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تعذر حفظ بيانات المستخدم')));
      return false;
    }
  }

  String _profileText(
    Map<String, dynamic> profile,
    Map<String, dynamic> submittedData,
    String key,
  ) {
    final profileValue = profile[key]?.toString() ?? '';
    if (profileValue.trim().isNotEmpty) return profileValue;
    return submittedData[key]?.toString() ?? '';
  }

  Future<void> _approve() async {
    await _update(() {
      return _service.approveRequest(
        requestId: widget.requestId,
        uid: widget.uid,
        role: widget.role,
      );
    }, 'تم قبول الطلب');
  }

  Future<void> _reject() async {
    await _update(() {
      return _service.rejectRequest(
        requestId: widget.requestId,
        uid: widget.uid,
        role: widget.role,
      );
    }, 'تم رفض الطلب');
  }

  Future<void> _confirmDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => const _AdminDeleteAccountDialog(),
    );
    if (confirmed != true) return;

    setState(() => _isDeletingAccount = true);
    try {
      await _service.deleteUserAccount(widget.uid);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حذف حساب المستخدم')));
      Navigator.pop(context);
    } on AdminServiceException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تعذر حذف الحساب')));
    } finally {
      if (mounted) setState(() => _isDeletingAccount = false);
    }
  }

  Future<void> _update(Future<void> Function() action, String message) async {
    setState(() => _isUpdating = true);
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تعذر تحديث الطلب')));
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  String _roleLabel(String role) {
    return switch (role) {
      'player' => 'لاعب',
      'coach' => 'مدرب',
      'referee' => 'حكم',
      'club_admin' => 'إداري',
      _ => role,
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

class _DetailsSection extends StatelessWidget {
  final String title;
  final Map<String, String> rows;

  const _DetailsSection({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 10),
            ...rows.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 110,
                      child: Text(
                        entry.key,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      child: Text(entry.value.isEmpty ? '-' : entry.value),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _AdminDeleteAccountDialog extends StatefulWidget {
  const _AdminDeleteAccountDialog();

  @override
  State<_AdminDeleteAccountDialog> createState() =>
      _AdminDeleteAccountDialogState();
}

class _AdminDeleteAccountDialogState extends State<_AdminDeleteAccountDialog> {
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
        title: const Text('حذف حساب المستخدم؟'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'سيتم حذف الحساب وبياناته وطلباته ومستنداته من التطبيق نهائياً. اكتب كلمة "حذف" للتأكيد.',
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

class _DocumentsSection extends StatelessWidget {
  final Map<String, dynamic> documents;

  const _DocumentsSection({required this.documents});

  @override
  Widget build(BuildContext context) {
    final rows = <String, String>{
      'الصورة الشخصية': documents['profilePhotoUrl']?.toString() ?? '',
      'جواز السفر': documents['passportUrl']?.toString() ?? '',
      'البوليصة': documents['policyUrl']?.toString() ?? '',
      'التأمين الصحي': documents['travelInsuranceUrl']?.toString() ?? '',
      'التأشيرة': documents['visaUrl']?.toString() ?? '',
      'موافقة ولي الأمر': documents['guardianApprovalUrl']?.toString() ?? '',
      'تقرير العملية': documents['surgeryReportUrl']?.toString() ?? '',
      'تقرير الإصابة': documents['injuryReportUrl']?.toString() ?? '',
      'الأشعة والتحاليل': documents['testsUrl']?.toString() ?? '',
      'الشهادات': _listCount(documents['certificates']),
      'التقارير الطبية': _listCount(documents['medicalReports']),
    };

    return _DetailsSection(title: 'المستندات', rows: rows);
  }

  String _listCount(Object? value) {
    if (value is List) return '${value.length} ملف';
    return '0 ملف';
  }
}

class _StateMessage extends StatelessWidget {
  final IconData icon;
  final String text;

  const _StateMessage({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 54, color: Colors.grey),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData? prefixIcon;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;

  const _PasswordField({
    required this.controller,
    required this.label,
    this.prefixIcon,
    this.autofocus = false,
    this.onChanged,
    this.validator,
  });

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      autofocus: widget.autofocus,
      obscureText: !_visible,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        labelText: widget.label,
        border: const OutlineInputBorder(),
        prefixIcon: widget.prefixIcon == null ? null : Icon(widget.prefixIcon),
        suffixIcon: IconButton(
          tooltip: _visible ? 'إخفاء كلمة المرور' : 'إظهار كلمة المرور',
          onPressed: () => setState(() => _visible = !_visible),
          icon: Icon(_visible ? Icons.visibility_off : Icons.visibility),
        ),
      ),
      onChanged: widget.onChanged,
      validator: widget.validator,
    );
  }
}
