import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../services/auth_routing_service.dart';
import '../services/club_content_service.dart';
import '../services/federation_content_service.dart';
import '../widgets/app_navigation_drawer.dart';
import '../widgets/board_members_editor.dart';
import '../widgets/organization_tables_editor.dart';
import '../widgets/message_sender_card.dart';
import '../widgets/sign_out_confirmation.dart';
import 'clubs/club_data.dart';
import 'home_page.dart';
import 'sports_archive_entry_page.dart';

class ClubDashboardPage extends StatefulWidget {
  final String clubId;
  final UserRoleSession? session;

  const ClubDashboardPage({super.key, required this.clubId, this.session});

  @override
  State<ClubDashboardPage> createState() => _ClubDashboardPageState();
}

class _ClubDashboardPageState extends State<ClubDashboardPage> {
  final _service = ClubContentService();
  final _description = TextEditingController();
  final _website = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _fax = TextEditingController();
  final _address = TextEditingController();
  final Map<String, TextEditingController> _socialControllers = {
    for (final key in federationSocialLabels.keys) key: TextEditingController(),
  };
  final Map<String, bool> _socialEnabled = {
    for (final key in federationSocialLabels.keys) key: false,
  };

  late final Club _club;
  List<FederationGalleryImage> _galleryImages = [];
  String? _membershipImageUrl;
  bool _loading = true;
  bool _saving = false;
  bool _uploadingMembership = false;
  bool _uploadingGallery = false;

  @override
  void initState() {
    super.initState();
    _club = _clubById(widget.clubId);
    _loadContent();
  }

  @override
  void dispose() {
    _description.dispose();
    _website.dispose();
    _email.dispose();
    _phone.dispose();
    _fax.dispose();
    _address.dispose();
    for (final controller in _socialControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppHeaderButton(),
          title: Text('داشبورد ${_club.title}'),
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
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _DashboardHeader(club: _club),
                  const SizedBox(height: 14),
                  _SectionCard(
                    title: 'أرشفة الرياضة',
                    icon: Icons.archive_rounded,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'ابدأ بإدخال بيانات الرياضة من نتيجة، خبر، صورة، أو فيديو. حالياً تم تجهيز نموذج النتيجة الأساسي.',
                          style: TextStyle(height: 1.6),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SportsArchiveEntryPage(
                                  ownerId: _club.id,
                                  ownerName: _club.title,
                                  ownerType: 'النادي',
                                  sportName: 'رياضة النادي',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add_chart_rounded),
                          label: const Text('إدخال بيانات جديدة'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SectionCard(
                    title: 'إرسال رسالة',
                    icon: Icons.mark_email_unread_rounded,
                    child: const MessageSenderCard(),
                  ),
                  _SectionCard(
                    title: 'نبذة عن النادي',
                    icon: Icons.info_outline_rounded,
                    child: TextField(
                      controller: _description,
                      minLines: 5,
                      maxLines: 9,
                      decoration: const InputDecoration(
                        hintText: 'اكتب نبذة النادي التي تظهر في الصفحة العامة',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  _SectionCard(
                    title: 'عضو في',
                    icon: Icons.verified_rounded,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_membershipImageUrl != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4F8FB),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Image.network(
                              _membershipImageUrl!,
                              height: 90,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        OutlinedButton.icon(
                          onPressed: _uploadingMembership
                              ? null
                              : _pickMembershipImage,
                          icon: _uploadingMembership
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.upload_rounded),
                          label: Text(
                            _uploadingMembership
                                ? 'جاري رفع الصورة...'
                                : 'رفع صورة عضو في',
                          ),
                        ),
                      ],
                    ),
                  ),
                  _SectionCard(
                    title: 'معرض الصور',
                    icon: Icons.photo_library_rounded,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _uploadingGallery
                              ? null
                              : _addGalleryImage,
                          icon: _uploadingGallery
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.add_photo_alternate_rounded),
                          label: Text(
                            _uploadingGallery
                                ? 'جاري رفع الصورة...'
                                : 'إضافة صورة للمعرض',
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (_galleryImages.isEmpty)
                          const Text(
                            'لا توجد صور مرفوعة بعد.',
                            textAlign: TextAlign.center,
                          )
                        else
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (
                                var index = 0;
                                index < _galleryImages.length;
                                index++
                              )
                                _GalleryPreview(
                                  image: _galleryImages[index],
                                  onRemove: () {
                                    setState(() {
                                      _galleryImages.removeAt(index);
                                    });
                                  },
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  _SectionCard(
                    title: 'مجلس الإدارة',
                    icon: Icons.groups_3_rounded,
                    child: BoardMembersEditor(
                      ownerType: 'club',
                      ownerId: _club.id,
                    ),
                  ),
                  _SectionCard(
                    title: 'الإنجازات',
                    icon: Icons.emoji_events_rounded,
                    child: OrganizationAchievementsEditor(
                      ownerType: 'club',
                      ownerId: _club.id,
                    ),
                  ),
                  _SectionCard(
                    title: 'القوانين والشعارات',
                    icon: Icons.article_rounded,
                    child: OrganizationDocumentsEditor(
                      ownerType: 'club',
                      ownerId: _club.id,
                    ),
                  ),
                  _SectionCard(
                    title: 'بيانات التواصل',
                    icon: Icons.call_rounded,
                    child: Column(
                      children: [
                        _textField(_website, 'الموقع الإلكتروني'),
                        _textField(_email, 'البريد الإلكتروني'),
                        _textField(_phone, 'رقم الهاتف'),
                        _textField(_fax, 'الفاكس'),
                        _textField(_address, 'العنوان'),
                      ],
                    ),
                  ),
                  _SectionCard(
                    title: 'حسابات التواصل الاجتماعي',
                    icon: Icons.share_rounded,
                    child: Column(
                      children: [
                        for (final entry in federationSocialLabels.entries)
                          _SocialEditorRow(
                            label: entry.value,
                            enabled: _socialEnabled[entry.key] ?? false,
                            controller: _socialControllers[entry.key]!,
                            onChanged: (value) {
                              setState(() {
                                _socialEnabled[entry.key] = value;
                              });
                            },
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_rounded),
                    label: Text(_saving ? 'جاري الحفظ...' : 'حفظ التعديلات'),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _textField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Future<void> _loadContent() async {
    try {
      final content = await _service.getContent(
        clubId: _club.id,
        fallbackTitle: _club.title,
      );
      _description.text = content.description;
      _membershipImageUrl = content.membershipImageUrl;
      _galleryImages = [...content.galleryImages];
      _website.text = content.contact.website;
      _email.text = content.contact.email;
      _phone.text = content.contact.phone;
      _fax.text = content.contact.fax;
      _address.text = content.contact.address;

      for (final entry in content.socials.entries) {
        _socialEnabled[entry.key] = entry.value.enabled;
        _socialControllers[entry.key]?.text = entry.value.url;
      }
    } catch (_) {
      _showMessage('تعذر تحميل بيانات النادي');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickMembershipImage() async {
    setState(() => _uploadingMembership = true);
    try {
      final file = await _pickImage();
      if (file == null) return;

      final url = await _service.uploadImage(
        clubId: _club.id,
        folder: 'membership',
        file: file,
      );
      setState(() => _membershipImageUrl = url);
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _uploadingMembership = false);
    }
  }

  Future<void> _addGalleryImage() async {
    setState(() => _uploadingGallery = true);
    try {
      final file = await _pickImage();
      if (file == null) return;

      final url = await _service.uploadImage(
        clubId: _club.id,
        folder: 'gallery',
        file: file,
      );
      setState(() {
        _galleryImages.add(FederationGalleryImage(url: url));
      });
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _uploadingGallery = false);
    }
  }

  Future<PlatformFile?> _pickImage() async {
    final result = await FilePicker.pickFiles(
      type: FileType.image,
      withData: true,
    );
    return result?.files.single;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await _service.saveContent(
        clubId: _club.id,
        description: _description.text,
        membershipImageUrl: _membershipImageUrl,
        galleryImages: _galleryImages,
        contact: FederationContactInfo(
          website: _website.text,
          email: _email.text,
          phone: _phone.text,
          fax: _fax.text,
          address: _address.text,
        ),
        socials: {
          for (final key in federationSocialLabels.keys)
            key: FederationSocialLink(
              enabled: _socialEnabled[key] ?? false,
              url: _socialControllers[key]?.text ?? '',
            ),
        },
      );
      _showMessage('تم حفظ التعديلات');
    } catch (_) {
      _showMessage('تعذر حفظ التعديلات. حاول مرة أخرى.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _DashboardHeader extends StatelessWidget {
  final Club club;

  const _DashboardHeader({required this.club});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF064C86), Color(0xFF0C75BC)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            height: 58,
            width: 58,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: club.hasLogo
                ? Image.asset(club.logoAsset, fit: BoxFit.contain)
                : const Icon(
                    Icons.shield_rounded,
                    color: Color(0xFF0C75BC),
                    size: 32,
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  club.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'أي تعديل تحفظه هنا يظهر مباشرة في صفحة النادي العامة.',
                  style: TextStyle(color: Colors.white70, height: 1.5),
                ),
              ],
            ),
          ),
        ],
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF0C75BC)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF064C86),
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _GalleryPreview extends StatelessWidget {
  final FederationGalleryImage image;
  final VoidCallback onRemove;

  const _GalleryPreview({required this.image, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 132,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              image.url,
              height: 86,
              width: 132,
              fit: BoxFit.cover,
            ),
          ),
          TextButton.icon(
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            label: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}

class _SocialEditorRow extends StatelessWidget {
  final String label;
  final bool enabled;
  final TextEditingController controller;
  final ValueChanged<bool> onChanged;

  const _SocialEditorRow({
    required this.label,
    required this.enabled,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Switch(value: enabled, onChanged: onChanged),
          SizedBox(width: 92, child: Text(label)),
          Expanded(
            child: TextField(
              controller: controller,
              enabled: enabled,
              decoration: const InputDecoration(
                labelText: 'رابط الحساب',
                border: OutlineInputBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Club _clubById(String id) {
  return clubById(id);
}
