import 'package:supabase_flutter/supabase_flutter.dart';

class AccountDeletionService {
  final SupabaseClient _client;

  AccountDeletionService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Future<void> deleteCurrentAccount() async {
    try {
      await _client.functions.invoke(
        'admin-manage-user',
        body: {'action': 'delete_self'},
      );
      await _client.auth.signOut();
    } on FunctionException catch (error) {
      throw AccountDeletionException(_message(error));
    } catch (_) {
      throw const AccountDeletionException('تعذر حذف الحساب حالياً');
    }
  }

  String _message(FunctionException error) {
    final details = error.details;
    if (details is Map && details['message'] != null) {
      return details['message'].toString();
    }
    if (details is String && details.trim().isNotEmpty) return details;
    return switch (error.status) {
      401 => 'سجل دخولك ثم أعد المحاولة',
      403 => 'لا يمكن حذف هذا الحساب من هذه الصفحة',
      404 => 'لم يتم العثور على الحساب',
      _ => 'تعذر حذف الحساب حالياً',
    };
  }
}

class AccountDeletionException implements Exception {
  final String message;

  const AccountDeletionException(this.message);

  @override
  String toString() => message;
}
