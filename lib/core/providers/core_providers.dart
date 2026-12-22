import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/claude_hook_server.dart';
import '../services/claude_session_service.dart';
import '../services/claude_theme_service.dart';
import '../services/process_service.dart';
import '../services/pty_service.dart';
import '../services/shell_env_service.dart';
import '../services/storage_service.dart';
import '../services/url_launcher_service.dart';
import '../services/uuid_service.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main().',
  ),
);

final storageServiceProvider = Provider<KeyValueStore>(
  (ref) => SharedPreferencesStore(ref.watch(sharedPreferencesProvider)),
);

final uuidServiceProvider = Provider<UuidService>((ref) => const UuidService());

final processServiceProvider = Provider<ProcessService>(
  (ref) => const ProcessService(),
);

final urlLauncherServiceProvider = Provider<UrlLauncherService>(
  (ref) => UrlLauncherService(ref.watch(processServiceProvider)),
);

final shellEnvServiceProvider = Provider<ShellEnvService>(
  (ref) => ShellEnvService(),
);

final ptyServiceProvider = Provider<PtyService>(
  (ref) => const FlutterPtyService(),
);

final claudeSessionServiceProvider = Provider<ClaudeSessionService>(
  (ref) => const ClaudeSessionService(),
);

final claudeThemeServiceProvider = Provider<ClaudeThemeService>(
  (ref) => const ClaudeThemeService(),
);

final claudeHookServerProvider = Provider<ClaudeHookServer>((ref) {
  final server = ClaudeHookServer();
  ref.onDispose(server.dispose);
  return server;
});
