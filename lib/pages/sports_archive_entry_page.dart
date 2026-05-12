import 'package:flutter/material.dart';

import '../widgets/app_navigation_drawer.dart';

const _brandBlue = Color(0xFF0C75BC);
const _deepBlue = Color(0xFF064C86);
const _pageBackground = Color(0xFFF4F8FB);

enum ArchiveEntryType {
  result('نتيجة', Icons.scoreboard_rounded),
  news('خبر', Icons.newspaper_rounded),
  photo('صورة', Icons.photo_camera_rounded),
  video('فيديو', Icons.videocam_rounded);

  final String label;
  final IconData icon;

  const ArchiveEntryType(this.label, this.icon);
}

class SportsArchiveEntryPage extends StatefulWidget {
  final String ownerId;
  final String ownerName;
  final String ownerType;
  final String sportName;

  const SportsArchiveEntryPage({
    super.key,
    required this.ownerId,
    required this.ownerName,
    required this.ownerType,
    required this.sportName,
  });

  @override
  State<SportsArchiveEntryPage> createState() => _SportsArchiveEntryPageState();
}

class _SportsArchiveEntryPageState extends State<SportsArchiveEntryPage> {
  final _formKey = GlobalKey<FormState>();
  final _date = TextEditingController();
  final _year = TextEditingController();
  final _location = TextEditingController();
  final _championship = TextEditingController();
  final _customStage = TextEditingController();

  ArchiveEntryType _entryType = ArchiveEntryType.result;
  String _stage = 'ودية';
  bool _useCustomStage = false;
  String? _competitionType;

  static const _stages = [
    'ودية',
    'دوري',
    'تصفيات',
    'ربع نهائي',
    'نصف نهائي',
    'نهائي',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _date.text = _formatDate(now);
    _year.text = now.year.toString();
  }

  @override
  void dispose() {
    _date.dispose();
    _year.dispose();
    _location.dispose();
    _championship.dispose();
    _customStage.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        backgroundColor: _pageBackground,
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text('أرشفة ${widget.sportName}'),
          centerTitle: true,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _HeaderCard(
              ownerName: widget.ownerName,
              ownerType: widget.ownerType,
              sportName: widget.sportName,
            ),
            const SizedBox(height: 14),
            _SectionCard(
              title: 'نوع الإدخال',
              icon: Icons.dashboard_customize_rounded,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 700;
                  return GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: isWide ? 4 : 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: isWide ? 2.15 : 1.55,
                    children: [
                      for (final type in ArchiveEntryType.values)
                        _EntryTypeTile(
                          type: type,
                          selected: _entryType == type,
                          onTap: () => setState(() => _entryType = type),
                        ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: _entryType == ArchiveEntryType.result
                  ? _ResultBaseForm(
                      key: const ValueKey('result-form'),
                      formKey: _formKey,
                      date: _date,
                      year: _year,
                      location: _location,
                      championship: _championship,
                      customStage: _customStage,
                      stages: _stages,
                      selectedStage: _stage,
                      useCustomStage: _useCustomStage,
                      competitionType: _competitionType,
                      onStageChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _stage = value;
                          _useCustomStage = false;
                          _customStage.clear();
                        });
                      },
                      onCustomStageChanged: (value) {
                        setState(() {
                          _useCustomStage = value.trim().isNotEmpty;
                        });
                      },
                      onCompetitionTypeChanged: (value) {
                        setState(() => _competitionType = value);
                      },
                      onPickDate: _pickDate,
                      onNext: _next,
                    )
                  : _ComingSoonPanel(
                      key: ValueKey(_entryType.name),
                      type: _entryType,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year + 10),
      locale: const Locale('ar'),
    );
    if (picked == null) return;
    setState(() {
      _date.text = _formatDate(picked);
      _year.text = picked.year.toString();
    });
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;
    final stage = _useCustomStage ? _customStage.text.trim() : _stage;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم تجهيز البيانات الأساسية للمرحلة: $stage. سنكمل تفاصيل الرياضة لاحقاً.',
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year}';
  }
}

class _HeaderCard extends StatelessWidget {
  final String ownerName;
  final String ownerType;
  final String sportName;

  const _HeaderCard({
    required this.ownerName,
    required this.ownerType,
    required this.sportName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [_deepBlue, _brandBlue]),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.archive_rounded, color: _brandBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'نظام أرشفة $sportName',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$ownerType: $ownerName',
                  style: const TextStyle(color: Colors.white70, height: 1.5),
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
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: _brandBlue),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: _deepBlue,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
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

class _EntryTypeTile extends StatelessWidget {
  final ArchiveEntryType type;
  final bool selected;
  final VoidCallback onTap;

  const _EntryTypeTile({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFEAF5FC) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? _brandBlue : const Color(0xFFD9E8F2),
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(type.icon, color: selected ? _brandBlue : Colors.grey),
              const SizedBox(height: 8),
              Text(
                type.label,
                style: TextStyle(
                  color: selected ? _deepBlue : const Color(0xFF526675),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultBaseForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController date;
  final TextEditingController year;
  final TextEditingController location;
  final TextEditingController championship;
  final TextEditingController customStage;
  final List<String> stages;
  final String selectedStage;
  final bool useCustomStage;
  final String? competitionType;
  final ValueChanged<String?> onStageChanged;
  final ValueChanged<String> onCustomStageChanged;
  final ValueChanged<String?> onCompetitionTypeChanged;
  final VoidCallback onPickDate;
  final VoidCallback onNext;

  const _ResultBaseForm({
    super.key,
    required this.formKey,
    required this.date,
    required this.year,
    required this.location,
    required this.championship,
    required this.customStage,
    required this.stages,
    required this.selectedStage,
    required this.useCustomStage,
    required this.competitionType,
    required this.onStageChanged,
    required this.onCustomStageChanged,
    required this.onCompetitionTypeChanged,
    required this.onPickDate,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'البيانات الأساسية للنتيجة',
      icon: Icons.scoreboard_rounded,
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 680;
                final children = [
                  _LabeledField(
                    label: 'التاريخ',
                    child: TextFormField(
                      controller: date,
                      readOnly: true,
                      onTap: onPickDate,
                      decoration: const InputDecoration(
                        hintText: '08/05/2026',
                        suffixIcon: Icon(Icons.calendar_month_rounded),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'اختر التاريخ';
                        }
                        return null;
                      },
                    ),
                  ),
                  _LabeledField(
                    label: 'السنة',
                    child: TextFormField(
                      controller: year,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: '2026',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'أدخل السنة';
                        }
                        return null;
                      },
                    ),
                  ),
                  _LabeledField(
                    label: 'المرحلة',
                    child: _StageSelector(
                      stages: stages,
                      selectedStage: selectedStage,
                      useCustomStage: useCustomStage,
                      customStage: customStage,
                      onStageChanged: onStageChanged,
                      onCustomStageChanged: onCustomStageChanged,
                    ),
                  ),
                  _LabeledField(
                    label: 'الموقع / الملعب',
                    child: TextFormField(
                      controller: location,
                      decoration: const InputDecoration(
                        hintText: 'اختياري',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ];

                if (!isWide) {
                  return Column(
                    children: [
                      for (final child in children)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: child,
                        ),
                    ],
                  );
                }

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: children[0]),
                        const SizedBox(width: 12),
                        Expanded(child: children[1]),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: children[2]),
                        const SizedBox(width: 12),
                        Expanded(child: children[3]),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 14),
            const Text(
              'نوع البطولة',
              style: TextStyle(
                color: Color(0xFF526675),
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _CompetitionChoice(
                  label: 'محلي',
                  icon: Icons.location_city_rounded,
                  selected: competitionType == 'محلي',
                  onTap: () => onCompetitionTypeChanged('محلي'),
                ),
                _CompetitionChoice(
                  label: 'قاري',
                  icon: Icons.public_rounded,
                  selected: competitionType == 'قاري',
                  onTap: () => onCompetitionTypeChanged('قاري'),
                ),
                _CompetitionChoice(
                  label: 'عالمي',
                  icon: Icons.language_rounded,
                  selected: competitionType == 'عالمي',
                  onTap: () => onCompetitionTypeChanged('عالمي'),
                ),
              ],
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: competitionType == null
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _LabeledField(
                        label: 'البطولة / الفعالية',
                        child: TextFormField(
                          controller: championship,
                          decoration: const InputDecoration(
                            hintText: 'اسم البطولة',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 18),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                onPressed: onNext,
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('التالي'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final Widget child;

  const _LabeledField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF526675),
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _StageSelector extends StatelessWidget {
  final List<String> stages;
  final String selectedStage;
  final bool useCustomStage;
  final TextEditingController customStage;
  final ValueChanged<String?> onStageChanged;
  final ValueChanged<String> onCustomStageChanged;

  const _StageSelector({
    required this.stages,
    required this.selectedStage,
    required this.useCustomStage,
    required this.customStage,
    required this.onStageChanged,
    required this.onCustomStageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DropdownButtonFormField<String>(
          initialValue: useCustomStage ? null : selectedStage,
          decoration: const InputDecoration(
            hintText: 'اختر المرحلة',
            border: OutlineInputBorder(),
          ),
          items: [
            for (final stage in stages)
              DropdownMenuItem(value: stage, child: Text(stage)),
          ],
          onChanged: onStageChanged,
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: customStage,
          onChanged: onCustomStageChanged,
          decoration: InputDecoration(
            hintText: 'أو اكتب المرحلة يدوياً',
            border: const OutlineInputBorder(),
            suffixIcon: useCustomStage
                ? IconButton(
                    tooltip: 'مسح الإدخال اليدوي',
                    onPressed: () {
                      customStage.clear();
                      onCustomStageChanged('');
                    },
                    icon: const Icon(Icons.close_rounded),
                  )
                : null,
          ),
          validator: (_) {
            if (useCustomStage && customStage.text.trim().isEmpty) {
              return 'اكتب المرحلة أو اختر من القائمة';
            }
            return null;
          },
        ),
      ],
    );
  }
}

class _CompetitionChoice extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _CompetitionChoice({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 148,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: selected ? _brandBlue : const Color(0xFF526675),
          backgroundColor: selected ? const Color(0xFFEAF5FC) : Colors.white,
          side: BorderSide(
            color: selected ? _brandBlue : const Color(0xFFD9E8F2),
            width: selected ? 1.6 : 1,
          ),
          padding: const EdgeInsets.symmetric(vertical: 13),
        ),
      ),
    );
  }
}

class _ComingSoonPanel extends StatelessWidget {
  final ArchiveEntryType type;

  const _ComingSoonPanel({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: type.label,
      icon: type.icon,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FBFE),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFD9E8F2)),
        ),
        child: Text(
          'سنكمل نظام إدخال ${type.label} في الخطوة القادمة.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: _deepBlue, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
