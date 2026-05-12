import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRoutingService {
  final SupabaseClient? _client;

  AuthRoutingService({SupabaseClient? client})
    : _client = client ?? _safeClient();

  Stream<AuthState> get authStateChanges =>
      _client?.auth.onAuthStateChange ?? const Stream.empty();

  Future<UserRoleSession> signIn({
    required String email,
    required String password,
  }) async {
    final client = _requireClient();
    final response = await client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );

    final uid = response.user?.id;
    if (uid == null) {
      throw const AuthRoutingException('تعذر قراءة بيانات الحساب');
    }

    return _sessionForUser(uid: uid, fallbackEmail: email);
  }

  Future<UserRoleSession?> currentSession() async {
    final client = _client;
    if (client == null) return null;
    final user = client.auth.currentUser;
    if (user == null) return null;
    return _sessionForUser(uid: user.id, fallbackEmail: user.email ?? '');
  }

  Future<UserRoleSession> _sessionForUser({
    required String uid,
    required String fallbackEmail,
  }) async {
    final client = _requireClient();
    final profile = await client
        .from('profiles')
        .select('id,display_name,email,status')
        .eq('id', uid)
        .maybeSingle();

    if (profile == null) {
      await client.auth.signOut();
      throw const AuthRoutingException('لا يوجد ملف مستخدم لهذا الحساب');
    }

    final roles = await _loadRoleAssignments(client, uid);
    final roleData = _preferredRole(roles);
    final scope = UserScope.fromRoleAssignment(roleData);

    return UserRoleSession(
      uid: uid,
      role: roleData?['role']?.toString() ?? 'visitor',
      status: profile['status']?.toString() ?? 'pending',
      displayName: profile['display_name']?.toString() ?? '',
      email: profile['email']?.toString() ?? fallbackEmail,
      scopeType: scope.type,
      scopeId: scope.id,
    );
  }

  Future<List<dynamic>> _loadRoleAssignments(
    SupabaseClient client,
    String uid,
  ) async {
    try {
      return await client
          .from('role_assignments')
          .select('role,scope,federation_id,club_id,committee_id')
          .eq('profile_id', uid);
    } catch (_) {
      return client
          .from('role_assignments')
          .select('role,scope,federation_id,club_id')
          .eq('profile_id', uid);
    }
  }

  Map<String, dynamic>? _preferredRole(List<dynamic> roles) {
    if (roles.isEmpty) return null;

    const priority = [
      'admin',
      'federation_editor',
      'club_editor',
      'committee_editor',
      'player',
      'coach',
      'referee',
      'club_admin',
      'visitor',
    ];

    Map<String, dynamic>? selected;
    var selectedIndex = priority.length;

    for (final role in roles) {
      if (role is! Map) continue;
      final normalized = Map<String, dynamic>.from(role);
      final index = priority.indexOf(normalized['role']?.toString() ?? '');
      final effectiveIndex = index == -1 ? priority.length : index;
      if (effectiveIndex < selectedIndex) {
        selected = normalized;
        selectedIndex = effectiveIndex;
      }
    }

    return selected;
  }

  Future<void> signOut() {
    return _requireClient().auth.signOut();
  }

  static SupabaseClient? _safeClient() {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  SupabaseClient _requireClient() {
    final client = _client;
    if (client == null) {
      throw const AuthRoutingException('لم يتم تهيئة Supabase بعد');
    }
    return client;
  }
}

class UserScope {
  final String type;
  final String id;

  const UserScope({required this.type, required this.id});

  factory UserScope.fromValue(dynamic value) {
    if (value is Map) {
      return UserScope(
        type: value['type']?.toString() ?? '',
        id: value['id']?.toString() ?? '',
      );
    }

    if (value is String && value.trim().isNotEmpty) {
      return UserScope(type: 'federation', id: value.trim());
    }

    return const UserScope(type: '', id: '');
  }

  factory UserScope.fromRoleAssignment(Map<String, dynamic>? value) {
    if (value == null) return const UserScope(type: '', id: '');

    final scope = value['scope']?.toString() ?? '';
    if (scope == 'federation') {
      return UserScope(
        type: 'federation',
        id: value['federation_id']?.toString() ?? '',
      );
    }
    if (scope == 'club') {
      return UserScope(type: 'club', id: value['club_id']?.toString() ?? '');
    }
    if (scope == 'committee') {
      return UserScope(
        type: 'committee',
        id: value['committee_id']?.toString() ?? '',
      );
    }

    return const UserScope(type: '', id: '');
  }
}

class UserRoleSession {
  final String uid;
  final String role;
  final String status;
  final String displayName;
  final String email;
  final String scopeType;
  final String scopeId;

  const UserRoleSession({
    required this.uid,
    required this.role,
    required this.status,
    required this.displayName,
    required this.email,
    this.scopeType = '',
    this.scopeId = '',
  });
}

class AuthRoutingException implements Exception {
  final String message;

  const AuthRoutingException(this.message);

  @override
  String toString() => message;
}
