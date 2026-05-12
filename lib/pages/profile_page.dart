import 'package:flutter/material.dart';

import '../widgets/app_navigation_drawer.dart';

import '../services/auth_routing_service.dart';
import '../services/profile_service.dart';

const _deepBlue = Color(0xFF064C86);
const _royalBlue = Color(0xFF147DFF);
const _pageBg = Color(0xFFF5F8FC);
const _ink = Color(0xFF082846);

class ProfilePage extends StatefulWidget {
  final UserRoleSession session;

  const ProfilePage({super.key, required this.session});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _service = ProfileService();
  final _formKey = GlobalKey<FormState>();

  final _displayName = TextEditingController();
  final _phone = TextEditingController();
  final _civilId = TextEditingController();
  final _gender = TextEditingController();
  final _birthDate = TextEditingController();
  final _nationality = TextEditingController();
  final _education = TextEditingController();
  final _workplace = TextEditingController();
  final _sportType = TextEditingController();
  final _federationName = TextEditingController();
  final _clubName = TextEditingController();
  final _instagram = TextEditingController();
  final _snapchat = TextEditingController();
  final _tiktok = TextEditingController();
  final _otherContact = TextEditingController();

  late Future<UserProfileData> _profileFuture;
  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
  }

  @override
  void dispose() {
    for (final controller in [
      _displayName,
      _phone,
      _civilId,
      _gender,
      _birthDate,
      _nationality,
      _education,
      _workplace,
      _sportType,
      _federationName,
      _clubName,
      _instagram,
      _snapchat,
      _tiktok,
      _otherContact,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<UserProfileData> _loadProfile() async {
    final data = await _service.loadProfile(
      uid: widget.session.uid,
      role: widget.session.role,
    );
    _fillControllers(data);
    return data;
  }

  void _fillControllers(UserProfileData data) {
    final user = data.userData;
    final profile = data.profileData;
    final contactInfo =
        (profile['contactInfo'] as Map?)?.cast<String, dynamic>() ?? {};

    _displayName.text =
        user['displayName']?.toString() ??
        profile['fullName']?.toString() ??
        widget.session.displayName;
    _phone.text =
        user['phone']?.toString() ?? profile['phone']?.toString() ?? '';
    _civilId.text =
        user['civilId']?.toString() ?? profile['civilId']?.toString() ?? '';
    _gender.text = profile['gender']?.toString() ?? '';
    _birthDate.text = profile['birthDate']?.toString() ?? '';
    _nationality.text = profile['nationality']?.toString() ?? '';
    _education.text = profile['education']?.toString() ?? '';
    _workplace.text = profile['workplace']?.toString() ?? '';
    _sportType.text =
        profile['sportType']?.toString() ??
        _nested(profile, 'sportInfo', 'sportType');
    _federationName.text =
        profile['federationName']?.toString() ??
        _nested(profile, 'sportInfo', 'federationName');
    _clubName.text =
        profile['clubName']?.toString() ??
        _nested(profile, 'sportInfo', 'clubName');
    _instagram.text = contactInfo['instagram']?.toString() ?? '';
    _snapchat.text = contactInfo['snapchat']?.toString() ?? '';
    _tiktok.text = contactInfo['tiktok']?.toString() ?? '';
    _otherContact.text = contactInfo['other']?.toString() ?? '';
  }

  String _nested(Map<String, dynamic> data, String mapKey, String fieldKey) {
    final nested = (data[mapKey] as Map?)?.cast<String, dynamic>() ?? {};
    return nested[fieldKey]?.toString() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _pageBg,
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppBackButton(),
          title: const Text('حسابي'),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: IconButton.filledTonal(
                tooltip: _isEditing ? 'إلغاء' : 'تعديل',
                onPressed: _isSaving
                    ? null
                    : () {
                        setState(() => _isEditing = !_isEditing);
                        if (!_isEditing) {
                          _profileFuture = _loadProfile();
                        }
                      },
                icon: Icon(_isEditing ? Icons.close : Icons.edit_rounded),
              ),
            ),
          ],
        ),
        body: FutureBuilder<UserProfileData>(
          future: _profileFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError || !snapshot.hasData) {
              return const Center(child: Text('تعذر تحميل بيانات البروفايل'));
            }

            final data = snapshot.data!;
            return Form(
              key: _formKey,
              child: Stack(
                children: [
                  ListView(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      8,
                      16,
                      _isEditing ? 104 : 24,
                    ),
                    children: [
                      _Header(data: data, isEditing: _isEditing),
                      const SizedBox(height: 16),
                      _Section(
                        title: 'البيانات الأساسية',
                        icon: Icons.badge_rounded,
                        children: [
                          _field(_displayName, 'الاسم', required: true),
                          _field(
                            _phone,
                            'الهاتف',
                            keyboardType: TextInputType.phone,
                          ),
                          _field(_civilId, 'الرقم المدني', locked: true),
                          _field(_gender, 'الجنس', locked: true),
                          _field(_birthDate, 'تاريخ الميلاد'),
                          _field(_nationality, 'الجنسية'),
                        ],
                      ),
                      _Section(
                        title: 'معلومات التواصل',
                        icon: Icons.connect_without_contact_rounded,
                        children: [
                          _field(_education, 'المؤهل الدراسي'),
                          _field(_workplace, 'مكان العمل / الدراسة'),
                          _field(_instagram, 'انستغرام'),
                          _field(_snapchat, 'سناب'),
                          _field(_tiktok, 'تيك توك'),
                          _field(_otherContact, 'وسائل تواصل أخرى'),
                        ],
                      ),
                      _Section(
                        title: 'المعلومات الرياضية',
                        icon: Icons.sports_soccer_rounded,
                        children: [
                          _field(_sportType, 'نوع الرياضة'),
                          _field(_federationName, 'اسم الاتحاد'),
                          _field(_clubName, 'اسم النادي'),
                        ],
                      ),
                    ],
                  ),
                  if (_isEditing)
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 16,
                      child: SafeArea(
                        top: false,
                        child: _SaveBar(
                          isSaving: _isSaving,
                          onCancel: _isSaving
                              ? null
                              : () {
                                  setState(() {
                                    _isEditing = false;
                                    _profileFuture = _loadProfile();
                                  });
                                },
                          onSave: _isSaving ? null : _save,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    TextInputType? keyboardType,
    bool locked = false,
  }) {
    final canEdit = _isEditing && !locked;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        enabled: true,
        readOnly: !canEdit,
        enableInteractiveSelection: canEdit,
        keyboardType: keyboardType,
        textAlign: TextAlign.right,
        textAlignVertical: TextAlignVertical.center,
        style: const TextStyle(
          color: _ink,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          height: 1.25,
        ),
        decoration: InputDecoration(
          labelText: label,
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          floatingLabelAlignment: FloatingLabelAlignment.start,
          alignLabelWithHint: false,
          constraints: const BoxConstraints(minHeight: 72),
          contentPadding: EdgeInsetsDirectional.fromSTEB(
            locked ? 18 : 22,
            22,
            22,
            16,
          ),
          filled: true,
          fillColor: canEdit ? Colors.white : const Color(0xFFEAF1F8),
          labelStyle: const TextStyle(
            color: Color(0xFF8A98A8),
            fontSize: 15,
            fontWeight: FontWeight.w700,
            height: 1.1,
          ),
          floatingLabelStyle: const TextStyle(
            color: Color(0xFF7A8795),
            fontSize: 14,
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(
              color: canEdit ? const Color(0xFFD7E5F2) : Colors.transparent,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: _royalBlue, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFE53935)),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFE53935), width: 1.5),
          ),
          suffixIcon: locked
              ? const Icon(Icons.lock_outline_rounded, color: Color(0xFF7A8795))
              : null,
          suffixIconConstraints: const BoxConstraints(
            minWidth: 54,
            minHeight: 54,
          ),
        ),
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return 'هذا الحقل مطلوب';
          }
          return null;
        },
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      await _service.updateProfile(
        uid: widget.session.uid,
        role: widget.session.role,
        userUpdates: {
          'displayName': _displayName.text.trim(),
          'phone': _phone.text.trim(),
        },
        profileUpdates: {
          'fullName': _displayName.text.trim(),
          'phone': _phone.text.trim(),
          'birthDate': _birthDate.text.trim(),
          'nationality': _nationality.text.trim(),
          'education': _education.text.trim(),
          'workplace': _workplace.text.trim(),
          'sportType': _sportType.text.trim(),
          'federationName': _federationName.text.trim(),
          'clubName': _clubName.text.trim(),
          'contactInfo': {
            'instagram': _instagram.text.trim(),
            'snapchat': _snapchat.text.trim(),
            'tiktok': _tiktok.text.trim(),
            'other': _otherContact.text.trim(),
          },
        },
      );

      if (!mounted) return;
      setState(() {
        _isEditing = false;
        _profileFuture = _loadProfile();
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حفظ التعديلات')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تعذر حفظ التعديلات')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

class _Header extends StatelessWidget {
  final UserProfileData data;
  final bool isEditing;

  const _Header({required this.data, required this.isEditing});

  @override
  Widget build(BuildContext context) {
    final displayName =
        data.userData['displayName']?.toString() ??
        data.profileData['fullName']?.toString() ??
        'مستخدم';
    final status = data.userData['status']?.toString() ?? 'pending';
    final role = data.role;
    final sportType = data.profileData['sportType']?.toString() ?? '';
    final clubName = data.profileData['clubName']?.toString() ?? '';
    final initial = displayName.trim().isEmpty ? 'B' : displayName.trim()[0];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [_deepBlue, _royalBlue],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: _deepBlue.withValues(alpha: 0.18),
            blurRadius: 32,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.28),
                    width: 1.2,
                  ),
                ),
                child: Center(
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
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
                      displayName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _ProfileChip(
                          icon: Icons.verified_user_rounded,
                          label: _statusLabel(status),
                        ),
                        _ProfileChip(
                          icon: _roleIcon(role),
                          label: _roleLabel(role),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _HeroMetric(
                    label: 'الرياضة',
                    value: sportType.isEmpty ? '-' : sportType,
                  ),
                ),
                Container(
                  height: 34,
                  width: 1,
                  color: Colors.white.withValues(alpha: 0.22),
                ),
                Expanded(
                  child: _HeroMetric(
                    label: 'النادي',
                    value: clubName.isEmpty ? '-' : clubName,
                  ),
                ),
              ],
            ),
          ),
          if (isEditing) ...[
            const SizedBox(height: 12),
            const Row(
              children: [
                Icon(Icons.edit_note_rounded, color: Colors.white, size: 18),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'أنت الآن في وضع التعديل. الرقم المدني والجنس مقفلين.',
                    style: TextStyle(
                      color: Color(0xEFFFFFFF),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  IconData _roleIcon(String role) {
    return switch (role) {
      'coach' => Icons.sports_rounded,
      'referee' => Icons.rule_rounded,
      'club_admin' => Icons.manage_accounts_rounded,
      _ => Icons.sports_soccer_rounded,
    };
  }

  String _roleLabel(String role) {
    return switch (role) {
      'coach' => 'مدرب',
      'referee' => 'حكم',
      'club_admin' => 'إداري',
      _ => 'لاعب',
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

class _ProfileChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ProfileChip({required this.icon, required this.label});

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
          Icon(icon, size: 15, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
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

class _HeroMetric extends StatelessWidget {
  final String label;
  final String value;

  const _HeroMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xCCEAF7FF),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _SaveBar extends StatelessWidget {
  final bool isSaving;
  final VoidCallback? onSave;
  final VoidCallback? onCancel;

  const _SaveBar({
    required this.isSaving,
    required this.onSave,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5EDF6)),
        boxShadow: [
          BoxShadow(
            color: _deepBlue.withValues(alpha: 0.18),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onCancel,
              style: OutlinedButton.styleFrom(
                foregroundColor: _deepBlue,
                side: const BorderSide(color: Color(0xFFD6E4F2)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.close_rounded),
              label: const Text('إلغاء'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              onPressed: onSave,
              style: FilledButton.styleFrom(
                backgroundColor: _royalBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_rounded),
              label: Text(isSaving ? 'جاري الحفظ...' : 'حفظ'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _Section({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5EDF6)),
        boxShadow: [
          BoxShadow(
            color: _deepBlue.withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _royalBlue.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: _royalBlue, size: 22),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: _ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}
