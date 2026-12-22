import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:clio/l10n/app_localizations.dart';

import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/account.dart';
import '../providers/accounts_notifier.dart';
import 'add_account_dialog.dart';

class AccountSwitcher extends ConsumerWidget {
  const AccountSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final active = ref.watch(activeAccountProvider);
    if (active == null) return const SizedBox.shrink();

    return Builder(
      builder: (tileContext) => Tooltip(
        message: l10n.accountSwitchHint,
        child: InkWell(
          onTap: () => _openMenu(tileContext, ref, l10n),
          child: Padding(
            padding: const .symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(
                  Icons.account_circle_outlined,
                  size: 16,
                  color: context.colors.textSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _label(active, l10n),
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: AppTypography.tab.copyWith(
                      color: context.colors.textSubtle,
                    ),
                  ),
                ),
                Icon(
                  Icons.unfold_more,
                  size: 14,
                  color: context.colors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openMenu(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final accounts = ref.read(accountsProvider).value ?? const <Account>[];
    final activeId = ref.read(activeAccountIdProvider);
    final box = context.findRenderObject()! as RenderBox;
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final topLeft = box.localToGlobal(Offset.zero, ancestor: overlay);

    final choice = await showMenu<_Choice>(
      context: context,
      color: context.colors.surface,
      constraints: BoxConstraints(minWidth: box.size.width),
      position: RelativeRect.fromLTRB(
        topLeft.dx,
        topLeft.dy,
        overlay.size.width - topLeft.dx - box.size.width,
        overlay.size.height - topLeft.dy,
      ),
      items: [
        for (final account in accounts)
          PopupMenuItem(
            value: _Choice.select(account.id),
            height: 36,
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 14,
                  child: account.id == activeId
                      ? Icon(
                          Icons.check,
                          size: 14,
                          color: context.colors.accentGreen,
                        )
                      : null,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _label(account, l10n),
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: AppTypography.tab.copyWith(
                      color: context.colors.textSubtle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const PopupMenuDivider(height: 1),
        PopupMenuItem(
          value: const _Choice.add(),
          height: 36,
          child: Text(
            l10n.addAccount,
            style: AppTypography.tab.copyWith(color: context.colors.textSubtle),
          ),
        ),
        if (activeId != Account.defaultId)
          PopupMenuItem(
            value: _Choice.remove(activeId),
            height: 36,
            child: Text(
              l10n.removeAccount,
              style: AppTypography.tab.copyWith(
                color: context.colors.accentOrange,
              ),
            ),
          ),
      ],
    );
    if (choice == null || !context.mounted) return;

    switch (choice.kind) {
      case _Kind.select:
        await ref.read(activeAccountIdProvider.notifier).select(choice.id!);
      case _Kind.add:
        final input = await AddAccountDialog.show(context);
        if (input == null) return;
        final account = await ref
            .read(accountsProvider.notifier)
            .addAccount(name: input.name, configDir: input.configDir);
        await ref.read(activeAccountIdProvider.notifier).select(account.id);
      case _Kind.remove:
        Account? target;
        for (final a in accounts) {
          if (a.id == choice.id) target = a;
        }
        if (target == null) return;
        if (!await _confirmRemove(context, l10n, target.name)) return;
        await ref.read(accountsProvider.notifier).removeAccount(target.id);
    }
  }

  Future<bool> _confirmRemove(
    BuildContext context,
    AppLocalizations l10n,
    String name,
  ) async {
    final confirmed = await showAdaptiveDialog<bool>(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        backgroundColor: context.colors.surface,
        content: Text(l10n.removeAccountConfirm(name)),
        actions: [
          if (Platform.isMacOS) ...[
            CupertinoDialogAction(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            CupertinoDialogAction(
              onPressed: () => Navigator.of(context).pop(true),
              isDestructiveAction: true,
              child: Text(l10n.remove),
            ),
          ] else ...[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.remove),
            ),
          ],
        ],
      ),
    );
    return confirmed == true;
  }

  String _label(Account account, AppLocalizations l10n) =>
      account.isDefault ? l10n.defaultAccount : account.name;
}

enum _Kind { select, add, remove }

class _Choice {
  const _Choice.select(String this.id) : kind = _Kind.select;
  const _Choice.add() : kind = _Kind.add, id = null;
  const _Choice.remove(String this.id) : kind = _Kind.remove;

  final _Kind kind;
  final String? id;
}
