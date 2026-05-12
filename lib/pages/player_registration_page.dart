import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/player_registration_data.dart';
import '../models/registration_file.dart';
import '../services/registration_service.dart';
import '../widgets/app_navigation_drawer.dart';
import 'clubs/club_data.dart';
import 'clubs/federation_club_links.dart';
import 'federations/federation_data.dart';

class PlayerRegistrationPage extends StatefulWidget {
  final String role;

  const PlayerRegistrationPage({super.key, this.role = 'player'});

  @override
  State<PlayerRegistrationPage> createState() => _PlayerRegistrationPageState();
}

class _PlayerRegistrationPageState extends State<PlayerRegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _service = RegistrationService();
  final _draftStorage = const FlutterSecureStorage();

  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _fullName = TextEditingController();
  final _civilId = TextEditingController();
  final _phone = TextEditingController();
  final _birthDate = TextEditingController();
  final _ageGroup = TextEditingController();
  final _nationality = TextEditingController();
  final _workplace = TextEditingController();
  final _instagram = TextEditingController();
  final _snapchat = TextEditingController();
  final _tiktok = TextEditingController();
  final _x = TextEditingController();
  final _otherContact = TextEditingController();
  final _sportType = TextEditingController();
  final _sportJob = TextEditingController();
  final _sportsNotes = TextEditingController();
  final _roleExperience = TextEditingController();
  final _trainingExperience = TextEditingController();
  final _trainedPlayers = TextEditingController();
  final _criminalRecordDetails = TextEditingController();
  final _bloodType = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _allergyDetails = TextEditingController();
  final _chronicDiseaseDetails = TextEditingController();
  final _surgeryDetails = TextEditingController();
  final _injuryName = TextEditingController();
  final _injuryDate = TextEditingController();
  final _reportDate = TextEditingController();
  final _dopingPenaltyDetails = TextEditingController();
  final _passportNumber = TextEditingController();
  final _passportExpiry = TextEditingController();
  final _visaNumber = TextEditingController();
  final _visaExpiry = TextEditingController();
  final _policyNumber = TextEditingController();
  final _policyExpiry = TextEditingController();
  final _travelInsuranceNumber = TextEditingController();
  final _travelInsuranceExpiry = TextEditingController();

  final _experienceRows = <_ExperienceRow>[_ExperienceRow()];
  final _certificateRows = <_NamedFileRow>[_NamedFileRow()];
  final _medicalReportRows = <_NamedFileRow>[];
  final _achievementRows = <_AchievementRow>[_AchievementRow()];

  String _gender = 'ذكر';
  String? _education;
  String? _selectedFederation;
  String? _selectedClub;
  String? _weightUnit = 'كجم';
  DateTime? _birthDateValue;
  bool _hasCriminalRecord = false;
  bool _hasAllergy = false;
  bool _hasChronicDisease = false;
  bool _hadSurgery = false;
  bool _hadInjury = false;
  bool _hadDopingPenalty = false;
  bool _declarationAccepted = false;
  bool _isSubmitting = false;
  bool _isRestoringDraft = false;
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;
  int _currentStep = 0;
  Timer? _draftSaveDebounce;

  RegistrationFile? _profilePhoto;
  RegistrationFile? _passportFile;
  RegistrationFile? _visaFile;
  RegistrationFile? _policyFile;
  RegistrationFile? _travelInsuranceFile;
  RegistrationFile? _guardianApprovalFile;
  RegistrationFile? _surgeryReportFile;
  RegistrationFile? _injuryReportFile;
  RegistrationFile? _testsFile;

  bool get _isPlayer => widget.role == 'player';
  bool get _isCoach => widget.role == 'coach';
  bool get _isReferee => widget.role == 'referee';
  bool get _isClubAdmin => widget.role == 'club_admin';
  bool get _isMinor =>
      _birthDateValue != null && _calculateAge(_birthDateValue!) < 18;
  bool get _showTravelDetails => _passportNumber.text.trim().isNotEmpty;
  bool get _showVisaDetails => _visaNumber.text.trim().isNotEmpty;
  bool get _showPolicyDetails => _policyNumber.text.trim().isNotEmpty;
  bool get _showTravelInsuranceDetails =>
      _travelInsuranceNumber.text.trim().isNotEmpty;
  String get _draftKey => 'registration_draft_${widget.role}';
  List<Club> get _clubOptionsForSelectedFederation =>
      clubsForFederationTitle(_selectedFederation);

  String? get _validSelectedClub {
    final clubTitles = _clubOptionsForSelectedFederation
        .map((club) => club.title)
        .toList();
    return clubTitles.contains(_selectedClub) ? _selectedClub : null;
  }

  @override
  void initState() {
    super.initState();
    _wireDraftListeners();
    _wireRowListeners();
    _passportNumber.addListener(_refresh);
    _visaNumber.addListener(_refresh);
    _policyNumber.addListener(_refresh);
    _travelInsuranceNumber.addListener(_refresh);
    _restoreDraft();
  }

  @override
  void dispose() {
    _draftSaveDebounce?.cancel();
    _passportNumber.removeListener(_refresh);
    _visaNumber.removeListener(_refresh);
    _policyNumber.removeListener(_refresh);
    _travelInsuranceNumber.removeListener(_refresh);
    for (final controller in [
      _email,
      _password,
      _confirmPassword,
      _fullName,
      _civilId,
      _phone,
      _birthDate,
      _ageGroup,
      _nationality,
      _workplace,
      _instagram,
      _snapchat,
      _tiktok,
      _x,
      _otherContact,
      _sportType,
      _sportJob,
      _sportsNotes,
      _roleExperience,
      _trainingExperience,
      _trainedPlayers,
      _criminalRecordDetails,
      _bloodType,
      _height,
      _weight,
      _allergyDetails,
      _chronicDiseaseDetails,
      _surgeryDetails,
      _injuryName,
      _injuryDate,
      _reportDate,
      _dopingPenaltyDetails,
      _passportNumber,
      _passportExpiry,
      _visaNumber,
      _visaExpiry,
      _policyNumber,
      _policyExpiry,
      _travelInsuranceNumber,
      _travelInsuranceExpiry,
    ]) {
      controller.dispose();
    }
    for (final row in _experienceRows) {
      row.dispose();
    }
    for (final row in _certificateRows) {
      row.dispose();
    }
    for (final row in _medicalReportRows) {
      row.dispose();
    }
    for (final row in _achievementRows) {
      row.dispose();
    }
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _wireDraftListeners() {
    for (final controller in [
      _email,
      _password,
      _confirmPassword,
      _fullName,
      _civilId,
      _phone,
      _birthDate,
      _ageGroup,
      _nationality,
      _workplace,
      _instagram,
      _snapchat,
      _tiktok,
      _x,
      _otherContact,
      _sportType,
      _sportJob,
      _sportsNotes,
      _roleExperience,
      _trainingExperience,
      _trainedPlayers,
      _criminalRecordDetails,
      _bloodType,
      _height,
      _weight,
      _allergyDetails,
      _chronicDiseaseDetails,
      _surgeryDetails,
      _injuryName,
      _injuryDate,
      _reportDate,
      _dopingPenaltyDetails,
      _passportNumber,
      _passportExpiry,
      _visaNumber,
      _visaExpiry,
      _policyNumber,
      _policyExpiry,
      _travelInsuranceNumber,
      _travelInsuranceExpiry,
    ]) {
      controller.addListener(_scheduleDraftSave);
    }
  }

  void _wireRowListeners() {
    for (final row in _experienceRows) {
      row.sportName.addListener(_scheduleDraftSave);
    }
    for (final row in _certificateRows) {
      row.title.addListener(_scheduleDraftSave);
    }
    for (final row in _medicalReportRows) {
      row.title.addListener(_scheduleDraftSave);
    }
    for (final row in _achievementRows) {
      row.championshipName.addListener(_scheduleDraftSave);
    }
  }

  void _scheduleDraftSave() {
    if (_isRestoringDraft) return;
    _draftSaveDebounce?.cancel();
    _draftSaveDebounce = Timer(const Duration(milliseconds: 450), () {
      _saveDraft();
    });
  }

  Future<void> _saveDraft() async {
    if (_isRestoringDraft) return;
    await _draftStorage.write(key: _draftKey, value: jsonEncode(_draftMap()));
  }

  Future<void> _restoreDraft() async {
    final rawDraft = await _draftStorage.read(key: _draftKey);
    if (rawDraft == null || rawDraft.isEmpty) return;

    try {
      final draft = (jsonDecode(rawDraft) as Map).cast<String, dynamic>();
      _isRestoringDraft = true;
      _restoreTextControllers(
        (draft['fields'] as Map?)?.cast<String, dynamic>() ?? {},
      );

      final draftGender = _draftString(draft['gender']);
      if (draftGender == 'ذكر' || draftGender == 'أنثى') {
        _gender = draftGender!;
      }
      _education = _draftString(draft['education']);
      _selectedFederation = _draftString(draft['selectedFederation']);
      _selectedClub = _draftString(draft['selectedClub']);
      _selectedClub = _validSelectedClub;
      _weightUnit = _draftString(draft['weightUnit']) ?? _weightUnit;
      _hasCriminalRecord = draft['hasCriminalRecord'] == true;
      _hasAllergy = draft['hasAllergy'] == true;
      _hasChronicDisease = draft['hasChronicDisease'] == true;
      _hadSurgery = draft['hadSurgery'] == true;
      _hadInjury = draft['hadInjury'] == true;
      _hadDopingPenalty = draft['hadDopingPenalty'] == true;
      _declarationAccepted = draft['declarationAccepted'] == true;
      _currentStep = _safeStep(draft['currentStep']);
      _birthDateValue = DateTime.tryParse(_birthDate.text.trim());

      _restoreExperienceRows(draft['experienceRows']);
      _restoreCertificateRows(draft['certificateRows']);
      _restoreMedicalReportRows(draft['medicalReportRows']);
      _restoreAchievementRows(draft['achievementRows']);
    } catch (_) {
      await _draftStorage.delete(key: _draftKey);
    } finally {
      _isRestoringDraft = false;
      if (mounted) setState(() {});
    }
  }

  void _restoreTextControllers(Map<String, dynamic> fields) {
    final controllers = <String, TextEditingController>{
      'email': _email,
      'password': _password,
      'confirmPassword': _confirmPassword,
      'fullName': _fullName,
      'civilId': _civilId,
      'phone': _phone,
      'birthDate': _birthDate,
      'ageGroup': _ageGroup,
      'nationality': _nationality,
      'workplace': _workplace,
      'instagram': _instagram,
      'snapchat': _snapchat,
      'tiktok': _tiktok,
      'x': _x,
      'otherContact': _otherContact,
      'sportType': _sportType,
      'sportJob': _sportJob,
      'sportsNotes': _sportsNotes,
      'roleExperience': _roleExperience,
      'trainingExperience': _trainingExperience,
      'trainedPlayers': _trainedPlayers,
      'criminalRecordDetails': _criminalRecordDetails,
      'bloodType': _bloodType,
      'height': _height,
      'weight': _weight,
      'allergyDetails': _allergyDetails,
      'chronicDiseaseDetails': _chronicDiseaseDetails,
      'surgeryDetails': _surgeryDetails,
      'injuryName': _injuryName,
      'injuryDate': _injuryDate,
      'reportDate': _reportDate,
      'dopingPenaltyDetails': _dopingPenaltyDetails,
      'passportNumber': _passportNumber,
      'passportExpiry': _passportExpiry,
      'visaNumber': _visaNumber,
      'visaExpiry': _visaExpiry,
      'policyNumber': _policyNumber,
      'policyExpiry': _policyExpiry,
      'travelInsuranceNumber': _travelInsuranceNumber,
      'travelInsuranceExpiry': _travelInsuranceExpiry,
    };

    for (final entry in controllers.entries) {
      entry.value.text = fields[entry.key]?.toString() ?? '';
    }
  }

  void _restoreExperienceRows(Object? rows) {
    for (final row in _experienceRows) {
      row.dispose();
    }
    _experienceRows
      ..clear()
      ..addAll(_asList(rows).map(_ExperienceRow.fromDraft));
    if (_experienceRows.isEmpty) _experienceRows.add(_ExperienceRow());
    for (final row in _experienceRows) {
      row.sportName.addListener(_scheduleDraftSave);
    }
  }

  void _restoreCertificateRows(Object? rows) {
    for (final row in _certificateRows) {
      row.dispose();
    }
    _certificateRows
      ..clear()
      ..addAll(_asList(rows).map(_NamedFileRow.fromDraft));
    if (_certificateRows.isEmpty) _certificateRows.add(_NamedFileRow());
    for (final row in _certificateRows) {
      row.title.addListener(_scheduleDraftSave);
    }
  }

  void _restoreMedicalReportRows(Object? rows) {
    for (final row in _medicalReportRows) {
      row.dispose();
    }
    _medicalReportRows
      ..clear()
      ..addAll(_asList(rows).map(_NamedFileRow.fromDraft));
    for (final row in _medicalReportRows) {
      row.title.addListener(_scheduleDraftSave);
    }
  }

  void _restoreAchievementRows(Object? rows) {
    for (final row in _achievementRows) {
      row.dispose();
    }
    _achievementRows
      ..clear()
      ..addAll(_asList(rows).map(_AchievementRow.fromDraft));
    if (_achievementRows.isEmpty) _achievementRows.add(_AchievementRow());
    for (final row in _achievementRows) {
      row.championshipName.addListener(_scheduleDraftSave);
    }
  }

  List<Map<String, dynamic>> _asList(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((item) => item.cast<String, dynamic>())
        .toList();
  }

  String? _draftString(Object? value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) return null;
    return text;
  }

  int _safeStep(Object? value) {
    final parsed = value is int ? value : int.tryParse(value?.toString() ?? '');
    if (parsed == null || parsed < 0) return 0;
    final maxIndex = _registrationSteps.length - 1;
    if (parsed > maxIndex) return maxIndex;
    return parsed;
  }

  Map<String, dynamic> _draftMap() {
    return {
      'fields': {
        'email': _email.text,
        'password': _password.text,
        'confirmPassword': _confirmPassword.text,
        'fullName': _fullName.text,
        'civilId': _civilId.text,
        'phone': _phone.text,
        'birthDate': _birthDate.text,
        'ageGroup': _ageGroup.text,
        'nationality': _nationality.text,
        'workplace': _workplace.text,
        'instagram': _instagram.text,
        'snapchat': _snapchat.text,
        'tiktok': _tiktok.text,
        'x': _x.text,
        'otherContact': _otherContact.text,
        'sportType': _sportType.text,
        'sportJob': _sportJob.text,
        'sportsNotes': _sportsNotes.text,
        'roleExperience': _roleExperience.text,
        'trainingExperience': _trainingExperience.text,
        'trainedPlayers': _trainedPlayers.text,
        'criminalRecordDetails': _criminalRecordDetails.text,
        'bloodType': _bloodType.text,
        'height': _height.text,
        'weight': _weight.text,
        'allergyDetails': _allergyDetails.text,
        'chronicDiseaseDetails': _chronicDiseaseDetails.text,
        'surgeryDetails': _surgeryDetails.text,
        'injuryName': _injuryName.text,
        'injuryDate': _injuryDate.text,
        'reportDate': _reportDate.text,
        'dopingPenaltyDetails': _dopingPenaltyDetails.text,
        'passportNumber': _passportNumber.text,
        'passportExpiry': _passportExpiry.text,
        'visaNumber': _visaNumber.text,
        'visaExpiry': _visaExpiry.text,
        'policyNumber': _policyNumber.text,
        'policyExpiry': _policyExpiry.text,
        'travelInsuranceNumber': _travelInsuranceNumber.text,
        'travelInsuranceExpiry': _travelInsuranceExpiry.text,
      },
      'gender': _gender,
      'education': _education,
      'selectedFederation': _selectedFederation,
      'selectedClub': _validSelectedClub,
      'weightUnit': _weightUnit,
      'hasCriminalRecord': _hasCriminalRecord,
      'hasAllergy': _hasAllergy,
      'hasChronicDisease': _hasChronicDisease,
      'hadSurgery': _hadSurgery,
      'hadInjury': _hadInjury,
      'hadDopingPenalty': _hadDopingPenalty,
      'declarationAccepted': _declarationAccepted,
      'currentStep': _currentStep,
      'experienceRows': _experienceRows.map((row) => row.toDraft()).toList(),
      'certificateRows': _certificateRows.map((row) => row.toDraft()).toList(),
      'medicalReportRows': _medicalReportRows
          .map((row) => row.toDraft())
          .toList(),
      'achievementRows': _achievementRows.map((row) => row.toDraft()).toList(),
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final steps = _registrationSteps;
    final activeStep = _currentStep.clamp(0, steps.length - 1).toInt();
    final isLastStep = activeStep == steps.length - 1;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F8FC),
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text(_pageTitle),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              _StepHeader(
                steps: steps,
                currentStep: activeStep,
                onStepSelected: _goToStep,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    _RegistrationIntroHeader(
                      title: _pageTitle,
                      stepTitle: steps[activeStep].title,
                      currentStep: activeStep,
                      totalSteps: steps.length,
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      switchInCurve: Curves.easeOutQuart,
                      switchOutCurve: Curves.easeInQuart,
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.03),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: Column(
                        key: ValueKey(activeStep),
                        children: steps[activeStep].children,
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: activeStep == 0 ? null : _previousStep,
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text('السابق'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF147DFF),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: _isSubmitting
                              ? null
                              : isLastStep
                              ? _submit
                              : _nextStep,
                          icon: _isSubmitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  isLastStep
                                      ? Icons.fact_check
                                      : Icons.arrow_back,
                                ),
                          label: Text(
                            _isSubmitting
                                ? 'جاري الإرسال...'
                                : isLastStep
                                ? 'مراجعة الطلب'
                                : 'التالي',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<_RegistrationStepData> get _registrationSteps {
    return [
      _RegistrationStepData(
        title: 'الأساسية',
        icon: Icons.badge,
        children: [_loginSection(), _basicSection(), _contactSection()],
      ),
      _RegistrationStepData(
        title: 'الخبرة',
        icon: Icons.sports,
        children: [_sportsSection()],
      ),
      if (_isPlayer)
        _RegistrationStepData(
          title: 'الصحة',
          icon: Icons.health_and_safety,
          children: [_healthSection()],
        ),
      _RegistrationStepData(
        title: 'السفر',
        icon: Icons.flight,
        children: [_travelSection(), _documentsSection(), _declarationTile()],
      ),
    ];
  }

  _FormSection _loginSection() {
    return _FormSection(
      title: 'بيانات الدخول',
      icon: Icons.lock,
      children: [
        _field(
          _email,
          'البريد الإلكتروني',
          required: true,
          keyboardType: TextInputType.emailAddress,
        ),
        _passwordField(
          _password,
          'كلمة المرور',
          visible: _passwordVisible,
          onToggleVisibility: () {
            setState(() => _passwordVisible = !_passwordVisible);
          },
        ),
        _passwordField(
          _confirmPassword,
          'تأكيد كلمة المرور',
          visible: _confirmPasswordVisible,
          onToggleVisibility: () {
            setState(() => _confirmPasswordVisible = !_confirmPasswordVisible);
          },
        ),
      ],
    );
  }

  Widget _declarationTile() {
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      value: _declarationAccepted,
      onChanged: (value) {
        setState(() => _declarationAccepted = value ?? false);
        _scheduleDraftSave();
      },
      title: const Text('أقر بأن جميع البيانات المدخلة صحيحة'),
      controlAffinity: ListTileControlAffinity.leading,
    );
  }

  void _nextStep() {
    if (_currentStep >= _registrationSteps.length - 1) return;
    setState(() => _currentStep++);
    _scheduleDraftSave();
  }

  void _previousStep() {
    if (_currentStep <= 0) return;
    setState(() => _currentStep--);
    _scheduleDraftSave();
  }

  void _goToStep(int step) {
    if (step < 0 || step >= _registrationSteps.length) return;
    setState(() => _currentStep = step);
    _scheduleDraftSave();
  }

  _FormSection _basicSection() {
    return _FormSection(
      title: 'البيانات الأساسية',
      icon: Icons.badge,
      children: [
        _FilePickerTile(
          title: 'الصورة الشخصية',
          subtitle: _profilePhoto?.name ?? 'ترفع هنا وتظهر لاحقاً في البروفايل',
          icon: Icons.account_box,
          onTap: () =>
              _pickInto((file) => _profilePhoto = file, imageOnly: true),
          onClear: _profilePhoto == null
              ? null
              : () => setState(() => _profilePhoto = null),
        ),
        _field(_fullName, 'الاسم', required: true),
        _field(
          _civilId,
          'الرقم المدني',
          required: true,
          keyboardType: TextInputType.number,
          digitsOnly: true,
        ),
        _dateField(
          _birthDate,
          'تاريخ الميلاد',
          onPicked: (date) {
            _birthDateValue = date;
            _ageGroup.text = _ageGroupForAge(_calculateAge(date));
          },
        ),
        _field(_ageGroup, 'الفئة العمرية', readOnly: true),
        _field(_nationality, 'الجنسية'),
        DropdownButtonFormField<String>(
          initialValue: _gender,
          decoration: const InputDecoration(labelText: 'الجنس'),
          items: const [
            DropdownMenuItem(value: 'ذكر', child: Text('ذكر')),
            DropdownMenuItem(value: 'أنثى', child: Text('أنثى')),
          ],
          onChanged: (value) {
            setState(() => _gender = value ?? _gender);
            _scheduleDraftSave();
          },
        ),
      ],
    );
  }

  _FormSection _contactSection() {
    return _FormSection(
      title: 'معلومات التواصل',
      icon: Icons.contact_phone,
      children: [
        _field(
          _phone,
          'الهاتف',
          required: true,
          keyboardType: TextInputType.phone,
        ),
        _dropdownField(
          'المؤهل الدراسي',
          _education,
          const ['ثانوية عامه', 'دبلوم', 'بكالوريوس', 'لا يوجد'],
          (value) {
            setState(() => _education = value);
          },
        ),
        _field(
          _workplace,
          _isPlayer
              ? 'المدرسة / الجامعة / مكان العمل'
              : 'مكان العمل / المسمى الوظيفي',
        ),
        _field(_instagram, 'رابط إنستغرام', keyboardType: TextInputType.url),
        _field(_x, 'رابط إكس', keyboardType: TextInputType.url),
        _field(_snapchat, 'رابط سناب', keyboardType: TextInputType.url),
        _field(_tiktok, 'رابط تيك توك', keyboardType: TextInputType.url),
        _field(_otherContact, 'وسائل تواصل أخرى', maxLines: 2),
      ],
    );
  }

  _FormSection _sportsSection() {
    return _FormSection(
      title: _sportsSectionTitle,
      icon: Icons.sports,
      children: [
        _field(
          _sportType,
          _isPlayer ? 'نوع الرياضة / المركز الحالي' : 'نوع الرياضة',
          required: true,
        ),
        _dropdownField(
          'اسم الاتحاد',
          _selectedFederation,
          federations.map((item) => item.title).toList(),
          (value) {
            setState(() {
              _selectedFederation = value;
              final clubOptions = _clubOptionsForSelectedFederation
                  .map((item) => item.title)
                  .toList();
              if (!clubOptions.contains(_selectedClub)) {
                _selectedClub = null;
              }
            });
          },
        ),
        _dropdownField(
          'اسم النادي',
          _validSelectedClub,
          _clubOptionsForSelectedFederation.map((item) => item.title).toList(),
          (value) {
            setState(() => _selectedClub = value);
          },
        ),
        _field(_sportJob, 'المسمى الوظيفي الرياضي'),
        if (_isPlayer) ...[
          _repeatableExperienceRows(),
          _field(_sportsNotes, 'ملاحظات أخرى للخبرة الرياضية', maxLines: 3),
        ],
        if (_isCoach) ...[
          _field(_roleExperience, 'مختصر عن الخبرة الرياضية', maxLines: 3),
          _field(_trainingExperience, 'مختصر عن الخبرة التدريبية', maxLines: 3),
          _field(_trainedPlayers, 'أبرز اللاعبين تم تدريبهم', maxLines: 3),
        ],
        if (_isReferee)
          _field(_roleExperience, 'الخبرة التحكيمية', maxLines: 3),
        if (_isClubAdmin)
          _field(_roleExperience, 'خبرة إدارية رياضية', maxLines: 3),
        _repeatableCertificateRows(),
        _repeatableAchievementRows(),
        _switchTile(
          'هل سبق وتم إدانتك في جريمة مخلة بالشرف والأمانة؟',
          _hasCriminalRecord,
          (value) => setState(() => _hasCriminalRecord = value),
        ),
        if (_hasCriminalRecord)
          _field(_criminalRecordDetails, 'تفاصيل الإدانة', maxLines: 2),
      ],
    );
  }

  Widget _repeatableExperienceRows() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _subTitle('مختصر عن الخبرة الرياضية'),
        for (var index = 0; index < _experienceRows.length; index++)
          _ExperienceRowWidget(
            row: _experienceRows[index],
            yearOptions: _yearOptions,
            clubOptions: clubs.map((item) => item.title).toList(),
            onChanged: _scheduleDraftSave,
            onRemove: _experienceRows.length == 1
                ? null
                : () => setState(() {
                    _experienceRows.removeAt(index).dispose();
                    _scheduleDraftSave();
                  }),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => setState(() {
              final row = _ExperienceRow()
                ..sportName.addListener(_scheduleDraftSave);
              _experienceRows.add(row);
              _scheduleDraftSave();
            }),
            icon: const Icon(Icons.add),
            label: const Text('إضافة خبرة'),
          ),
        ),
      ],
    );
  }

  Widget _repeatableCertificateRows() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _subTitle('الشهادات الرياضية والمتعلقة بها'),
        for (var index = 0; index < _certificateRows.length; index++)
          _NamedFileRowWidget(
            row: _certificateRows[index],
            label: 'اسم المستند',
            onPick: () =>
                _pickInto((file) => _certificateRows[index].file = file),
            onRemove: _certificateRows.length == 1
                ? null
                : () => setState(() {
                    _certificateRows.removeAt(index).dispose();
                    _scheduleDraftSave();
                  }),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => setState(() {
              final row = _NamedFileRow()
                ..title.addListener(_scheduleDraftSave);
              _certificateRows.add(row);
              _scheduleDraftSave();
            }),
            icon: const Icon(Icons.add),
            label: const Text('إضافة مستند'),
          ),
        ),
      ],
    );
  }

  Widget _repeatableAchievementRows() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _subTitle('الإنجازات الرياضية والبطولات'),
        for (var index = 0; index < _achievementRows.length; index++)
          _AchievementRowWidget(
            row: _achievementRows[index],
            yearOptions: _yearOptions,
            onChanged: _scheduleDraftSave,
            awardOptions: const [
              'ميدالية ذهبية',
              'ميدالية فضية',
              'ميدالية برونزية',
              'كأس',
              'أفضل لاعب',
              'أفضل حارس',
              'هداف الموسم',
              'مشاركة',
            ],
            onRemove: _achievementRows.length == 1
                ? null
                : () => setState(() {
                    _achievementRows.removeAt(index).dispose();
                    _scheduleDraftSave();
                  }),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => setState(() {
              final row = _AchievementRow()
                ..championshipName.addListener(_scheduleDraftSave);
              _achievementRows.add(row);
              _scheduleDraftSave();
            }),
            icon: const Icon(Icons.add),
            label: const Text('إضافة بطولة / إنجاز'),
          ),
        ),
      ],
    );
  }

  _FormSection _healthSection() {
    return _FormSection(
      title: 'معلومات صحية',
      icon: Icons.health_and_safety,
      children: [
        _dropdownField(
          'فصيلة الدم',
          _bloodType.text.isEmpty ? null : _bloodType.text,
          const ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
          (value) {
            _bloodType.text = value ?? '';
          },
        ),
        _field(
          _height,
          'الطول',
          keyboardType: TextInputType.number,
          digitsOnly: true,
        ),
        Row(
          children: [
            Expanded(
              child: _field(
                _weight,
                'الوزن',
                keyboardType: TextInputType.number,
                digitsOnly: true,
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 115,
              child: _dropdownField('الوحدة', _weightUnit, const [
                'كجم',
                'باوند',
              ], (value) => setState(() => _weightUnit = value)),
            ),
          ],
        ),
        _switchTile(
          'هل لديك حساسية؟',
          _hasAllergy,
          (value) => setState(() => _hasAllergy = value),
        ),
        if (_hasAllergy)
          _field(_allergyDetails, 'تفاصيل الحساسية', maxLines: 2),
        _switchTile(
          'هل لديك أمراض مزمنة؟',
          _hasChronicDisease,
          (value) => setState(() => _hasChronicDisease = value),
        ),
        if (_hasChronicDisease)
          _field(_chronicDiseaseDetails, 'تفاصيل الأمراض المزمنة', maxLines: 2),
        _switchTile(
          'هل أجريت عمليات جراحية بالسابق؟',
          _hadSurgery,
          (value) => setState(() => _hadSurgery = value),
        ),
        if (_hadSurgery) ...[
          _field(_surgeryDetails, 'اسم العملية / التفاصيل', maxLines: 2),
          _smallFileTile(
            'تقرير العملية',
            _surgeryReportFile,
            (file) => _surgeryReportFile = file,
            () => _surgeryReportFile = null,
          ),
        ],
        _smallFileTile(
          'أشعة وتحاليل تخص اللاعب',
          _testsFile,
          (file) => _testsFile = file,
          () => _testsFile = null,
        ),
        _switchTile(
          'هل تعرضت لإصابة من قبل؟',
          _hadInjury,
          (value) => setState(() => _hadInjury = value),
        ),
        if (_hadInjury) ...[
          _field(_injuryName, 'اسم الإصابة'),
          _dateField(_injuryDate, 'تاريخ الإصابة'),
          _smallFileTile(
            'تقرير الإصابة',
            _injuryReportFile,
            (file) => _injuryReportFile = file,
            () => _injuryReportFile = null,
          ),
        ],
        _dateField(_reportDate, 'تاريخ تقرير آخر'),
        _repeatableMedicalReportRows(),
        _switchTile(
          'هل تمت إدانتك في أي عقوبات لها علاقة بالمنشطات؟',
          _hadDopingPenalty,
          (value) => setState(() => _hadDopingPenalty = value),
        ),
        if (_hadDopingPenalty)
          _field(_dopingPenaltyDetails, 'تفاصيل عقوبة المنشطات', maxLines: 2),
      ],
    );
  }

  Widget _repeatableMedicalReportRows() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < _medicalReportRows.length; index++)
          _NamedFileRowWidget(
            row: _medicalReportRows[index],
            label: 'اسم التقرير',
            onPick: () =>
                _pickInto((file) => _medicalReportRows[index].file = file),
            onRemove: () => setState(() {
              _medicalReportRows.removeAt(index).dispose();
              _scheduleDraftSave();
            }),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => setState(() {
              final row = _NamedFileRow()
                ..title.addListener(_scheduleDraftSave);
              _medicalReportRows.add(row);
              _scheduleDraftSave();
            }),
            icon: const Icon(Icons.add),
            label: const Text('إضافة تقرير آخر'),
          ),
        ),
      ],
    );
  }

  _FormSection _travelSection() {
    return _FormSection(
      title: 'بيانات السفر',
      icon: Icons.flight,
      children: [
        _travelDocumentGroup(
          title: 'جواز السفر',
          icon: Icons.badge_rounded,
          numberController: _passportNumber,
          numberLabel: 'رقم جواز السفر',
          isOpen: _showTravelDetails,
          children: [
            _dateField(_passportExpiry, 'تاريخ انتهاء جواز السفر'),
            _smallFileTile(
              'تحميل جواز السفر',
              _passportFile,
              (file) => _passportFile = file,
              () => _passportFile = null,
            ),
          ],
        ),
        _travelDocumentGroup(
          title: 'البوليصة',
          icon: Icons.policy_rounded,
          numberController: _policyNumber,
          numberLabel: 'رقم البوليصة',
          isOpen: _showPolicyDetails,
          children: [
            _dateField(_policyExpiry, 'تاريخ انتهاء البوليصة'),
            _smallFileTile(
              'تحميل مستند البوليصة',
              _policyFile,
              (file) => _policyFile = file,
              () => _policyFile = null,
            ),
          ],
        ),
        _travelDocumentGroup(
          title: 'التأمين الصحي',
          icon: Icons.health_and_safety_rounded,
          numberController: _travelInsuranceNumber,
          numberLabel: 'رقم التأمين الصحي للسفر الرياضي',
          isOpen: _showTravelInsuranceDetails,
          children: [
            _dateField(_travelInsuranceExpiry, 'تاريخ انتهاء التأمين الصحي'),
            _smallFileTile(
              'تحميل مستند التأمين الصحي',
              _travelInsuranceFile,
              (file) => _travelInsuranceFile = file,
              () => _travelInsuranceFile = null,
            ),
          ],
        ),
        _travelDocumentGroup(
          title: 'التأشيرة',
          icon: Icons.assignment_rounded,
          numberController: _visaNumber,
          numberLabel: 'رقم التأشيرة',
          isOpen: _showVisaDetails,
          children: [
            _dateField(_visaExpiry, 'تاريخ انتهاء التأشيرة'),
            _smallFileTile(
              'تحميل التأشيرة',
              _visaFile,
              (file) => _visaFile = file,
              () => _visaFile = null,
            ),
          ],
        ),
        if (_isMinor) ...[
          const Divider(height: 24),
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('سيتم رفع نموذج موافقة ولي الأمر لاحقاً'),
                ),
              );
            },
            icon: const Icon(Icons.download),
            label: const Text('تنزيل نموذج موافقة ولي الأمر'),
          ),
          _smallFileTile(
            'رفع نموذج موافقة ولي الأمر بعد التوقيع',
            _guardianApprovalFile,
            (file) => _guardianApprovalFile = file,
            () => _guardianApprovalFile = null,
          ),
        ],
      ],
    );
  }

  Widget _travelDocumentGroup({
    required String title,
    required IconData icon,
    required TextEditingController numberController,
    required String numberLabel,
    required bool isOpen,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.blueGrey.withValues(alpha: 0.14)),
        borderRadius: BorderRadius.circular(8),
        color: Colors.blueGrey.withValues(alpha: 0.035),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.blue.shade700),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Icon(
                isOpen ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
                color: isOpen ? Colors.green : Colors.blueGrey,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _field(numberController, numberLabel),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: isOpen
                ? Column(
                    key: ValueKey('$title-open'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  )
                : Padding(
                    key: ValueKey('$title-closed'),
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      'أدخل الرقم لفتح تفاصيل $title',
                      style: const TextStyle(color: Colors.blueGrey),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  _FormSection _documentsSection() {
    return _FormSection(
      title: 'ملخص المستندات',
      icon: Icons.folder_copy,
      children: [
        Text('الصورة الشخصية: ${_profilePhoto?.name ?? 'غير مرفوعة'}'),
        Text(
          'الشهادات: ${_certificateRows.where((row) => row.file != null).length}',
        ),
        if (_isPlayer)
          Text(
            'التقارير الطبية: ${_medicalReportRows.where((row) => row.file != null).length}',
          ),
        Text('جواز السفر: ${_passportFile?.name ?? 'غير مرفوع'}'),
        Text('البوليصة: ${_policyFile?.name ?? 'غير مرفوعة'}'),
        Text('التأمين الصحي: ${_travelInsuranceFile?.name ?? 'غير مرفوع'}'),
        Text('التأشيرة: ${_visaFile?.name ?? 'غير مرفوعة'}'),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool obscureText = false,
    int maxLines = 1,
    TextInputType? keyboardType,
    bool readOnly = false,
    bool digitsOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        maxLines: obscureText ? 1 : maxLines,
        readOnly: readOnly,
        keyboardType: keyboardType,
        inputFormatters: digitsOnly
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        decoration: InputDecoration(labelText: label),
        onChanged: controller == _password
            ? (_) {
                if (_confirmPassword.text.isNotEmpty) {
                  _formKey.currentState?.validate();
                }
              }
            : null,
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return 'هذا الحقل مطلوب';
          }
          if (controller == _email &&
              value != null &&
              value.isNotEmpty &&
              !value.contains('@')) {
            return 'أدخل بريد إلكتروني صحيح';
          }
          if (controller == _password && value != null && value.length < 6) {
            return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
          }
          if (controller == _confirmPassword && value != _password.text) {
            return 'كلمة المرور غير مطابقة';
          }
          return null;
        },
      ),
    );
  }

  Widget _passwordField(
    TextEditingController controller,
    String label, {
    required bool visible,
    required VoidCallback onToggleVisibility,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        obscureText: !visible,
        maxLines: 1,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: IconButton(
            tooltip: visible ? 'إخفاء كلمة المرور' : 'إظهار كلمة المرور',
            onPressed: onToggleVisibility,
            icon: Icon(visible ? Icons.visibility_off : Icons.visibility),
          ),
        ),
        onChanged: controller == _password
            ? (_) {
                if (_confirmPassword.text.isNotEmpty) {
                  _formKey.currentState?.validate();
                }
              }
            : null,
        validator: (value) {
          if (value == null || value.isEmpty) return 'هذا الحقل مطلوب';
          if (controller == _password && value.length < 6) {
            return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
          }
          if (controller == _confirmPassword && value != _password.text) {
            return 'كلمة المرور غير مطابقة';
          }
          return null;
        },
      ),
    );
  }

  Widget _dateField(
    TextEditingController controller,
    String label, {
    ValueChanged<DateTime>? onPicked,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(1930),
            lastDate: DateTime(2100),
          );
          if (picked == null) return;
          controller.text = _formatDate(picked);
          onPicked?.call(picked);
          setState(() {});
        },
      ),
    );
  }

  Widget _dropdownField(
    String label,
    String? value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    final effectiveValue = options.contains(value) ? value : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        key: ValueKey('$label-$effectiveValue'),
        initialValue: effectiveValue,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: options
            .map((item) => DropdownMenuItem(value: item, child: Text(item)))
            .toList(),
        onChanged: (value) {
          onChanged(value);
          _scheduleDraftSave();
        },
      ),
    );
  }

  Widget _switchTile(String title, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      value: value,
      onChanged: (value) {
        onChanged(value);
        _scheduleDraftSave();
      },
    );
  }

  Widget _smallFileTile(
    String title,
    RegistrationFile? file,
    ValueChanged<RegistrationFile?> onPick,
    VoidCallback onClear,
  ) {
    return _FilePickerTile(
      title: title,
      subtitle: file?.name ?? 'لم يتم اختيار ملف',
      icon: Icons.upload_file,
      onTap: () => _pickInto(onPick),
      onClear: file == null ? null : () => setState(onClear),
    );
  }

  Widget _subTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  Future<void> _pickInto(
    ValueChanged<RegistrationFile?> setter, {
    bool imageOnly = false,
  }) async {
    final file = await _pickSingleFile(imageOnly: imageOnly);
    if (file != null) {
      setState(() {
        setter(file);
        _scheduleDraftSave();
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_declarationAccepted) {
      _showError('يجب الإقرار بأن البيانات صحيحة قبل إرسال الطلب');
      return;
    }
    if (_isMinor && _guardianApprovalFile == null) {
      _showError('يرجى رفع موافقة ولي الأمر لأن العمر أقل من 18 سنة');
      return;
    }

    final confirmed = await _showReviewSheet();
    if (confirmed != true) return;

    setState(() => _isSubmitting = true);

    try {
      await _service.registerPlayer(
        PlayerRegistrationData(
          role: widget.role,
          email: _email.text.trim(),
          password: _password.text,
          fullName: _fullName.text.trim(),
          civilId: _civilId.text.trim(),
          phone: _phone.text.trim(),
          gender: _gender,
          birthDate: _birthDate.text.trim(),
          ageGroup: _ageGroup.text.trim(),
          isMinor: _isMinor,
          nationality: _nationality.text.trim(),
          education: _education ?? '',
          workplace: _workplace.text.trim(),
          contactInfo: {
            'instagram': _instagram.text.trim(),
            'x': _x.text.trim(),
            'snapchat': _snapchat.text.trim(),
            'tiktok': _tiktok.text.trim(),
            'other': _otherContact.text.trim(),
          },
          sportInfo: _sportInfo,
          healthInfo: _isPlayer ? _healthInfo : {},
          travelInfo: _travelInfo,
          dataDeclarationAccepted: _declarationAccepted,
        ),
        files: PlayerRegistrationFiles(
          singleFiles: {
            'profilePhotoUrl': _profilePhoto,
            'passportUrl': _passportFile,
            'visaUrl': _visaFile,
            'policyUrl': _policyFile,
            'travelInsuranceUrl': _travelInsuranceFile,
            'guardianApprovalUrl': _guardianApprovalFile,
            'surgeryReportUrl': _surgeryReportFile,
            'injuryReportUrl': _injuryReportFile,
            'testsUrl': _testsFile,
          },
          certificates: _certificateRows
              .where((row) => row.file != null)
              .map(
                (row) => NamedRegistrationFile(
                  title: row.title.text.trim(),
                  file: row.file!,
                ),
              )
              .toList(),
          medicalReports: _medicalReportRows
              .where((row) => row.file != null)
              .map(
                (row) => NamedRegistrationFile(
                  title: row.title.text.trim(),
                  file: row.file!,
                ),
              )
              .toList(),
        ),
      );

      if (!mounted) return;
      await _draftStorage.delete(key: _draftKey);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إرسال طلب التسجيل بنجاح')),
      );
      Navigator.popUntil(context, (route) => route.isFirst);
    } on AuthException catch (error) {
      _showError(_authMessage(error));
    } on RegistrationException catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError('تعذر إرسال الطلب، حاول مرة أخرى');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<bool?> _showReviewSheet() {
    final sections = _reviewSections();
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.88,
            minChildSize: 0.55,
            maxChildSize: 0.95,
            builder: (context, scrollController) {
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                    child: Row(
                      children: [
                        const Icon(Icons.fact_check, color: Colors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'مراجعة الطلب قبل الإرسال',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(16),
                      children: [
                        const Text(
                          'راجع البيانات جيداً. إذا تحتاج تعدل أي شيء اضغط تعديل، وإذا كل شيء صحيح اضغط تأكيد الإرسال.',
                        ),
                        const SizedBox(height: 14),
                        for (final section in sections)
                          _ReviewSection(section: section),
                      ],
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.pop(context, false),
                              icon: const Icon(Icons.edit),
                              label: const Text('تعديل'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () => Navigator.pop(context, true),
                              icon: const Icon(Icons.check),
                              label: const Text('تأكيد الإرسال'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  List<_ReviewSectionData> _reviewSections() {
    return [
      _ReviewSectionData('بيانات الدخول', {
        'البريد الإلكتروني': _email.text.trim(),
        'كلمة المرور': _password.text.isEmpty ? '' : 'تم إدخالها',
      }),
      _ReviewSectionData('البيانات الأساسية', {
        'نوع الحساب': _roleLabel,
        'الاسم': _fullName.text.trim(),
        'الرقم المدني': _civilId.text.trim(),
        'الهاتف': _phone.text.trim(),
        'تاريخ الميلاد': _birthDate.text.trim(),
        'الفئة العمرية': _ageGroup.text.trim(),
        'الجنس': _gender,
        'الجنسية': _nationality.text.trim(),
        'الصورة الشخصية': _profilePhoto?.name ?? '',
      }),
      _ReviewSectionData('التواصل', {
        'المؤهل الدراسي': _education ?? '',
        'مكان العمل': _workplace.text.trim(),
        'إنستغرام': _instagram.text.trim(),
        'إكس': _x.text.trim(),
        'سناب': _snapchat.text.trim(),
        'تيك توك': _tiktok.text.trim(),
      }),
      _ReviewSectionData(_sportsSectionTitle, {
        'نوع الرياضة': _sportType.text.trim(),
        'الاتحاد': _selectedFederation ?? '',
        'النادي': _validSelectedClub ?? '',
        'المسمى الرياضي': _sportJob.text.trim(),
        'عدد الخبرات':
            '${_experienceRows.where((row) => row.sportName.text.trim().isNotEmpty).length}',
        'عدد الشهادات':
            '${_certificateRows.where((row) => row.file != null || row.title.text.trim().isNotEmpty).length}',
        'عدد البطولات':
            '${_achievementRows.where((row) => row.championshipName.text.trim().isNotEmpty).length}',
        'إدانة مخلة بالشرف': _yesNo(_hasCriminalRecord),
      }),
      if (_isPlayer)
        _ReviewSectionData('المعلومات الصحية', {
          'فصيلة الدم': _bloodType.text.trim(),
          'الطول': _height.text.trim(),
          'الوزن': _weight.text.trim().isEmpty
              ? ''
              : '${_weight.text.trim()} ${_weightUnit ?? ''}',
          'حساسية': _yesNo(_hasAllergy),
          'أمراض مزمنة': _yesNo(_hasChronicDisease),
          'عملية جراحية': _yesNo(_hadSurgery),
          'إصابة سابقة': _yesNo(_hadInjury),
          'عقوبة منشطات': _yesNo(_hadDopingPenalty),
        }),
      _ReviewSectionData('بيانات السفر', {
        'رقم جواز السفر': _passportNumber.text.trim(),
        'تاريخ انتهاء الجواز': _passportExpiry.text.trim(),
        'رقم البوليصة': _policyNumber.text.trim(),
        'تاريخ انتهاء البوليصة': _policyExpiry.text.trim(),
        'رقم التأمين الصحي': _travelInsuranceNumber.text.trim(),
        'تاريخ انتهاء التأمين': _travelInsuranceExpiry.text.trim(),
        'رقم التأشيرة': _visaNumber.text.trim(),
        'تاريخ انتهاء التأشيرة': _visaExpiry.text.trim(),
        'موافقة ولي الأمر': _isMinor
            ? (_guardianApprovalFile?.name ?? 'مطلوبة')
            : 'غير مطلوبة',
      }),
      _ReviewSectionData('المستندات', {
        'جواز السفر': _passportFile?.name ?? '',
        'البوليصة': _policyFile?.name ?? '',
        'التأمين الصحي': _travelInsuranceFile?.name ?? '',
        'التأشيرة': _visaFile?.name ?? '',
        'تقرير العملية': _surgeryReportFile?.name ?? '',
        'تقرير الإصابة': _injuryReportFile?.name ?? '',
        'الأشعة والتحاليل': _testsFile?.name ?? '',
        'التقارير الطبية الأخرى':
            '${_medicalReportRows.where((row) => row.file != null).length}',
      }),
    ];
  }

  String get _roleLabel {
    return switch (widget.role) {
      'coach' => 'مدرب',
      'referee' => 'حكم',
      'club_admin' => 'إداري',
      _ => 'لاعب',
    };
  }

  String _yesNo(bool value) => value ? 'نعم' : 'لا';

  Map<String, dynamic> get _sportInfo {
    return {
      'sportType': _sportType.text.trim(),
      'federationName': _selectedFederation ?? '',
      'clubName': _validSelectedClub ?? '',
      'sportJob': _sportJob.text.trim(),
      'experienceSummary': _experienceRows.map((row) => row.toMap()).toList(),
      'sportsNotes': _sportsNotes.text.trim(),
      'roleExperience': _roleExperience.text.trim(),
      'trainingExperience': _trainingExperience.text.trim(),
      'trainedPlayers': _trainedPlayers.text.trim(),
      'achievements': _achievementRows.map((row) => row.toMap()).toList(),
      'hasCriminalRecord': _hasCriminalRecord,
      'criminalRecordDetails': _criminalRecordDetails.text.trim(),
    };
  }

  Map<String, dynamic> get _healthInfo {
    return {
      'bloodType': _bloodType.text.trim(),
      'height': _height.text.trim(),
      'weight': _weight.text.trim(),
      'weightUnit': _weightUnit,
      'hasAllergy': _hasAllergy,
      'allergyDetails': _allergyDetails.text.trim(),
      'hasChronicDisease': _hasChronicDisease,
      'chronicDiseaseDetails': _chronicDiseaseDetails.text.trim(),
      'hadSurgery': _hadSurgery,
      'surgeryDetails': _surgeryDetails.text.trim(),
      'hadInjury': _hadInjury,
      'injuryName': _injuryName.text.trim(),
      'injuryDate': _injuryDate.text.trim(),
      'reportDate': _reportDate.text.trim(),
      'hadDopingPenalty': _hadDopingPenalty,
      'dopingPenaltyDetails': _dopingPenaltyDetails.text.trim(),
    };
  }

  Map<String, dynamic> get _travelInfo {
    return {
      'passportNumber': _passportNumber.text.trim(),
      'passportExpiry': _passportExpiry.text.trim(),
      'visaNumber': _visaNumber.text.trim(),
      'visaExpiry': _visaExpiry.text.trim(),
      'policyNumber': _policyNumber.text.trim(),
      'policyExpiry': _policyExpiry.text.trim(),
      'travelInsuranceNumber': _travelInsuranceNumber.text.trim(),
      'travelInsuranceExpiry': _travelInsuranceExpiry.text.trim(),
    };
  }

  Future<RegistrationFile?> _pickSingleFile({bool imageOnly = false}) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: imageOnly
          ? ['jpg', 'jpeg', 'png']
          : ['jpg', 'jpeg', 'png', 'pdf'],
      withData: true,
    );
    final file = result?.files.single;
    if (file == null || file.bytes == null) return null;
    return RegistrationFile(name: file.name, bytes: file.bytes!);
  }

  String get _pageTitle {
    return switch (widget.role) {
      'coach' => 'استمارة المدرب',
      'referee' => 'استمارة الحكم',
      'club_admin' => 'استمارة الإداري',
      _ => 'استمارة اللاعب',
    };
  }

  String get _sportsSectionTitle {
    return switch (widget.role) {
      'coach' => 'الخبرة الرياضية والتدريبية',
      'referee' => 'الخبرة الرياضية والتحكيمية',
      'club_admin' => 'خبرة الإدارة الرياضية',
      _ => 'الخبرة الرياضية',
    };
  }

  List<String> get _yearOptions {
    final currentYear = DateTime.now().year;
    return [for (var year = currentYear; year >= 1950; year--) '$year'];
  }

  int _calculateAge(DateTime birthDate) {
    final today = DateTime.now();
    var age = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  String _ageGroupForAge(int age) {
    if (age < 12) return 'أقل من 12 سنة';
    if (age < 15) return '12 - 14 سنة';
    if (age < 18) return '15 - 17 سنة';
    if (age < 23) return '18 - 22 سنة';
    if (age < 35) return '23 - 34 سنة';
    return '35 سنة فأكثر';
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  String _authMessage(AuthException error) {
    final message = error.message.toLowerCase();
    if (message.contains('already registered') ||
        message.contains('user already registered')) {
      return 'البريد الإلكتروني مستخدم مسبقاً';
    }
    if (message.contains('invalid email')) {
      return 'البريد الإلكتروني غير صحيح';
    }
    if (message.contains('password')) {
      return 'كلمة المرور ضعيفة أو غير مقبولة';
    }
    return 'تعذر إنشاء الحساب: ${error.message}';
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ReviewSectionData {
  final String title;
  final Map<String, String> rows;

  const _ReviewSectionData(this.title, this.rows);
}

class _RegistrationStepData {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _RegistrationStepData({
    required this.title,
    required this.icon,
    required this.children,
  });
}

class _StepHeader extends StatelessWidget {
  final List<_RegistrationStepData> steps;
  final int currentStep;
  final ValueChanged<int> onStepSelected;

  const _StepHeader({
    required this.steps,
    required this.currentStep,
    required this.onStepSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 14),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5EDF6)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064C86).withValues(alpha: 0.08),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            steps[currentStep].title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: const Color(0xFF064C86),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var index = 0; index < steps.length; index++) ...[
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => onStepSelected(index),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: index <= currentStep
                                ? const Color(0xFF147DFF)
                                : const Color(0xFFEAF1F8),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: index == currentStep
                                ? [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF147DFF,
                                      ).withValues(alpha: 0.24),
                                      blurRadius: 16,
                                      offset: const Offset(0, 8),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Icon(
                            steps[index].icon,
                            size: 19,
                            color: index <= currentStep
                                ? Colors.white
                                : const Color(0xFF607287),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          steps[index].title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: index == currentStep
                                ? FontWeight.w900
                                : FontWeight.w600,
                            color: index == currentStep
                                ? const Color(0xFF064C86)
                                : const Color(0xFF607287),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (index != steps.length - 1)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 18,
                    height: 3,
                    decoration: BoxDecoration(
                      color: index < currentStep
                          ? const Color(0xFF147DFF)
                          : const Color(0xFFD9E4EF),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _RegistrationIntroHeader extends StatelessWidget {
  final String title;
  final String stepTitle;
  final int currentStep;
  final int totalSteps;

  const _RegistrationIntroHeader({
    required this.title,
    required this.stepTitle,
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (currentStep + 1) / totalSteps;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF073B75), Color(0xFF147DFF)],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064C86).withValues(alpha: 0.16),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.24),
                  ),
                ),
                child: const Icon(
                  Icons.assignment_ind_rounded,
                  color: Colors.white,
                  size: 29,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'المرحلة ${currentStep + 1} من $totalSteps: $stepTitle',
                      style: const TextStyle(
                        color: Color(0xDDEAF7FF),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.20),
              valueColor: const AlwaysStoppedAnimation(Color(0xFF65E6FF)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewSection extends StatelessWidget {
  final _ReviewSectionData section;

  const _ReviewSection({required this.section});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              section.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 10),
            ...section.rows.entries.map((entry) {
              final value = entry.value.trim();
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 128,
                      child: Text(
                        entry.key,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Expanded(child: Text(value.isEmpty ? '-' : value)),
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

class _ExperienceRow {
  final sportName = TextEditingController();
  String? clubName;
  String? fromYear;
  String? toYear;

  _ExperienceRow();

  factory _ExperienceRow.fromDraft(Map<String, dynamic> draft) {
    return _ExperienceRow()
      ..sportName.text = draft['sportName']?.toString() ?? ''
      ..clubName = draft['clubName']?.toString()
      ..fromYear = draft['fromYear']?.toString()
      ..toYear = draft['toYear']?.toString();
  }

  Map<String, String> toMap() {
    return {
      'sportName': sportName.text.trim(),
      'clubName': clubName ?? '',
      'fromYear': fromYear ?? '',
      'toYear': toYear ?? '',
    };
  }

  Map<String, String> toDraft() => toMap();

  void dispose() => sportName.dispose();
}

class _NamedFileRow {
  final title = TextEditingController();
  RegistrationFile? file;

  _NamedFileRow();

  factory _NamedFileRow.fromDraft(Map<String, dynamic> draft) {
    return _NamedFileRow()..title.text = draft['title']?.toString() ?? '';
  }

  Map<String, String> toDraft() {
    return {'title': title.text.trim()};
  }

  void dispose() => title.dispose();
}

class _AchievementRow {
  final championshipName = TextEditingController();
  String? year;
  String? award;

  _AchievementRow();

  factory _AchievementRow.fromDraft(Map<String, dynamic> draft) {
    return _AchievementRow()
      ..championshipName.text = draft['championshipName']?.toString() ?? ''
      ..year = draft['year']?.toString()
      ..award = draft['award']?.toString();
  }

  Map<String, String> toMap() {
    return {
      'championshipName': championshipName.text.trim(),
      'year': year ?? '',
      'award': award ?? '',
    };
  }

  Map<String, String> toDraft() => toMap();

  void dispose() => championshipName.dispose();
}

class _ExperienceRowWidget extends StatelessWidget {
  final _ExperienceRow row;
  final List<String> yearOptions;
  final List<String> clubOptions;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  const _ExperienceRowWidget({
    required this.row,
    required this.yearOptions,
    required this.clubOptions,
    required this.onChanged,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return _InlineCard(
      onRemove: onRemove,
      children: [
        _plainField(row.sportName, 'اسم الرياضة'),
        _plainDropdown('اسم النادي', row.clubName, clubOptions, (value) {
          row.clubName = value;
          onChanged();
        }),
        Row(
          children: [
            Expanded(
              child: _plainDropdown('من سنة', row.fromYear, yearOptions, (
                value,
              ) {
                row.fromYear = value;
                onChanged();
              }),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _plainDropdown('إلى سنة', row.toYear, yearOptions, (
                value,
              ) {
                row.toYear = value;
                onChanged();
              }),
            ),
          ],
        ),
      ],
    );
  }
}

class _NamedFileRowWidget extends StatelessWidget {
  final _NamedFileRow row;
  final String label;
  final VoidCallback onPick;
  final VoidCallback? onRemove;

  const _NamedFileRowWidget({
    required this.row,
    required this.label,
    required this.onPick,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return _InlineCard(
      onRemove: onRemove,
      children: [
        _plainField(row.title, label),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.upload_file, color: Colors.blue),
          title: Text(row.file?.name ?? 'رفع المستند'),
          trailing: IconButton(
            onPressed: onPick,
            icon: const Icon(Icons.upload),
          ),
        ),
      ],
    );
  }
}

class _AchievementRowWidget extends StatelessWidget {
  final _AchievementRow row;
  final List<String> yearOptions;
  final List<String> awardOptions;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  const _AchievementRowWidget({
    required this.row,
    required this.yearOptions,
    required this.awardOptions,
    required this.onChanged,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return _InlineCard(
      onRemove: onRemove,
      children: [
        _plainField(row.championshipName, 'اسم البطولة'),
        Row(
          children: [
            Expanded(
              child: _plainDropdown('السنة', row.year, yearOptions, (value) {
                row.year = value;
                onChanged();
              }),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _plainDropdown('الجائزة', row.award, awardOptions, (
                value,
              ) {
                row.award = value;
                onChanged();
              }),
            ),
          ],
        ),
      ],
    );
  }
}

class _InlineCard extends StatelessWidget {
  final List<Widget> children;
  final VoidCallback? onRemove;

  const _InlineCard({required this.children, this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blueGrey.withValues(alpha: 0.04),
        border: Border.all(color: Colors.blueGrey.withValues(alpha: 0.12)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          if (onRemove != null)
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                tooltip: 'حذف',
                onPressed: onRemove,
                icon: const Icon(Icons.close),
              ),
            ),
          ...children,
        ],
      ),
    );
  }
}

Widget _plainField(TextEditingController controller, String label) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
    ),
  );
}

Widget _plainDropdown(
  String label,
  String? value,
  List<String> options,
  ValueChanged<String?> onChanged,
) {
  final effectiveValue = options.contains(value) ? value : null;
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: DropdownButtonFormField<String>(
      key: ValueKey('$label-$effectiveValue'),
      initialValue: effectiveValue,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: options
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: onChanged,
    ),
  );
}

class _FormSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _FormSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5EDF6)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064C86).withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF147DFF).withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: const Color(0xFF147DFF), size: 21),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF064C86),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _FilePickerTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _FilePickerTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: Colors.blue),
        title: Text(title),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onClear != null)
              IconButton(
                tooltip: 'إزالة الملف',
                onPressed: onClear,
                icon: const Icon(Icons.close),
              ),
            IconButton(
              tooltip: 'اختيار ملف',
              onPressed: onTap,
              icon: const Icon(Icons.upload_file),
            ),
          ],
        ),
      ),
    );
  }
}
