import 'package:supabase_flutter/supabase_flutter.dart';

import '../supabase_options.dart';

class AdminService {
  final SupabaseClient _client;

  AdminService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Stream<AdminQuerySnapshot> watchRegistrationRequests(String status) {
    return _client
        .from('registration_requests')
        .stream(primaryKey: ['id'])
        .eq('status', status)
        .order('created_at')
        .map((rows) {
          final docs = rows.map(_registrationRequestDoc).toList();
          return AdminQuerySnapshot(docs);
        });
  }

  Future<AdminDocumentSnapshot> getUser(String uid) async {
    final row = await _client
        .from('profiles')
        .select()
        .eq('id', uid)
        .maybeSingle();
    return AdminDocumentSnapshot(uid, _profileData(row));
  }

  Stream<AdminQuerySnapshot> watchFederationEmployees() {
    return _watchScopedEmployees('federation_editor');
  }

  Stream<AdminQuerySnapshot> watchClubEmployees() {
    return _watchScopedEmployees('club_editor');
  }

  Stream<AdminQuerySnapshot> watchCommitteeEmployees() {
    return _watchScopedEmployees('committee_editor');
  }

  Stream<AdminQuerySnapshot> _watchScopedEmployees(String role) {
    return Stream<Object?>.periodic(
      const Duration(seconds: 4),
    ).startWith(null).asyncMap((_) => _loadScopedEmployees(role));
  }

  Future<AdminQuerySnapshot> _loadScopedEmployees(String role) async {
    final rows = await _loadRoleAssignmentRows(role);

    final docs = <AdminDocumentSnapshot>[];
    for (final row in rows) {
      final profileId = row['profile_id']?.toString() ?? '';
      if (profileId.isEmpty) continue;
      final profile = await _client
          .from('profiles')
          .select()
          .eq('id', profileId)
          .maybeSingle();
      final data = _profileData(profile);
      data['role'] = role;
      data['status'] = profile?['status']?.toString() ?? 'approved';
      data['scope'] = {
        'type': row['scope']?.toString() ?? '',
        'id': row['federation_id']?.toString().isNotEmpty == true
            ? row['federation_id'].toString()
            : row['club_id']?.toString().isNotEmpty == true
            ? row['club_id'].toString()
            : row['committee_id']?.toString() ?? '',
      };
      docs.add(AdminDocumentSnapshot(profileId, data));
    }
    return AdminQuerySnapshot(docs);
  }

  Future<List<dynamic>> _loadRoleAssignmentRows(String role) async {
    try {
      return await _client
          .from('role_assignments')
          .select(
            'id, profile_id, role, scope, federation_id, club_id, committee_id',
          )
          .eq('role', role)
          .order('created_at');
    } catch (_) {
      return _client
          .from('role_assignments')
          .select('id, profile_id, role, scope, federation_id, club_id')
          .eq('role', role)
          .order('created_at');
    }
  }

  Future<void> revokeFederationEmployee(String uid) {
    return _revokeManagedEmployee(uid: uid, role: 'federation_editor');
  }

  Future<void> revokeClubEmployee(String uid) {
    return _revokeManagedEmployee(uid: uid, role: 'club_editor');
  }

  Future<void> revokeCommitteeEmployee(String uid) {
    return _revokeManagedEmployee(uid: uid, role: 'committee_editor');
  }

  Future<void> deleteUserAccount(String uid) async {
    await _invokeAdminFunction({
      'action': 'delete_profile_by_admin',
      'uid': uid,
    });
  }

  Future<void> _revokeManagedEmployee({
    required String uid,
    required String role,
  }) async {
    await _client
        .from('role_assignments')
        .delete()
        .eq('profile_id', uid)
        .eq('role', role);
    await _client.from('profiles').update({'status': 'disabled'}).eq('id', uid);

    // If the Edge Function is deployed, remove the Auth user too. If it is not
    // deployed yet, the role removal above is enough to block dashboard access.
    try {
      await _invokeAdminFunction({
        'action': 'delete_user',
        'uid': uid,
        'role': role,
      });
    } on AdminServiceException {
      // Keep the local revoke result; the UI should not fail because the secure
      // server-side cleanup has not been deployed yet.
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _client.auth.resetPasswordForEmail(email.trim());
  }

  Future<void> updateFederationEmployeePassword({
    required String uid,
    required String password,
  }) {
    return _updateManagedEmployeePassword(
      uid: uid,
      password: password,
      role: 'federation_editor',
    );
  }

  Future<void> updateClubEmployeePassword({
    required String uid,
    required String password,
  }) {
    return _updateManagedEmployeePassword(
      uid: uid,
      password: password,
      role: 'club_editor',
    );
  }

  Future<void> updateCommitteeEmployeePassword({
    required String uid,
    required String password,
  }) {
    return _updateManagedEmployeePassword(
      uid: uid,
      password: password,
      role: 'committee_editor',
    );
  }

  Future<void> _updateManagedEmployeePassword({
    required String uid,
    required String password,
    required String role,
  }) async {
    if (password.length < 6) {
      throw const AdminServiceException(
        'كلمة المرور يجب أن تكون 6 أحرف أو أكثر',
      );
    }

    await _invokeAdminFunction({
      'action': 'update_password',
      'uid': uid,
      'role': role,
      'password': password,
    });
  }

  Future<String> createFederationEmployee({
    required String email,
    required String password,
    required String displayName,
    required String federationId,
  }) {
    return _createScopedEmployee(
      email: email,
      password: password,
      displayName: displayName,
      role: 'federation_editor',
      scope: 'federation',
      federationId: federationId,
    );
  }

  Future<String> createClubEmployee({
    required String email,
    required String password,
    required String displayName,
    required String clubId,
  }) {
    return _createScopedEmployee(
      email: email,
      password: password,
      displayName: displayName,
      role: 'club_editor',
      scope: 'club',
      clubId: clubId,
    );
  }

  Future<String> createCommitteeEmployee({
    required String email,
    required String password,
    required String displayName,
    required String committeeId,
  }) {
    return _createScopedEmployee(
      email: email,
      password: password,
      displayName: displayName,
      role: 'committee_editor',
      scope: 'committee',
      committeeId: committeeId,
    );
  }

  Future<String> _createScopedEmployee({
    required String email,
    required String password,
    required String displayName,
    required String role,
    required String scope,
    String? federationId,
    String? clubId,
    String? committeeId,
  }) async {
    final cleanEmail = email.trim();
    final cleanName = displayName.trim();
    if (password.length < 6) {
      throw const AdminServiceException(
        'كلمة المرور يجب أن تكون 6 أحرف أو أكثر',
      );
    }

    final createClient = SupabaseClient(
      SupabaseOptions.url,
      SupabaseOptions.publishableKey,
    );
    final response = await createClient.auth.signUp(
      email: cleanEmail,
      password: password,
      data: {'display_name': cleanName},
    );

    final user = response.user;
    if (user == null) {
      throw const AdminServiceException('تعذر إنشاء حساب الموظف');
    }

    await _client.from('profiles').upsert({
      'id': user.id,
      'display_name': cleanName,
      'email': cleanEmail,
      'status': 'approved',
    });

    await _ensureRoleAssignment(
      profileId: user.id,
      role: role,
      scope: scope,
      federationId: federationId,
      clubId: clubId,
      committeeId: committeeId,
    );

    return user.id;
  }

  Future<AdminDocumentSnapshot> getRoleProfile(String uid, String role) async {
    final row = await _client
        .from('athlete_profiles')
        .select(
          '*, profiles(*), federations(title), clubs(title), travel_documents(*), medical_records(*), experience_entries(*), achievements(*)',
        )
        .eq('profile_id', uid)
        .maybeSingle();
    return AdminDocumentSnapshot(uid, _athleteData(row));
  }

  Future<void> updateUserProfile({
    required String uid,
    required String requestId,
    required Map<String, dynamic> updates,
  }) async {
    final fullName = updates['fullName']?.toString().trim() ?? '';
    final phone = updates['phone']?.toString().trim() ?? '';
    final civilId = updates['civilId']?.toString().trim() ?? '';
    final federationName = updates['federationName']?.toString().trim() ?? '';
    final clubName = updates['clubName']?.toString().trim() ?? '';
    final sportJob = updates['sportJob']?.toString().trim() ?? '';
    final healthInfo =
        (updates['healthInfo'] as Map?)?.cast<String, dynamic>() ?? {};
    final travelInfo =
        (updates['travelInfo'] as Map?)?.cast<String, dynamic>() ?? {};
    final experienceSummary = updates['experienceSummary'] is List
        ? updates['experienceSummary'] as List
        : const [];
    final achievements = updates['achievements'] is List
        ? updates['achievements'] as List
        : const [];
    final documents =
        (updates['documents'] as Map?)?.cast<String, dynamic>() ?? {};
    final federationId = await _idByTitle(
      table: 'federations',
      title: federationName,
    );
    final clubId = await _idByTitle(table: 'clubs', title: clubName);

    await _client
        .from('profiles')
        .update({'display_name': fullName, 'phone': phone, 'civil_id': civilId})
        .eq('id', uid);

    final existing = await _client
        .from('athlete_profiles')
        .select('extra_info')
        .eq('profile_id', uid)
        .maybeSingle();
    final extraInfo =
        (existing?['extra_info'] as Map?)?.cast<String, dynamic>() ?? {};
    final sportInfo =
        (extraInfo['sportInfo'] as Map?)?.cast<String, dynamic>() ?? {};

    await _client
        .from('athlete_profiles')
        .update({
          'full_name': fullName,
          'gender': updates['gender']?.toString().trim() ?? '',
          'birth_date': _dateOrNull(updates['birthDate']),
          'age_group': updates['ageGroup']?.toString().trim() ?? '',
          'is_minor': updates['isMinor'] == true,
          'nationality': updates['nationality']?.toString().trim() ?? '',
          'education': updates['education']?.toString().trim() ?? '',
          'workplace': updates['workplace']?.toString().trim() ?? '',
          'sport_type': updates['sportType']?.toString().trim() ?? '',
          'sport_job': sportJob,
          if (federationId != null) 'federation_id': federationId,
          if (clubId != null) 'club_id': clubId,
          'contact_info': updates['contactInfo'] ?? {},
          'data_declaration_accepted':
              updates['dataDeclarationAccepted'] == true,
          'extra_info': {
            ...extraInfo,
            'sportInfo': {
              ...sportInfo,
              'sportType': updates['sportType']?.toString().trim() ?? '',
              'federationName': federationName,
              'clubName': clubName,
              'sportJob': sportJob,
              'experienceSummary': experienceSummary,
              'sportsNotes': updates['sportsNotes']?.toString().trim() ?? '',
              'roleExperience':
                  updates['roleExperience']?.toString().trim() ?? '',
              'trainingExperience':
                  updates['trainingExperience']?.toString().trim() ?? '',
              'trainedPlayers':
                  updates['trainedPlayers']?.toString().trim() ?? '',
              'achievements': achievements,
              'hasCriminalRecord': updates['hasCriminalRecord'] == true,
              'criminalRecordDetails':
                  updates['criminalRecordDetails']?.toString().trim() ?? '',
            },
            'documents': documents,
          },
        })
        .eq('profile_id', uid);

    await _replaceExperience(uid, experienceSummary);
    await _replaceAchievements(uid, achievements);
    await _client
        .from('medical_records')
        .upsert(_medicalRecord(uid, healthInfo));
    await _client
        .from('travel_documents')
        .upsert(_travelDocuments(uid, travelInfo));
    await _replaceDocumentRows(uid, documents);

    await _client
        .from('registration_requests')
        .update({
          'submitted_summary': {
            'fullName': fullName,
            'civilId': civilId,
            'phone': phone,
            'email': updates['email']?.toString().trim() ?? '',
            'sportType': updates['sportType']?.toString().trim() ?? '',
            'federationName': federationName,
            'clubName': clubName,
            'federationId': federationId,
            'clubId': clubId,
          },
        })
        .eq('id', requestId);
  }

  Future<void> approveRequest({
    required String requestId,
    required String uid,
    required String role,
  }) {
    return _updateRequestStatus(
      requestId: requestId,
      uid: uid,
      role: role,
      status: 'approved',
    );
  }

  Future<void> rejectRequest({
    required String requestId,
    required String uid,
    required String role,
  }) {
    return _updateRequestStatus(
      requestId: requestId,
      uid: uid,
      role: role,
      status: 'rejected',
    );
  }

  Future<void> _updateRequestStatus({
    required String requestId,
    required String uid,
    required String role,
    required String status,
  }) async {
    await _client
        .from('registration_requests')
        .update({
          'status': status,
          'reviewed_by': _client.auth.currentUser?.id,
          'reviewed_at': DateTime.now().toIso8601String(),
        })
        .eq('id', requestId);

    await _client.from('profiles').update({'status': status}).eq('id', uid);
    await _client
        .from('athlete_profiles')
        .update({'status': status})
        .eq('profile_id', uid);

    if (status == 'approved') {
      await _ensureRoleAssignment(profileId: uid, role: role, scope: 'global');
    } else {
      await _client
          .from('role_assignments')
          .delete()
          .eq('profile_id', uid)
          .eq('role', role);
    }
  }

  Future<void> _invokeAdminFunction(Map<String, dynamic> body) async {
    try {
      await _client.functions.invoke('admin-manage-user', body: body);
    } on FunctionException catch (error) {
      throw AdminServiceException(_functionMessage(error));
    } catch (_) {
      throw const AdminServiceException(
        'العملية تحتاج تفعيل Supabase Edge Function الخاصة بالأدمن.',
      );
    }
  }

  Future<void> _ensureRoleAssignment({
    required String profileId,
    required String role,
    required String scope,
    String? federationId,
    String? clubId,
    String? committeeId,
  }) async {
    var query = _client
        .from('role_assignments')
        .select('id')
        .eq('profile_id', profileId)
        .eq('role', role)
        .eq('scope', scope);
    if (federationId != null) {
      query = query.eq('federation_id', federationId);
    }
    if (clubId != null) {
      query = query.eq('club_id', clubId);
    }
    if (committeeId != null) {
      query = query.eq('committee_id', committeeId);
    }
    final existing = await query.maybeSingle();
    if (existing != null) return;

    await _client.from('role_assignments').insert({
      'profile_id': profileId,
      'role': role,
      'scope': scope,
      'federation_id': federationId,
      'club_id': clubId,
      'committee_id': committeeId,
    });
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

  Future<void> _replaceExperience(String uid, List<dynamic> entries) async {
    await _client.from('experience_entries').delete().eq('profile_id', uid);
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

  Future<void> _replaceAchievements(String uid, List<dynamic> entries) async {
    await _client.from('achievements').delete().eq('profile_id', uid);
    final rows = <Map<String, dynamic>>[];
    for (final entry in entries) {
      if (entry is! Map) continue;
      final championshipName =
          entry['championshipName']?.toString().trim() ?? '';
      if (championshipName.isEmpty) continue;
      rows.add({
        'profile_id': uid,
        'championship_name': championshipName,
        'year': _intOrNull(entry['year']),
        'award': entry['award']?.toString() ?? '',
        'notes': entry['notes']?.toString() ?? '',
      });
    }
    if (rows.isNotEmpty) {
      await _client.from('achievements').insert(rows);
    }
  }

  Future<void> _replaceDocumentRows(
    String uid,
    Map<String, dynamic> documents,
  ) async {
    await _client.from('documents').delete().eq('profile_id', uid);
    final rows = <Map<String, dynamic>>[];

    for (final entry in documents.entries) {
      final value = entry.value;
      if (value is String && value.trim().isNotEmpty) {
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

  Map<String, dynamic> _medicalRecord(String uid, Map<String, dynamic> health) {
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
      'injury_date': _dateOrNull(health['injuryDate']),
      'had_doping_penalty': health['hadDopingPenalty'] == true,
      'doping_penalty_details':
          health['dopingPenaltyDetails']?.toString() ?? '',
    };
  }

  Map<String, dynamic> _travelDocuments(
    String uid,
    Map<String, dynamic> travel,
  ) {
    return {
      'profile_id': uid,
      'passport_number': travel['passportNumber']?.toString() ?? '',
      'passport_expiry': _dateOrNull(travel['passportExpiry']),
      'policy_number': travel['policyNumber']?.toString() ?? '',
      'policy_expiry': _dateOrNull(travel['policyExpiry']),
      'travel_insurance_number':
          travel['travelInsuranceNumber']?.toString() ?? '',
      'travel_insurance_expiry': _dateOrNull(travel['travelInsuranceExpiry']),
      'visa_number': travel['visaNumber']?.toString() ?? '',
      'visa_expiry': _dateOrNull(travel['visaExpiry']),
    };
  }

  Map<String, dynamic> _registrationRequestData(Map<String, dynamic> row) {
    final summary = (row['submitted_summary'] as Map?) ?? {};
    return {
      'uid': row['profile_id']?.toString() ?? '',
      'role': row['requested_type']?.toString() ?? '',
      'status': row['status']?.toString() ?? '',
      'submittedData': summary.cast<String, dynamic>(),
    };
  }

  AdminDocumentSnapshot _registrationRequestDoc(Map<String, dynamic> row) {
    return AdminDocumentSnapshot(
      row['id']?.toString() ?? '',
      _registrationRequestData(row),
    );
  }

  Map<String, dynamic> _profileData(Map<String, dynamic>? row) {
    if (row == null) return {};
    return {
      'uid': row['id']?.toString() ?? '',
      'displayName': row['display_name']?.toString() ?? '',
      'email': row['email']?.toString() ?? '',
      'phone': row['phone']?.toString() ?? '',
      'civilId': row['civil_id']?.toString() ?? '',
      'status': row['status']?.toString() ?? '',
    };
  }

  Map<String, dynamic> _athleteData(Map<String, dynamic>? row) {
    if (row == null) return {};
    final profile = (row['profiles'] as Map?)?.cast<String, dynamic>() ?? {};
    final extra = (row['extra_info'] as Map?)?.cast<String, dynamic>() ?? {};
    final contactInfo =
        (row['contact_info'] as Map?)?.cast<String, dynamic>() ?? {};
    final documents =
        (extra['documents'] as Map?)?.cast<String, dynamic>() ?? {};
    final sportInfo =
        (extra['sportInfo'] as Map?)?.cast<String, dynamic>() ?? {};
    final federation =
        (row['federations'] as Map?)?.cast<String, dynamic>() ?? {};
    final club = (row['clubs'] as Map?)?.cast<String, dynamic>() ?? {};
    final medicalRecord = _firstRelated(row['medical_records']);
    final travelDocument = _firstRelated(row['travel_documents']);
    final experiences = _relatedList(row['experience_entries'])
      ..sort((a, b) {
        final aOrder = _intOrNull(a['sort_order']) ?? 0;
        final bOrder = _intOrNull(b['sort_order']) ?? 0;
        return aOrder.compareTo(bOrder);
      });
    final achievementRows = _relatedList(row['achievements']);
    return {
      'fullName': row['full_name']?.toString() ?? '',
      'email': profile['email']?.toString() ?? '',
      'phone': profile['phone']?.toString() ?? '',
      'civilId': profile['civil_id']?.toString() ?? '',
      'gender': row['gender']?.toString() ?? '',
      'birthDate': row['birth_date']?.toString() ?? '',
      'ageGroup': row['age_group']?.toString() ?? '',
      'isMinor': row['is_minor'] == true,
      'nationality': row['nationality']?.toString() ?? '',
      'education': row['education']?.toString() ?? '',
      'workplace': row['workplace']?.toString() ?? '',
      'sportType': row['sport_type']?.toString().isNotEmpty == true
          ? row['sport_type'].toString()
          : sportInfo['sportType']?.toString() ?? '',
      'federationName': federation['title']?.toString().isNotEmpty == true
          ? federation['title'].toString()
          : sportInfo['federationName']?.toString() ?? '',
      'clubName': club['title']?.toString().isNotEmpty == true
          ? club['title'].toString()
          : sportInfo['clubName']?.toString() ?? '',
      'sportJob': row['sport_job']?.toString().isNotEmpty == true
          ? row['sport_job'].toString()
          : sportInfo['sportJob']?.toString() ?? '',
      'experienceSummary': experiences.isNotEmpty
          ? experiences
                .map(
                  (entry) => {
                    'sportName': entry['sport_name']?.toString() ?? '',
                    'clubName': '',
                    'fromYear': entry['from_year'],
                    'toYear': entry['to_year'],
                    'notes': entry['notes']?.toString() ?? '',
                  },
                )
                .toList()
          : sportInfo['experienceSummary'] ?? const [],
      'sportsNotes': sportInfo['sportsNotes']?.toString() ?? '',
      'roleExperience': sportInfo['roleExperience']?.toString() ?? '',
      'trainingExperience': sportInfo['trainingExperience']?.toString() ?? '',
      'trainedPlayers': sportInfo['trainedPlayers']?.toString() ?? '',
      'achievements': achievementRows.isNotEmpty
          ? achievementRows
                .map(
                  (entry) => {
                    'championshipName':
                        entry['championship_name']?.toString() ?? '',
                    'year': entry['year'],
                    'award': entry['award']?.toString() ?? '',
                    'notes': entry['notes']?.toString() ?? '',
                  },
                )
                .toList()
          : sportInfo['achievements'] ?? const [],
      'hasCriminalRecord': sportInfo['hasCriminalRecord'] == true,
      'criminalRecordDetails':
          sportInfo['criminalRecordDetails']?.toString() ?? '',
      'healthInfo': {
        'bloodType': medicalRecord['blood_type']?.toString() ?? '',
        'height': medicalRecord['height_cm']?.toString() ?? '',
        'weight': medicalRecord['weight_value']?.toString() ?? '',
        'weightUnit': medicalRecord['weight_unit']?.toString() ?? '',
        'hasAllergy': medicalRecord['has_allergy'] == true,
        'allergyDetails': medicalRecord['allergy_details']?.toString() ?? '',
        'hasChronicDisease': medicalRecord['has_chronic_disease'] == true,
        'chronicDiseaseDetails':
            medicalRecord['chronic_disease_details']?.toString() ?? '',
        'hadSurgery': medicalRecord['had_surgery'] == true,
        'surgeryDetails': medicalRecord['surgery_details']?.toString() ?? '',
        'hadInjury': medicalRecord['had_injury'] == true,
        'injuryName': medicalRecord['injury_name']?.toString() ?? '',
        'injuryDate': medicalRecord['injury_date']?.toString() ?? '',
        'hadDopingPenalty': medicalRecord['had_doping_penalty'] == true,
        'dopingPenaltyDetails':
            medicalRecord['doping_penalty_details']?.toString() ?? '',
      },
      'travelInfo': {
        'passportNumber': travelDocument['passport_number']?.toString() ?? '',
        'passportExpiry': travelDocument['passport_expiry']?.toString() ?? '',
        'policyNumber': travelDocument['policy_number']?.toString() ?? '',
        'policyExpiry': travelDocument['policy_expiry']?.toString() ?? '',
        'travelInsuranceNumber':
            travelDocument['travel_insurance_number']?.toString() ?? '',
        'travelInsuranceExpiry':
            travelDocument['travel_insurance_expiry']?.toString() ?? '',
        'visaNumber': travelDocument['visa_number']?.toString() ?? '',
        'visaExpiry': travelDocument['visa_expiry']?.toString() ?? '',
      },
      'contactInfo': contactInfo,
      'documents': documents,
      'dataDeclarationAccepted': row['data_declaration_accepted'] == true,
    };
  }

  String? _dateOrNull(dynamic value) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty) return null;
    return DateTime.tryParse(text)?.toIso8601String().split('T').first ?? text;
  }

  int? _intOrNull(dynamic value) {
    if (value == null) return null;
    return int.tryParse(value.toString());
  }

  num? _numOrNull(dynamic value) {
    if (value == null) return null;
    return num.tryParse(value.toString());
  }

  Map<String, dynamic> _firstRelated(dynamic value) {
    if (value is List && value.isNotEmpty && value.first is Map) {
      return (value.first as Map).cast<String, dynamic>();
    }
    if (value is Map) return value.cast<String, dynamic>();
    return {};
  }

  List<Map<String, dynamic>> _relatedList(dynamic value) {
    if (value is! List) return [];
    return [
      for (final item in value)
        if (item is Map) item.cast<String, dynamic>(),
    ];
  }

  String _functionMessage(FunctionException error) {
    final details = error.details;
    if (details is Map && details['message'] != null) {
      return details['message'].toString();
    }
    if (details is String && details.trim().isNotEmpty) {
      return details;
    }
    return switch (error.status) {
      401 => 'سجل دخولك كأدمن ثم أعد المحاولة',
      403 => 'هذه العملية للأدمن فقط',
      404 => 'لم يتم تفعيل دالة الأدمن في Supabase بعد',
      _ => 'تعذر تنفيذ العملية الإدارية',
    };
  }
}

class AdminQuerySnapshot {
  final List<AdminDocumentSnapshot> docs;

  const AdminQuerySnapshot(this.docs);
}

class AdminDocumentSnapshot {
  final String id;
  final Map<String, dynamic> _data;

  const AdminDocumentSnapshot(this.id, this._data);

  Map<String, dynamic> data() => _data;
}

class AdminServiceException implements Exception {
  final String message;

  const AdminServiceException(this.message);

  @override
  String toString() => message;
}

extension _StartWith<T> on Stream<T> {
  Stream<T> startWith(T value) async* {
    yield value;
    yield* this;
  }
}
