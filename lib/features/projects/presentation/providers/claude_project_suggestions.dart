import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/services/claude_session_service.dart';
import '../../../accounts/presentation/providers/accounts_notifier.dart';

part 'claude_project_suggestions.g.dart';

/// Folders the user has already run claude in, offered when adding a project.
@riverpod
Future<List<ClaudeProjectSummary>> claudeProjectSuggestions(Ref ref) {
  final account = ref.watch(activeAccountProvider);
  return ref
      .read(claudeSessionServiceProvider)
      .discoverProjects(configDir: account?.configDir);
}
