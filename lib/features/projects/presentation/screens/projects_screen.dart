import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:clio/l10n/app_localizations.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../accounts/presentation/widgets/account_switcher.dart';
import '../../../sessions/presentation/providers/terminal_font_size.dart';
import '../../../sessions/presentation/screens/project_sessions_screen.dart';
import '../../../sessions/presentation/widgets/terminal_key_encoder.dart';
import '../../domain/entities/project.dart';
import '../providers/claude_project_suggestions.dart';
import '../providers/projects_notifier.dart';
import '../providers/sidebar_visibility.dart';
import '../widgets/add_project_dialog.dart';
import '../widgets/hidden_projects_section.dart';
import '../widgets/project_tile.dart';

class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});

  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  final _mountedProjects = <String>[];

  /// Mounting or unmounting a project adds/removes that project's terminal
  /// webviews; the visible terminal repaints itself when this changes.
  int _revision = 0;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onShortcut);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onShortcut);
    super.dispose();
  }

  /// A global handler rather than [CallbackShortcuts], so the shortcut still
  /// works when no terminal holds focus.
  bool _onShortcut(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final sidebar = isSidebarShortcut(event);
    final zoom = terminalZoomDelta(event);
    if (!sidebar && zoom == null) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    if (sidebar) {
      ref.read(sidebarVisibleProvider.notifier).toggle();
    } else {
      ref.read(terminalFontSizeProvider.notifier).zoom(zoom!);
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final projectsAsync = ref.watch(projectsProvider);
    final selectedId = ref.watch(selectedProjectIdProvider);
    final projects = projectsAsync.value;
    final selected = _selectedProject(projects, selectedId);
    final showSidebar = ref.watch(sidebarVisibleProvider) || selected == null;

    return Scaffold(
      body: Row(
        children: [
          Visibility(
            visible: showSidebar,
            maintainState: true,
            child: Container(
              width: 240,
              color: context.colors.surface,
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  Padding(
                    padding: const .fromLTRB(12, 14, 12, 8),
                    child: Text(
                      l10n.projectsTitle.toUpperCase(),
                      style: context.labelStyle,
                    ),
                  ),
                  Expanded(
                    child: projectsAsync.when(
                      loading: () => const Center(
                        child: CircularProgressIndicator.adaptive(),
                      ),
                      error: (e, _) => Padding(
                        padding: const .all(12),
                        child: Text('$e', style: context.labelStyle),
                      ),
                      data: (projects) => _ProjectsList(
                        projects: [
                          for (final p in projects)
                            if (!p.hidden) p,
                        ],
                        selectedId: selectedId,
                        emptyLabel: l10n.noProjects,
                      ),
                    ),
                  ),
                  HiddenProjectsSection(
                    projects: [
                      for (final p in projects ?? const <Project>[])
                        if (p.hidden) p,
                    ],
                    selectedId: selectedId,
                  ),
                  const Divider(height: 0.5),
                  const AccountSwitcher(),
                  const Divider(height: 0.5),
                  TextButton.icon(
                    onPressed: _pickAndAdd,
                    icon: Icon(
                      Icons.add,
                      size: 16,
                      color: context.colors.primary,
                    ),
                    label: Text(
                      l10n.addProject,
                      style: TextStyle(color: context.colors.textSubtle),
                    ),
                    style: TextButton.styleFrom(
                      alignment: .centerLeft,
                      padding: const .symmetric(horizontal: 12, vertical: 12),
                      shape: const RoundedRectangleBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Visibility(
            visible: showSidebar,
            child: VerticalDivider(width: 0.5, color: context.colors.border),
          ),
          Expanded(child: _buildDetail(projects, selected, l10n)),
        ],
      ),
    );
  }

  Widget _buildDetail(
    List<Project>? projects,
    Project? selected,
    AppLocalizations l10n,
  ) {
    final before = _mountedProjects.length;
    if (projects != null) {
      final ids = projects.map((p) => p.id).toSet();
      _mountedProjects.removeWhere((id) => !ids.contains(id));
    }
    if (selected != null && !_mountedProjects.contains(selected.id)) {
      _mountedProjects.add(selected.id);
    }
    if (_mountedProjects.length != before) _revision++;

    if (selected == null || _mountedProjects.isEmpty) {
      return Center(
        child: Text(
          l10n.noSessionSelected,
          style: context.headingStyle,
          textAlign: .center,
        ),
      );
    }

    return IndexedStack(
      index: _mountedProjects.indexOf(selected.id),
      sizing: StackFit.expand,
      children: [
        for (final id in _mountedProjects)
          ProjectSessionsScreen(
            key: ValueKey('project:$id'),
            project: _projectById(projects, id),
            visible: id == selected.id,
            revision: _revision,
          ),
      ],
    );
  }

  Project _projectById(List<Project>? projects, String id) {
    if (projects != null) {
      for (final p in projects) {
        if (p.id == id) return p;
      }
    }
    return Project(id: id, name: '', path: '', createdAt: DateTime.now());
  }

  Future<void> _pickAndAdd() async {
    final path = await AddProjectDialog.show(context);
    if (path == null || !mounted) return;
    final project = await ref
        .read(projectsProvider.notifier)
        .addProjectByPath(path);
    ref.read(selectedProjectIdProvider.notifier).select(project.id);
    ref.invalidate(claudeProjectSuggestionsProvider);
  }

  Project? _selectedProject(List<Project>? projects, String? selectedId) {
    if (projects == null || selectedId == null) return null;
    for (final p in projects) {
      if (p.id == selectedId) return p;
    }
    return null;
  }
}

class _ProjectsList extends StatelessWidget {
  const _ProjectsList({
    required this.projects,
    required this.selectedId,
    required this.emptyLabel,
  });

  final List<Project> projects;
  final String? selectedId;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    if (projects.isEmpty) {
      return Padding(
        padding: const .all(12),
        child: Text(emptyLabel, style: context.labelStyle),
      );
    }
    return ListView.builder(
      padding: .zero,
      itemCount: projects.length,
      itemBuilder: (_, i) => ProjectTile(
        project: projects[i],
        selected: projects[i].id == selectedId,
      ),
    );
  }
}
