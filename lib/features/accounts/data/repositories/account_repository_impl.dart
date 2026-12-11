import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';
import '../datasources/account_local_datasource.dart';
import '../models/account_model.dart';

class AccountRepositoryImpl implements AccountRepository {
  const AccountRepositoryImpl(this._local);

  final AccountLocalDataSource _local;

  @override
  Future<List<Account>> getAccounts() async {
    final stored = await _local.readAccounts();
    return [const Account(id: Account.defaultId, name: 'Default'), ...stored];
  }

  @override
  Future<void> addAccount(Account account) async {
    final stored = await _local.readAccounts();
    stored.add(AccountModel.fromEntity(account));
    await _local.writeAccounts(stored);
  }

  @override
  Future<void> removeAccount(String id) async {
    final stored = await _local.readAccounts();
    stored.removeWhere((a) => a.id == id);
    await _local.writeAccounts(stored);
  }

  @override
  String? getActiveAccountId() => _local.readActiveId();

  @override
  Future<void> setActiveAccountId(String id) => _local.writeActiveId(id);
}
