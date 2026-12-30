import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:clio/l10n/app_localizations.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../projects/presentation/providers/sidebar_visibility.dart';
import '../../domain/entities/session.dart';
import '../providers/session_status.dart';
import '../providers/sessions_notifier.dart';
import '../providers/terminal_controller.dart';
import 'new_session_button.dart';
import 'resume_chat_button.dart';

class SessionTabBar extends ConsumerWidget {
  const SessionTabBar({
    super.key,
    required this.projectId,
    this.visible = true,
  });

  final String projectId;
  final bool visible;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions =
        ref.watch(sessionsProvider(projectId)).value ?? const <Session>[];
    final activeId = ref.watch(activeSessionIdProvider(projectId));
    final effectiveId = _effectiveId(sessions, activeId);

    return Container(
      height: 36,
      color: context.colors.surface,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.view_sidebar_outlined, size: 16),
            color: context.colors.textSecondary,
            splashRadius: 14,
            tooltip: AppLocalizations.of(context)
                .toggleSidebar(Platform.isMacOS ? '⌘B' : 'Ctrl+Shift+B'),
            onPressed: () => ref.read(sidebarVisibleProvider.notifier).toggle(),
          ),
          Expanded(
            child: ReorderableListView.builder(
              scrollDirection: Axis.horizontal,
              buildDefaultDragHandles: false,
              scrollCacheExtent: const ScrollCacheExtent.pixels(100000),
              proxyDecorator: (child, _, _) =>
                  Material(color: context.colors.background, child: child),
              onReorderStart: (index) => ref
                  .read(activeSessionIdProvider(projectId).notifier)
                  .select(sessions[index].id),
              onReorderItem: (oldIndex, newIndex) => ref
                  .read(sessionsProvider(projectId).notifier)
                  .reorder(oldIndex, newIndex),
              itemCount: sessions.length,
              itemBuilder: (context, index) {
                final session = sessions[index];
                return _SessionTab(
                  key: ValueKey(session.id),
                  index: index,
                  session: session,
                  active: session.id == effectiveId,
                  visible: visible,
                  onSelect: () => ref
                      .read(activeSessionIdProvider(projectId).notifier)
                      .select(session.id),
                  onClose: () => _close(ref, session.id),
                );
              },
            ),
          ),
          NewSessionButton(projectId: projectId),
          ResumeChatButton(projectId: projectId),
        ],
      ),
    );
  }

  String? _effectiveId(List<Session> sessions, String? activeId) {
    if (activeId != null && sessions.any((s) => s.id == activeId)) {
      return activeId;
    }
    return sessions.isNotEmpty ? sessions.first.id : null;
  }

  /// Drops the session from the list *before* invalidating its providers: while
  /// the tab is still mounted it watches `terminalControllerProvider`, so an
  /// early invalidate rebuilds the keepAlive controller underneath a live
  /// webview, handing it a fresh bridge that is wired to nothing.
  /// The container is captured up front because `ref` is unusable after the
  /// await once the tab bar has rebuilt without this tab.
  Future<void> _close(WidgetRef ref, String sessionId) async {
    final container = ProviderScope.containerOf(ref.context, listen: false);
    final sessions = container.read(sessionsProvider(projectId)).value;
    container
        .read(activeSessionIdProvider(projectId).notifier)
        .close(sessionId, sessions ?? const []);
    await container
        .read(sessionsProvider(projectId).notifier)
        .remove(sessionId);
    container.invalidate(terminalControllerProvider(projectId, sessionId));
    container.invalidate(sessionStatusProvider(projectId, sessionId));
  }
}

class _SessionTab extends ConsumerStatefulWidget {
  const _SessionTab({
    super.key,
    required this.index,
    required this.session,
    required this.active,
    required this.visible,
    required this.onSelect,
    required this.onClose,
  });

  final int index;
  final Session session;
  final bool active;
  final bool visible;
  final VoidCallback onSelect;
  final VoidCallback onClose;

  @override
  ConsumerState<_SessionTab> createState() => _SessionTabState();
}

class _SessionTabState extends ConsumerState<_SessionTab> {
  @override
  void initState() {
    super.initState();
    if (widget.active && widget.visible) _scheduleReveal();
  }

  @override
  void didUpdateWidget(_SessionTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active &&
        widget.visible &&
        (!oldWidget.active || !oldWidget.visible)) {
      _scheduleReveal();
    }
  }

  void _scheduleReveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  bool get active => widget.active;

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final status = ref.watch(
      sessionStatusProvider(session.projectId, session.id),
    );
    return GestureDetector(
      onTap: widget.onSelect,
      child: Container(
        decoration: BoxDecoration(
          color: active ? context.colors.background : Colors.transparent,
          border: Border(
            right: BorderSide(color: context.colors.border, width: 0.5),
          ),
        ),
        child: Stack(
          alignment: .center,
          children: [
            Row(
              mainAxisSize: .min,
              children: [
                ReorderableDragStartListener(
                  index: widget.index,
                  child: Container(
                    color: Colors.transparent,
                    padding: const .directional(start: 14, end: 8),
                    alignment: .center,
                    child: Row(
                      children: [
                        SizedBox.square(
                          dimension: 12,
                          child: _indicator(status),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          session.title,
                          style: AppTypography.tab.copyWith(
                            color: active
                                ? context.colors.textPrimary
                                : context.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: widget.onClose,
                  child: Icon(
                    Icons.close,
                    size: 12,
                    color: context.colors.textSecondary,
                  ),
                ),
                const SizedBox(width: 14),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 2,
              child: _underline(status),
            ),
          ],
        ),
      ),
    );
  }

  Widget _underline(SessionStatus status) => switch (status) {
    SessionStatus.busy => LinearProgressIndicator(
      minHeight: 2,
      color: context.colors.primary,
      backgroundColor: active
          ? context.colors.primary.withValues(alpha: 0.35)
          : Colors.transparent,
    ),
    SessionStatus.needsAttention => ColoredBox(color: context.colors.warning),
    SessionStatus.idle =>
      active
          ? ColoredBox(color: context.colors.primary)
          : const SizedBox.shrink(),
  };

  Widget? _indicator(SessionStatus status) => switch (status) {
    SessionStatus.needsAttention => Center(
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: context.colors.warning,
          shape: .circle,
        ),
      ),
    ),
    SessionStatus.busy || SessionStatus.idle => null,
  };
}
