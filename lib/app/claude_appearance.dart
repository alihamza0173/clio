import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/providers/core_providers.dart';
import '../features/accounts/presentation/providers/accounts_notifier.dart';
import '../features/projects/presentation/providers/projects_notifier.dart';
import '../features/sessions/domain/entities/session.dart';
import '../features/sessions/presentation/providers/sessions_notifier.dart';

part 'claude_appearance.g.dart';

/// Follows the `/theme` of the account behind the visible session, so the app
/// chrome always matches the colors claude is painting with.
@riverpod
class ClaudeAppearance extends _$ClaudeAppearance {
  @override
  Brightness build() {
    final accounts = ref.watch(accountsProvider).value ?? const [];
    var accountId = ref.watch(activeAccountIdProvider);

    final projectId = ref.watch(selectedProjectIdProvider);
    if (projectId != null) {
      final sessions =
          ref.watch(sessionsProvider(projectId)).value ?? const <Session>[];
      final activeId = ref.watch(activeSessionIdProvider(projectId));
      if (sessions.isNotEmpty) {
        var visible = sessions.first;
        for (final s in sessions) {
          if (s.id == activeId) visible = s;
        }
        accountId = visible.accountId ?? '';
      }
    }

    final configDir =
        configDirFor(accounts, accountId) ??
        Platform.environment['CLAUDE_CONFIG_DIR'] ??
        '${ref.watch(shellEnvServiceProvider).homeDirectory()}/.claude';
    final service = ref.watch(claudeThemeServiceProvider);
    Brightness read() =>
        service.readBrightness(configDir) ??
        PlatformDispatcher.instance.platformBrightness;

    // Polled rather than watched: claude may replace the file atomically.
    final timer = Timer.periodic(const Duration(seconds: 1), (_) {
      state = read();
    });
    ref.onDispose(timer.cancel);
    return read();
  }
}
