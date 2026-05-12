import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/player_registration_data.dart';
import '../models/registration_file.dart';

class RegistrationService {
  final SupabaseClient _client;

  RegistrationService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Future<String> registerPlayer(
    PlayerRegistrationData data, {
    PlayerRegistrationFiles files = const PlayerRegistrationFiles(),
  }) async {
    final response = await _client.auth.signUp(
      email: data.email.trim(),
      password: data.password,
      data: {'display_name': data.fullName},
    );

    final user = response.user;
    if (user == null) {
      throw const RegistrationException('تعذر إنشاء الحساب');
    }

    if (_client.auth.currentSession == null) {
      throw const RegistrationException(
        'تم إنشاء الحساب، لكن تأكيد البريد مفعل في Supabase. عطّل تأكيد البريد مؤقتاً أو أكد الحساب ثم أعد المحاولة.',
      );
    }

    final uid = user.id;
    final federationId = await _idByTitle(
      table: 'federations',
      title: data.sportInfo['federationName']?.toString() ?? '',
    );
    final clubId = await _idByTitle(
      table: 'clubs',
      title: data.sportInfo['clubName']?.toString() ?? '',
    );
    final documents = await _uploadRegistrationFiles(uid, files);

    await _client.from('profiles').upsert({
      'id': uid,
      'display_name': data.fullName,
      'email': data.email.trim(),
      'phone': data.phone,
      'civil_id': data.civilId,
      'status': 'pending',
    });

    await _client.from('athlete_profiles').upsert({
      'profile_id': uid,
      'profile_type': data.role,
      'full_name': data.fullName,
      'gender': data.gender,
      'birth_date': _dateOrNull(data.birthDate),
      'age_group': data.ageGroup,
      'is_minor': data.isMinor,
      'nationality': data.nationality,
      'education': data.education,
      'workplace': data.workplace,
      'federation_id': federationId,
      'club_id': clubId,
      'sport_type': data.sportInfo['sportType']?.toString() ?? '',
      'sport_job': data.sportInfo['sportJob']?.toString() ?? '',
      'contact_info': data.contactInfo,
      'extra_info': {'sportInfo': data.sportInfo, 'documents': documents},
      'status': 'pending',
      'data_declaration_accepted': data.dataDeclarationAccepted,
    });

    await _replaceExperience(uid, data.sportInfo['experienceSummary']);
    await _replaceAchievements(uid, data.sportInfo['achievements']);
    if (data.healthInfo.isNotEmpty) {
      await _client.from('medical_records').upsert(_medicalRecord(uid, data));
    }
    await _client.from('travel_documents').upsert(_travelDocuments(uid, data));
    await _insertDocumentRows(uid, documents);

    await _client.from('registration_requests').insert({
      'profile_id': uid,
      'requested_type': data.role,
      'status': 'pending',
      'submitted_summary': {
        ...data.toRequestSummary(),
        'role': data.role,
        'federationId': federationId,
        'clubId': clubId,
      },
    });

    return uid;
  }

  Future<String?> _idByTitle({
    required String table,
    required String title,
  }) async {
    if (title.trim().isEmpty) return null;
    final row = await _client
        .from(table)
        .select('id')
        .eq('title', title.trim())
        .maybeSingle();
    return row?['id']?.toString();
  }

  Future<void> _replaceExperience(String uid, dynamic entries) async {
    await _client.from('experience_entries').delete().eq('profile_id', uid);
    if (entries is! List) return;

    final rows = <Map<String, dynamic>>[];
    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      if (entry is! Map) continue;
      rows.add({
        'profile_id': uid,
        'sport_name': entry['sportName']?.toString() ?? '',
        'club_id': await _idByTitle(
          table: 'clubs',
          title: entry['clubName']?.toString() ?? '',
        ),
        'from_year': _intOrNull(entry['fromYear']),
        'to_year': _intOrNull(entry['toYear']),
        'notes': entry['notes']?.toString() ?? '',
        'sort_order': i,
      });
    }

    if (rows.isNotEmpty) {
      await _client.from('experience_entries').insert(rows);
    }
  }

  Future<void> _replaceAchievements(String uid, dynamic achievements) async {
    await _client.from('achievements').delete().eq('profile_id', uid);
    if (achievements is! List) return;

    final rows = <Map<String, dynamic>>[];
    for (final item in achievements) {
      if (item is! Map) continue;
      final championshipName =
          item['championshipName']?.toString().trim() ?? '';
      if (championshipName.isEmpty) continue;
      rows.add({
        'profile_id': uid,
        'championship_name': championshipName,
        'year': _intOrNull(item['year']),
        'award': item['award']?.toString() ?? '',
        'notes': item['notes']?.toString() ?? '',
      });
    }

    if (rows.isNotEmpty) {
      await _client.from('achievements').insert(rows);
    }
  }

  Map<String, dynamic> _medicalRecord(String uid, PlayerRegistrationData data) {
    final health = data.healthInfo;
    return {
      'profile_id': uid,
      'blood_type': health['bloodType']?.toString() ?? '',
      'height_cm': _numOrNull(health['height']),
      'weight_value': _numOrNull(health['weight']),
      'weight_unit': health['weightUnit']?.toString() ?? '',
      'has_allergy': health['hasAllergy'] == true,
      'allergy_details': health['allergyDetails']?.toString() ?? '',
      'has_chronic_disease': health['hasChronicDisease'] == true,
      'chronic_disease_details':
          health['chronicDiseaseDetails']?.toString() ?? '',
      'had_surgery': health['hadSurgery'] == true,
      'surgery_details': health['surgeryDetails']?.toString() ?? '',
      'had_injury': health['hadInjury'] == true,
      'injury_name': health['injuryName']?.toString() ?? '',
      'injury_date': _dateOrNull(health['injuryDate']?.toString() ?? ''),
      'had_doping_penalty': health['hadDopingPenalty'] == true,
      'doping_penalty_details':
          health['dopingPenaltyDetails']?.toString() ?? '',
    };
  }

  Map<String, dynamic> _travelDocuments(
    String uid,
    PlayerRegistrationData data,
  ) {
    final travel = data.travelInfo;
    return {
      'profile_id': uid,
      'passport_number': travel['passportNumber']?.toString() ?? '',
      'passport_expiry': _dateOrNull(
        travel['passportExpiry']?.toString() ?? '',
      ),
      'policy_number': travel['policyNumber']?.toString() ?? '',
      'policy_expiry': _dateOrNull(travel['policyExpiry']?.toString() ?? ''),
      'travel_insurance_number':
          travel['travelInsuranceNumber']?.toString() ?? '',
      'travel_insurance_expiry': _dateOrNull(
        travel['travelInsuranceExpiry']?.toString() ?? '',
      ),
      'visa_number': travel['visaNumber']?.toString() ?? '',
      'visa_expiry': _dateOrNull(travel['visaExpiry']?.toString() ?? ''),
    };
  }

  Future<Map<String, dynamic>> _uploadRegistrationFiles(
    String uid,
    PlayerRegistrationFiles files,
  ) async {
    final uploadedSingles = <String, String?>{};

    for (final entry in files.singleFiles.entries) {
      uploadedSingles[entry.key] = await _uploadOptionalFile(
        uid,
        _folderForSingleFile(entry.key),
        entry.value,
      );
    }

    return {
      ...uploadedSingles,
      'certificates': await _uploadNamedFileList(
        uid,
        'documents/certificates',
        files.certificates,
      ),
      'medicalReports': await _uploadNamedFileList(
        uid,
        'documents/medical_reports',
        files.medicalReports,
      ),
    };
  }

  String _folderForSingleFile(String key) {
    if (key == 'profilePhotoUrl') return 'profile/profile_photo';
    return 'documents/${key.replaceAll('Url', '')}';
  }

  Future<String?> _uploadOptionalFile(
    String uid,
    String folder,
    RegistrationFile? file,
  ) async {
    if (file == null) return null;
    return _uploadFile(uid, folder, file);
  }

  Future<List<Map<String, String>>> _uploadNamedFileList(
    String uid,
    String folder,
    List<NamedRegistrationFile> files,
  ) async {
    final uploaded = <Map<String, String>>[];
    for (final item in files) {
      uploaded.add({
        'title': item.title,
        'path': await _uploadFile(uid, folder, item.file),
      });
    }
    return uploaded;
  }

  Future<String> _uploadFile(
    String uid,
    String folder,
    RegistrationFile file,
  ) async {
    final safeName = _safeFileName(file.name);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final path = '$uid/$folder/$timestamp-$safeName';

    await _client.storage
        .from('user-documents')
        .uploadBinary(
          path,
          file.bytes,
          fileOptions: FileOptions(
            contentType: _contentType(file.name),
            upsert: true,
          ),
        );

    return path;
  }

  Future<void> _insertDocumentRows(
    String uid,
    Map<String, dynamic> documents,
  ) async {
    final rows = <Map<String, dynamic>>[];

    for (final entry in documents.entries) {
      final value = entry.value;
      if (value is String && value.isNotEmpty) {
        rows.add(_documentRow(uid, entry.key, entry.key, value));
      }
    }

    for (final item in documents['certificates'] ?? const []) {
      if (item is Map && item['path'] != null) {
        rows.add(_documentRow(uid, 'certificate', item['title'], item['path']));
      }
    }

    for (final item in documents['medicalReports'] ?? const []) {
      if (item is Map && item['path'] != null) {
        rows.add(
          _documentRow(uid, 'medical_report', item['title'], item['path']),
        );
      }
    }

    if (rows.isNotEmpty) {
      await _client.from('documents').insert(rows);
    }
  }

  Map<String, dynamic> _documentRow(
    String uid,
    String documentType,
    dynamic title,
    dynamic path,
  ) {
    return {
      'profile_id': uid,
      'owner_type': 'profile',
      'document_type': documentType,
      'title': title?.toString() ?? '',
      'storage_bucket': 'user-documents',
      'storage_path': path.toString(),
      'visibility': 'private',
    };
  }

  String? _dateOrNull(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return DateTime.tryParse(trimmed)?.toIso8601String().split('T').first;
  }

  int? _intOrNull(dynamic value) {
    if (value == null) return null;
    return int.tryParse(value.toString());
  }

  num? _numOrNull(dynamic value) {
    if (value == null) return null;
    return num.tryParse(value.toString());
  }

  String _safeFileName(String fileName) {
    return fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
  }

  String _contentType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) {
      return 'image/jpeg';
    }
    if (lower.endsWith('.pdf')) return 'application/pdf';
    return 'application/octet-stream';
  }
}

class RegistrationException implements Exception {
  final String message;

  const RegistrationException(this.message);

  @override
  String toString() => message;
}
