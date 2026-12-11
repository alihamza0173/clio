import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';

import 'package:clio/l10n/app_localizations.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_dialog_shell.dart';

typedef NewAccountInput = ({String name, String? configDir});

class AddAccountDialog extends StatefulWidget {
  const AddAccountDialog({super.key});

  static Future<NewAccountInput?> show(BuildContext context) =>
      showDialog<NewAccountInput>(
        context: context,
        builder: (_) => const AddAccountDialog(),
      );

  @override
  State<AddAccountDialog> createState() => _AddAccountDialogState();
}

class _AddAccountDialogState extends State<AddAccountDialog> {
  final _name = TextEditingController();
  String? _configDir;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid => _name.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppDialogShell(
      title: l10n.addAccount,
      subtitle: l10n.addAccountSubtitle,
      width: 420,
      footer: Padding(
        padding: const .fromLTRB(12, 8, 12, 8),
        child: Row(
          children: [
            TextButton.icon(
              onPressed: _pickFolder,
              icon: const Icon(
                Icons.folder_open,
                size: 14,
                color: AppColors.primary,
              ),
              label: Text(
                l10n.chooseFolder,
                style: const TextStyle(
                  color: AppColors.textSubtle,
                  fontSize: 12,
                ),
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                l10n.cancel,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ),
            TextButton(
              onPressed: _valid ? _submit : null,
              child: Text(l10n.add, style: const TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
      child: Padding(
        padding: const .all(16),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              style: AppTypography.tab.copyWith(color: AppColors.textPrimary),
              decoration: InputDecoration(hintText: l10n.accountNameHint),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) {
                if (_valid) _submit();
              },
            ),
            if (_configDir != null) ...[
              const SizedBox(height: 10),
              Text(
                _configDir!,
                maxLines: 2,
                overflow: .ellipsis,
                style: AppTypography.label,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _pickFolder() async {
    final path = await getDirectoryPath();
    if (path == null || !mounted) return;
    setState(() => _configDir = path);
  }

  void _submit() => Navigator.of(
    context,
  ).pop((name: _name.text.trim(), configDir: _configDir));
}
