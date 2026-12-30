import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:clio/core/providers/core_providers.dart';
import 'package:clio/core/services/claude_session_service.dart';
import 'package:clio/core/theme/app_theme.dart';
import 'package:clio/features/sessions/domain/entities/session.dart';
import 'package:clio/features/sessions/presentation/providers/sessions_notifier.dart';
import 'package:clio/features/sessions/presentation/providers/terminal_controller.dart';
import 'package:clio/features/sessions/presentation/widgets/session_tab_bar.dart';
import 'package:clio/l10n/app_localizations.dart' show AppLocalizations;

/// Widget tests run under fake async, where real `dart:io` futures never
/// complete — so the tab bar reads canned history instead of `~/.claude`.
class _FakeClaudeSessionService extends ClaudeSessionService {
  const _FakeClaudeSessionService();

  @override
  Future<List<ClaudeProjectSummary>> discoverProjects({
    String? configDir,
  }) async => const [];

  @override
  Future<List<ClaudeChatSummary>> discoverChats(
    String projectPath, {
    String? configDir,
  }) async => const [];

  @override
  Future<String?> readTitle({
    required String projectPath,
    required String sessionId,
    String? configDir,
  }) async => null;
}

Future<ProviderContainer> _container() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  return ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      claudeSessionServiceProvider.overrideWithValue(
        const _FakeClaudeSessionService(),
      ),
    ],
  );
}

Widget _host(ProviderContainer container, Widget child) =>
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );

Future<List<Session>> _seed(ProviderContainer container, int count) async {
  final notifier = container.read(sessionsProvider('p1').notifier);
  final created = <Session>[];
  for (var i = 0; i < count; i++) {
    created.add(await notifier.create(title: 'tab${i + 1}'));
  }
  return created;
}

/// Tabs render in session order, so the nth close icon closes the nth tab.
Finder _closeButtonAt(int index) => find.byIcon(Icons.close).at(index);

void main() {
  testWidgets('closing a tab removes it and disposes its terminal', (
    tester,
  ) async {
    final container = await _container();
    addTearDown(container.dispose);
    final sessions = await _seed(container, 2);
    final doomed = sessions.first;

    await tester.pumpWidget(
      _host(container, const SessionTabBar(projectId: 'p1')),
    );
    await tester.pumpAndSettle();

    final bridge = container.read(terminalControllerProvider('p1', doomed.id));

    await tester.tap(_closeButtonAt(0));
    await tester.pumpAndSettle();

    expect(container.read(sessionsProvider('p1')).value!.map((s) => s.id), [
      sessions[1].id,
    ], reason: 'the closed session must be gone from the list');
    expect(
      identical(
        container.read(terminalControllerProvider('p1', doomed.id)),
        bridge,
      ),
      false,
      reason:
          'the keepAlive controller must have been invalidated, so its '
          'onDispose ran and killed the pty',
    );
    expect(find.text('tab1'), findsNothing);
    expect(find.text('tab2'), findsOneWidget);
  });

  testWidgets('closing a background tab leaves the active one selected', (
    tester,
  ) async {
    final container = await _container();
    addTearDown(container.dispose);
    final sessions = await _seed(container, 3);
    container
        .read(activeSessionIdProvider('p1').notifier)
        .select(sessions.last.id);

    await tester.pumpWidget(
      _host(container, const SessionTabBar(projectId: 'p1')),
    );
    await tester.pumpAndSettle();

    await tester.tap(_closeButtonAt(0));
    await tester.pumpAndSettle();

    expect(container.read(activeSessionIdProvider('p1')), sessions.last.id);
  });

  testWidgets('closing the active tab returns to the last opened one', (
    tester,
  ) async {
    final container = await _container();
    addTearDown(container.dispose);
    final sessions = await _seed(container, 3);
    final active = container.read(activeSessionIdProvider('p1').notifier);
    active.select(sessions[0].id);
    active.select(sessions[2].id);
    active.select(sessions[1].id);

    await tester.pumpWidget(
      _host(container, const SessionTabBar(projectId: 'p1')),
    );
    await tester.pumpAndSettle();

    await tester.tap(_closeButtonAt(1));
    await tester.pumpAndSettle();

    expect(container.read(activeSessionIdProvider('p1')), sessions[2].id);
  });

  testWidgets('without history, closing selects the neighbouring tab', (
    tester,
  ) async {
    final container = await _container();
    addTearDown(container.dispose);
    final sessions = await _seed(container, 3);
    container
        .read(activeSessionIdProvider('p1').notifier)
        .select(sessions[2].id);

    await tester.pumpWidget(
      _host(container, const SessionTabBar(projectId: 'p1')),
    );
    await tester.pumpAndSettle();

    await tester.tap(_closeButtonAt(2));
    await tester.pumpAndSettle();

    expect(container.read(activeSessionIdProvider('p1')), sessions[1].id);
  });

  testWidgets('dragging the last tab to the front persists the new order', (
    tester,
  ) async {
    final container = await _container();
    addTearDown(container.dispose);
    final sessions = await _seed(container, 3);

    await tester.pumpWidget(
      _host(container, const SessionTabBar(projectId: 'p1')),
    );
    await tester.pumpAndSettle();

    final from = tester.getCenter(find.text('tab3'));
    final to = tester.getTopLeft(find.text('tab1'));
    final gesture = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 1; i <= 10; i++) {
      await gesture.moveTo(
        Offset.lerp(from, Offset(to.dx - 20, from.dy), i / 10)!,
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    final expected = [sessions[2].id, sessions[0].id, sessions[1].id];
    expect(
      container.read(sessionsProvider('p1')).value!.map((s) => s.id),
      expected,
    );
    container.invalidate(sessionsProvider('p1'));
    final reloaded = await container.read(sessionsProvider('p1').future);
    expect(reloaded.map((s) => s.id), expected);
    expect(container.read(activeSessionIdProvider('p1')), sessions[2].id);
  });
}
