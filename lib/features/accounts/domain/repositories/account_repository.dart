import '../entities/account.dart';

abstract interface class AccountRepository {
  Future<List<Account>> getAccounts();
  Future<void> addAccount(Account account);
  Future<void> removeAccount(String id);
  String? getActiveAccountId();
  Future<void> setActiveAccountId(String id);
}
