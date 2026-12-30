abstract final class AppConstants {
  const AppConstants._();

  static const String projectsStorageKey = 'clio.projects';
  static const String sessionsStorageKeyPrefix = 'clio.sessions.';
  static const String selectedProjectStorageKey = 'clio.selected_project';
  static const String activeSessionStorageKeyPrefix = 'clio.active_session.';
  static const String sessionHistoryStorageKeyPrefix = 'clio.session_history.';

  static const String sidebarVisibleStorageKey = 'clio.sidebar_visible';

  static const String terminalFontSizeStorageKey = 'clio.terminal_font_size';

  static const String accountsStorageKey = 'clio.accounts';
  static const String activeAccountStorageKey = 'clio.active_account';

  static const String claudeExecutable = 'claude';

  static String sessionsStorageKey(String projectId) =>
      '$sessionsStorageKeyPrefix$projectId';

  static String activeSessionStorageKey(String projectId) =>
      '$activeSessionStorageKeyPrefix$projectId';

  static String sessionHistoryStorageKey(String projectId) =>
      '$sessionHistoryStorageKeyPrefix$projectId';
}
