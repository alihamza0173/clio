import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/account_local_datasource.dart';
import '../../data/repositories/account_repository_impl.dart';
import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';

part 'accounts_notifier.g.dart';

@riverpod
AccountRepository accountRepository(Ref ref) {
  return AccountRepositoryImpl(
    AccountLocalDataSourceImpl(ref.watch(storageServiceProvider)),
  );
}

String? configDirFor(List<Account> accounts, String? accountId) {
  if (accountId == null) return null;
  for (final a in accounts) {
    if (a.id == accountId) return a.configDir;
  }
  return null;
}

@riverpod
class AccountsNotifier extends _$AccountsNotifier {
  @override
  Future<List<Account>> build() =>
      ref.watch(accountRepositoryProvider).getAccounts();

  Future<Account> addAccount({required String name, String? configDir}) async {
    final account = Account(
      id: ref.read(uuidServiceProvider).v4(),
      name: name,
      configDir: configDir ?? await _freshConfigDir(name),
    );
    await ref.read(accountRepositoryProvider).addAccount(account);
    ref.invalidateSelf();
    await future;
    return account;
  }

  Future<void> removeAccount(String id) async {
    if (id == Account.defaultId) return;
    final wasActive = ref.read(activeAccountIdProvider) == id;
    await ref.read(accountRepositoryProvider).removeAccount(id);
    if (wasActive) {
      await ref
          .read(activeAccountIdProvider.notifier)
          .select(Account.defaultId);
    }
    ref.invalidateSelf();
    await future;
  }

  Future<String> _freshConfigDir(String name) async {
    final home = ref.read(shellEnvServiceProvider).homeDirectory();
    final slug = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final base = '$home/.claude-${slug.isEmpty ? 'account' : slug}';
    final taken = {
      for (final a in await future)
        if (a.configDir != null) a.configDir,
    };
    var candidate = base;
    var n = 2;
    while (taken.contains(candidate)) {
      candidate = '$base-$n';
      n++;
    }
    return candidate;
  }
}

@riverpod
class ActiveAccountId extends _$ActiveAccountId {
  @override
  String build() =>
      ref.read(accountRepositoryProvider).getActiveAccountId() ??
      Account.defaultId;

  Future<void> select(String id) {
    state = id;
    return ref.read(accountRepositoryProvider).setActiveAccountId(id);
  }
}

@riverpod
Account? activeAccount(Ref ref) {
  final accounts = ref.watch(accountsProvider).value;
  if (accounts == null) return null;
  final id = ref.watch(activeAccountIdProvider);
  for (final a in accounts) {
    if (a.id == id) return a;
  }
  return accounts.first;
}
