import 'dart:convert';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/services/storage_service.dart';
import '../models/account_model.dart';

abstract interface class AccountLocalDataSource {
  Future<List<AccountModel>> readAccounts();
  Future<void> writeAccounts(List<AccountModel> accounts);
  String? readActiveId();
  Future<void> writeActiveId(String id);
}

class AccountLocalDataSourceImpl implements AccountLocalDataSource {
  const AccountLocalDataSourceImpl(this._store);

  final KeyValueStore _store;

  @override
  Future<List<AccountModel>> readAccounts() async {
    final raw = _store.getString(AppConstants.accountsStorageKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => AccountModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw StorageException('Failed to read accounts: $e');
    }
  }

  @override
  Future<void> writeAccounts(List<AccountModel> accounts) => _store.setString(
    AppConstants.accountsStorageKey,
    jsonEncode([for (final a in accounts) a.toJson()]),
  );

  @override
  String? readActiveId() =>
      _store.getString(AppConstants.activeAccountStorageKey);

  @override
  Future<void> writeActiveId(String id) =>
      _store.setString(AppConstants.activeAccountStorageKey, id);
}
