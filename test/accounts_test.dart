import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:clio/core/providers/core_providers.dart';
import 'package:clio/features/accounts/domain/entities/account.dart';
import 'package:clio/features/accounts/presentation/providers/accounts_notifier.dart';
import 'package:clio/features/sessions/presentation/providers/sessions_notifier.dart';

Future<ProviderContainer> _container() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('default account always exists and is active initially', () async {
    final container = await _container();
    final accounts = await container.read(accountsProvider.future);
    expect(accounts.single.id, Account.defaultId);
    expect(accounts.single.configDir, isNull);
    expect(container.read(activeAccountIdProvider), Account.defaultId);
  });

  test('a new account gets its own config dir and distinct names', () async {
    final container = await _container();
    final notifier = container.read(accountsProvider.notifier);
    final work = await notifier.addAccount(name: 'Work');
    final work2 = await notifier.addAccount(name: 'Work');
    expect(work.configDir, endsWith('/.claude-work'));
    expect(work2.configDir, endsWith('/.claude-work-2'));
  });

  test('sessions are pinned to the account active at creation', () async {
    final container = await _container();
    final work = await container
        .read(accountsProvider.notifier)
        .addAccount(name: 'Work', configDir: '/tmp/clio-work');
    await container.read(activeAccountIdProvider.notifier).select(work.id);

    final first = await container
        .read(sessionsProvider('p1').notifier)
        .create();
    expect(first.accountId, work.id);

    await container
        .read(activeAccountIdProvider.notifier)
        .select(Account.defaultId);
    final second = await container
        .read(sessionsProvider('p1').notifier)
        .create();
    expect(second.accountId, Account.defaultId);

    final accounts = await container.read(accountsProvider.future);
    expect(configDirFor(accounts, first.accountId), '/tmp/clio-work');
    expect(configDirFor(accounts, second.accountId), isNull);
  });

  test('removing the active account falls back to default', () async {
    final container = await _container();
    final work = await container
        .read(accountsProvider.notifier)
        .addAccount(name: 'Work');
    await container.read(activeAccountIdProvider.notifier).select(work.id);
    await container.read(accountsProvider.notifier).removeAccount(work.id);
    expect(container.read(activeAccountIdProvider), Account.defaultId);
    expect(container.read(activeAccountProvider)?.isDefault, isTrue);
  });
}
