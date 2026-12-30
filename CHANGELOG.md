# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.5.0] - 2026-12-30

### Added
- **Session tabs can be dragged into any order**, and the order is remembered.

### Changed
- **Closing the active tab returns to the session you had open before it**, instead of jumping to the first tab.

### Fixed
- **Claude's input box could be missing when a chat was first opened**, until the sidebar was toggled or fullscreen exited. The terminal opened before its font had loaded, measured rows with the shorter fallback font and laid out more rows than fit, clipping the bottom ones. It now opens only once the font load has finished.

## [0.4.0] - 2026-12-22

### Added
- **The projects sidebar can be hidden.** A button at the start of the session tab bar, or `Cmd+B` (`Ctrl+Shift+B` on Linux and Windows, leaving plain `Ctrl+B` to claude), toggles it, and the choice is remembered. It stays visible while no project is selected.
- **The app follows Claude's `/theme`.** Picking a light theme used to print dark text on clio's fixed dark background. clio now reads the theme saved by the visible session's account, including custom themes and `auto`, and switches the sidebar, tabs, dialogs and terminals between light and dark. The switch happens once the choice is saved, not while previewing in the picker.
- **Terminal zoom.** `Cmd` `+` / `-` / `0` (`Ctrl` on Linux and Windows) grows, shrinks or resets the terminal text, from 10 to 20, and the size is remembered.

### Changed
- **New look modelled on the Claude app:** warm neutral light and dark palettes with a terracotta accent, system sans for interface text, serif headings and a matching terminal palette.
- **Smaller, more consistent type.** Interface text is 11–13px with 18px headings, and the terminal defaults to 12px with a line height of 1.0, close to VS Code.
- `AppColors` is now a `ThemeExtension` read through `context.colors`.
- Widgets import `material_ui` / `cupertino_ui`; the minimum Dart SDK is now 3.14 and release builds use Flutter 3.50.2.

### Fixed
- **The bottom line of the terminal could be cut off.** The fit calculation counted the terminal's padding as usable space and laid out more rows than fit on screen.
- The Windows release build installs `unzip` before setting up Flutter.

## [0.3.3] - 2026-12-11

### Added
- **Multiple Claude accounts, switchable from the sidebar.** clio could only ever run `claude` under the single login in `~/.claude`, so using a second account meant logging out and back in by hand. An account switcher now sits at the bottom of the projects rail: it lists every account with a check on the active one, and offers "Add account…" and (for the active, non-default account) "Remove account". Each account is just a Claude config directory — sessions launch with `CLAUDE_CONFIG_DIR` pointing at it, which keeps its login, settings and chat history fully separate from the others. Adding an account takes a name and creates `~/.claude-<name>` (suffixed `-2`, `-3`… on collision), or adopts an existing folder you pick, such as one set up by hand earlier; the first session under a new account shows Claude's own login screen, so there is no separate sign-in flow to build. A built-in "Default account" always exists and keeps using `~/.claude`, so nothing changes until a second account is added. New `features/accounts` (entity, model, local datasource, repository, `accountsProvider` / `activeAccountIdProvider` / `activeAccountProvider`), persisted as `clio.accounts` and `clio.active_account`.
- **Sessions are pinned to the account they were created under.** `Session` gains an optional `accountId` (backward-compatible JSON; absent means the default account). Claude stores a chat's transcript inside the config directory, so `--resume <id>` only finds it under the same account that started it; pinning keeps restores working after the active account changes. Switching accounts therefore affects *new* sessions only — a running `claude` process cannot change identity — and the "Restore previous chat" and "Add project" pickers now read history from the active account's directory.

### Changed
- `ClaudeSessionService.readSessionByPid`, `readTitle`, `hasResumableTranscript`, `discoverProjects` and `discoverChats` take an optional `configDir` instead of assuming `~/.claude`; `TerminalController` and `SessionsNotifier`'s title sync resolve it per session. `ShellEnvService.buildEnvironment` accepts `configDir` and sets `CLAUDE_CONFIG_DIR` only when given, so default-account launches are unchanged.
- Removing an account forgets it in clio and falls the active account back to default, but leaves its config directory on disk. Sessions that were pinned to it resolve to the default directory afterwards, so they start fresh rather than resuming.

## [0.3.2] - 2026-09-13

### Fixed
- **Clicking a link in the terminal did nothing, and clicking a PR link blanked the tab.** Two separate gaps in the same path. Plain URLs are matched by `WebLinksAddon`, whose handler posted a `{type:'link'}` message to Dart — but `WebTerminalView._onJsMessage` had no `link` case, so every click was silently dropped. OSC 8 hyperlinks (the form `claude` emits for PR and issue URLs) never reach that addon at all: xterm resolves them through its own link provider, which with no `linkHandler` option falls back to `confirm()` + `window.open()`, and the webview serviced that by navigating itself — replacing the terminal with a blank page. `bridge.js` now passes one shared `linkHandler` both as a terminal option and to `WebLinksAddon`, so both link kinds post to Dart, and a new `UrlLauncherService` opens them in the OS browser (`open` / `xdg-open` / `rundll32`, restricted to http/https/mailto because terminal output is untrusted). `shouldOverrideUrlLoading` cancels any non-`file:` navigation as a backstop, so nothing can replace the terminal again.

## [0.3.1] - 2026-09-11

### Fixed
- **A new, never-typed-in session turned black once it was the last tab left.** Closing the other tabs disposes their WKWebView platform views, which leaves the surviving one presenting a black surface until the native compositing layer is forced to re-present (upstream flutter_inappwebview macOS [#1923](https://github.com/pichillilorenzo/flutter_inappwebview/issues/1923)) — and every existing repaint trigger missed this case: a brand-new session sits idle at claude's prompt so no pty output arrives to nudge it, the tab was already frontmost so the inactive→active nudge never fired, and the pane's size never changes so the `ResizeObserver` never refits. `ProjectSessionsScreen` and `ProjectsScreen` now count changes to their mounted sets and the visible terminal forces a recomposite (post-frame, after the sibling teardown lands) whenever that count moves.
- **Closing a tab left a zombie terminal controller behind.** The close path invalidated `terminalControllerProvider` while the dying tab was still watching it, so the keepAlive provider rebuilt immediately — and since riverpod reuses the notifier instance across rebuilds, `late final _bridge` threw `LateInitializationError` and put the provider into an error state under a live widget. The session is now removed from the list first and its providers invalidated afterwards, and `TerminalController.build` resets its fields so a rebuild is survivable.
- **A renderer re-attaching to a running pty stayed blank.** `_onReady` did nothing when the pty already existed, and because `TIOCSWINSZ` only raises `SIGWINCH` on an actual size change, a webview that came back at the same geometry never made `claude` repaint. It now jogs the width by one column and back. `WebTerminalView` also rebinds `bridge.onOutput` when the bridge identity changes, instead of staying wired to a dead bridge.

## [0.3.0] - 2026-08-11

### Added
- **"Add project" now leads with the folders you have already run claude in.** Adding a project meant going straight to the OS folder picker, and every session started cold, so any conversation you already had in a folder — from the `claude` CLI itself or an earlier clio install — was invisible and unreachable. The button now opens a searchable dialog listing the projects recovered from `~/.claude/projects`, newest first, each with its chat count and last-used time; folders already tracked appear dimmed with an "Added" check and sink below the selectable ones, and "Browse for folder…" remains for anything new. The directory names claude writes are lossy (both `/` and `.` collapse to `-`, so `-Users-me-my-app` could be `/Users/me/my.app` or `/Users/me/my/app`), so the real path is recovered from the `cwd` field recorded inside a transcript rather than decoded from the name; entries whose folder no longer exists on disk are dropped. New `ClaudeSessionService.discoverProjects()` behind `claudeProjectSuggestionsProvider`.
- **Previous chats can be reopened as sessions that resume where they left off.** A history button beside the new-session `+`, and a call to action in the empty sessions area of a freshly added project, open a picker of that folder's past conversations — each showing its claude-assigned title (falling back to the first prompt), git branch, prompt count and recency. Choosing one opens it as a tab running `claude --resume <transcript-id>`: the new session stores the transcript's id as `resumeId` and is marked `claudeStarted`, which is all `terminal_controller` needs to pick `--resume` over `--session-id`, so its launch path is unchanged. Chats clio already holds as tabs are filtered out of the picker rather than shown disabled — two ptys resuming one transcript would fight over the same file — and the history button only renders once something is left to restore. Transcripts are stream-parsed a line at a time with a few files in flight, so a project with dozens of chats populates the picker without buffering megabytes; transcripts with no real exchange are skipped because `--resume` fails on them.

### Fixed
- **Adding the same folder twice created two projects with different ids.** `ProjectsNotifier.addProjectByPath` always inserted a new `Project`, with no check against the stored paths, so re-picking a folder silently produced a duplicate rail entry with its own separate session list. It now returns the existing project when that path is already tracked, and returns the created one otherwise, so callers can select it either way.

### Changed
- **Dialog and text-field styling now lives in `AppTheme`** (`dialogTheme`, `inputDecorationTheme`) rather than being repeated per widget, alongside a new `AppDialogShell` that supplies the titled panel, scrollable body and footer both new dialogs share. These deliberately do not use `AlertDialog.adaptive`: on macOS it renders a narrow `CupertinoAlertDialog`, which cannot host a search field above a scrolling list. The adaptive pattern stays where it belongs, on confirmations.

## [0.2.2] - 2026-06-17

### Changed
- **The collapsed "HIDDEN (n)" sidebar section now turns amber when a hidden project needs attention.** A hidden project's tile already showed the amber start border on a pending permission prompt, but that was invisible while the section was collapsed. The section header now carries the same amber start border whenever any hidden project has a session waiting on a permission prompt (`projectNeedsAttentionProvider`), surfacing the state without expanding.

### Fixed
- **Dropping an image into one session pasted its path into every session.** All session terminals stay mounted together in an `IndexedStack`, and each `SessionTerminalView` wraps its terminal in its own `desktop_drop` `DropTarget`; on macOS the native drop event reached every mounted `DropTarget` — including the off-stage ones — so each session's `onDragDone` fired and wrote the path to its own PTY. The handler now early-returns unless the view is `active`, so only the focused session receives the dropped path.

## [0.2.1] - 2026-06-12

### Fixed
- **Windows: new session failed with `Error: Invalid JSON provided to --settings`.** The busy-indicator hooks were passed as an inline JSON string to `claude --settings`; on Windows `flutter_pty` builds the command line with no quoting, so `CreateProcessW`/Node argv parsing consumed the `"` characters in the JSON and claude received malformed settings. The hook config is now written to a temp file and passed as `--settings <path>` (`ClaudeHookServer.settingsFile()`), with the path wrapped in quotes on Windows to survive spaces. The temp dir is cleaned up when the session is disposed. macOS/Linux load the same settings, now from a file.

## [0.2.0] - 2026-06-12

### Added
- **Selected session tab auto-scrolls into view.** With an overflowed tab strip, the active tab could sit off-screen (app start at offset 0 with a far-right persisted session, or returning to a project after scrolling the strip away), forcing the user to hunt for the selection. Each tab now reveals itself (`Scrollable.ensureVisible`, centered, 200 ms) when it becomes active, when its project becomes visible again (the `visible` flag is threaded `ProjectsScreen` → `ProjectSessionsScreen` → `SessionTabBar`), and on first build. The strip switched from a lazy horizontal `ListView` to `SingleChildScrollView` + `Row` — lazily-built off-screen tabs never mounted, so they could never scroll themselves into view.
- **Live status indicator on session tabs.** While a session's `claude` is working, the tab's bottom underline animates as an indeterminate linear loader (green over a dimmed track on the active tab, over transparent on background tabs); when blocked on a permission prompt the underline turns solid amber and an amber dot appears next to the title, so background sessions are visible at a glance. Terminal-generated input (xterm.js focus reports, query responses, paste — `TerminalBridge.handleReply`) is excluded from "user is typing" detection so re-focusing a tab can't flip a pending permission prompt back to busy and let the silence watchdog wrongly clear it; keystrokes while a prompt is pending don't clear it either (answering one question of a multi-question prompt must keep the amber state) — the `PostToolUse` hook restores busy once the prompt is fully resolved and the tool actually runs. The attention state also bubbles up to the sidebar: a project tile's start border turns amber (instead of the green selection border) whenever any of its sessions is waiting on a permission prompt (`projectNeedsAttentionProvider`), including projects that aren't currently selected. Driven by per-invocation Claude Code hooks: `terminal_controller` injects `--settings` with `http`-type hooks (`UserPromptSubmit`, `PostToolUse`, `Stop`/`StopFailure`, `SessionEnd`, `Notification` with `permission_prompt`/`idle_prompt` matchers) that POST to a new in-app loopback `ClaudeHookServer` (ephemeral port, identity in the URL path so it survives claude-side session-id drift from `/clear`/`/resume`; `allowedHttpHookUrls` allow-listed; hooks merge across scopes so user hooks keep working). State lives in a new `sessionStatusProvider(projectId, sessionId)` (idle/busy/needsAttention), invalidated on tab close; the indicator occupies a fixed 12 px slot so tabs never reflow. Since `Stop` never fires on an Esc/Ctrl+C interrupt (and the idle TUI keeps repainting, so output silence can't be trusted), a bare Esc/Ctrl+C keypress in the input path demotes the status immediately, with a 6 s output-silence watchdog kept only as a dead-session backstop. If the hook server fails to start, the session launches without hooks (no indicator, otherwise unaffected).
- **Hide / unhide projects without losing sessions.** Each project tile now shows hover-revealed actions (hide, remove — the remove button is no longer always visible) and a right-click context menu. Hidden projects move to a collapsible "HIDDEN (n)" section at the bottom of the sidebar, rendered dimmed; they stay fully openable from there (terminals/sessions keep running, `IndexedStack` still mounts all projects) and can be unhidden anytime. Hiding the selected project keeps it selected and auto-expands the section. Persisted as a backward-compatible `hidden` flag on `Project` (`clio.projects` JSON, defaults to visible); backed by a new `updateProject` repository method and `UpdateProject` usecase.

## [0.1.5] - 2026-06-11

### Fixed
- **macOS: terminal stopped accepting keyboard input after idle, and new sessions ignored input until a tab switch.** The terminal is a real `WKWebView` NSView (flutter_inappwebview), but the app relies on the Flutter view owning the physical keyboard. When the window lost and regained key status (app switch, display sleep, Mission Control), or when a freshly-loaded webview grabbed first responder, macOS routed `keyDown` to the webview, which silently dropped it — so typing was dead even though clicking, copying, and tab-switching still worked. `_focus.requestFocus()` only set Flutter-internal focus and could not reclaim the native first responder.

### Changed
- `MainFlutterWindow` now reclaims first responder for the FlutterView on every window `becomeKey`, and exposes a `clio/native_focus` method channel (`NativeFocusService.reclaimKeyboard()`) so Dart can force keyboard ownership back to Flutter. `WebTerminalView` reclaims on pointer-down, on the inactive→active transition, and — with short settling retries (120/350/700 ms) — after the webview loads and reports `ready`, winning the race against the webview's late first-responder grab so new sessions accept input on first open.

## [0.1.4] - 2026-06-10

### Fixed
- **macOS: new session failed with `execvp: No such file or directory`** (and spammed CoreFoundation "you MUST exec()" warnings). `flutter_pty` exec'd the bare name `claude`, leaving `execvp` to do a `$PATH` search inside the forked child — fragile, and missing `/opt/homebrew/bin` when clio was launched without a full PATH (e.g. from Finder). `ShellEnvService.resolveExecutable()` now resolves `claude` to an absolute path from the login-shell PATH before spawning, so `execvp` execs directly with no PATH search; the immediate exec also stops the fork-without-exec CoreFoundation warnings.

### Changed
- `resolveExecutable()` also resolves on Windows, searching PATH with `PATHEXT` (preferring `claude.exe`) and returning an absolute path, removing any dependence on PATH being correct at process-launch time. Falls back to the bare name when nothing matches.

## [0.1.3] - 2026-06-09

### Added
- **Shift+Enter inserts a newline.** `terminal_key_encoder.dart` now sends Esc+CR (`\x1b\r`) for Shift+Enter, which claude treats as a line break instead of submitting — matching Ghostty.

### Fixed
- **Windows: new session auto-submitted a message to claude.** On Windows the `InAppWebView` (WebView2) holds real keyboard focus, unlike WKWebView on macOS, so keystrokes were processed twice (Flutter + xterm.js `onData`) and a stray Enter on session start auto-submitted a message. `bridge.js` now calls `term.attachCustomKeyEventHandler(() => false)` so xterm stays render-only for the physical keyboard on every platform; paste and terminal query responses are unaffected.

## [0.1.2] - 2026-06-09

### Added
- **Word- and line-wise terminal shortcuts.** `terminal_key_encoder.dart` now sends modifier-aware sequences so editing keys behave like a native terminal: Ctrl/Option/Shift with arrows, Home/End, Delete, and PageUp/Down emit standard CSI modifier sequences (e.g. Option+Left = word back), and Ctrl/Option+Backspace delete the previous word. macOS Cmd line-editing matches Ghostty: Cmd+Left = start of line (`^A`), Cmd+Right = end of line (`^E`), Cmd+Delete = delete to start of line (`^U`).

### Fixed
- **Blank/black terminal when returning to a project.** Switching projects previously disposed the previous project's `ProjectSessionsScreen`, tearing down its terminal webviews; returning rebuilt an empty webview while `claude` (kept alive) sat idle, leaving a black screen. `ProjectsScreen` now keeps each visited project's sessions mounted in an `IndexedStack` (keyed `project:<id>`) so webviews survive project switches.
- **Black screen when switching session tabs fast.** Bringing a webview from an offscreen `IndexedStack` branch to the front leaves WKWebView presenting a stale black surface until forced to recomposite. The foreground terminal now forces a recomposite when it becomes visible.
- **Black screen on claude's "jump to bottom" / redraw after idle.** A one-off redraw after an idle period painted to a surface WKWebView never presented; output now always forces a recomposite (rAF-throttled).

### Changed
- `ProjectSessionsScreen` takes a `visible` flag, folded into each terminal's `active` so the foreground session re-focuses and triggers a webview recomposite when its project becomes visible.
- `WebTerminalView` calls `window.clioNudge()` on the inactive→active transition; `bridge.js` exposes `clioNudge` and uses a stronger repaint nudge (body-opacity **plus** a `translateZ` compositing-transform toggle on the terminal element) to more reliably force WKWebView's native layer to re-present. Mitigates upstream flutter_inappwebview macOS issue [#1923](https://github.com/pichillilorenzo/flutter_inappwebview/issues/1923).

## [0.1.1] - 2026-06-08

### Fixed
- **Long-running UI freezes and unresponsive/blank terminals.** Two compounding causes addressed: (1) the per-session reconcile loop no longer re-runs `SessionsNotifier.build()` (and the all-session transcript parse) on every title/resume-id change — `rename`/`updateResumeId`/`markStarted` now patch session state in place; (2) PTY output is coalesced into a single per-frame (~16 ms) write to the webview instead of one base64-encoded `evaluateJavascript` call per chunk, ending the platform-channel flooding that blanked terminals and stalled input.

### Changed
- `TerminalBridge` buffers PTY output in a single `BytesBuilder`, capped at 1 MB (oldest dropped), flushed once per frame; the flush timer, PTY output subscription, and bridge are cancelled on dispose.
- `TerminalController` reconciles on a fixed 3 s interval (with a re-entrancy guard) instead of re-arming a 1.5 s timer on every output chunk.

## [0.1.0] - 2026-06-07

### Added
- **App logo and launcher icons** for macOS and Windows via `flutter_launcher_icons` (clio and clio-owl assets).
- **Web terminal renderer** (`WebTerminalView`): xterm.js hosted in `flutter_inappwebview`, replacing the `xterm` package widget. Hardware keyboard is captured by Flutter and forwarded to the PTY (WKWebView receives no keyboard on macOS), with Cmd+C/Cmd+V clipboard support. Assets bundled under `assets/web_terminal/` (xterm core + `fit`/`unicode11`/`web-links`/`webgl` addons, `bridge.js`, CSS).
- **Terminal key encoder** (`terminal_key_encoder.dart`): maps Flutter `KeyEvent`s to PTY byte sequences — arrow keys, function keys, Ctrl/Alt modifiers, and UTF-8 characters.
- **`ClaudeSessionService`**: reads live Claude TUI state by PID and transcript metadata; exposes `hasResumableTranscript()` and reads AI-assigned session titles.
- **Session renaming**: rename a session; persisted locally and reconciled with Claude transcript titles on startup.
- **Resume ID tracking**: sessions track a `resumeId` (the real Claude transcript id) distinct from the internal session UUID, auto-updated when the user resumes a different chat inside the running TUI.
- **File drag-and-drop into the terminal** via `desktop_drop`; dropped paths are quoted and pasted.
- **Persisted UI state**: remembers the last selected project and the active session per project (new keys `clio.selected_project`, `clio.active_session.<projectId>`).
- **JetBrains Mono Medium** font for terminal weight 700.
- Initial Flutter desktop scaffold (macOS/Linux/Windows) under the name **clio**.
- **Feature-first clean architecture**: `core/` shared layer plus `features/projects` and `features/sessions`, each split into `data / domain / presentation`.
- **Riverpod 3.x** state management with code generation (`@riverpod`); DI seam in `core/providers`.
- **Localization** via official `gen-l10n` — English and Arabic (RTL), `l10n.yaml` + ARB files.
- **Projects feature**: add a folder as a project (via `file_selector`), list and remove projects; persisted to `shared_preferences` (`clio.projects`).
- **Sessions feature**: per-project Claude sessions backed by a real PTY (`flutter_pty`) rendered with `xterm`. Each session owns a UUID used for `claude --session-id` (first launch) and `claude --resume` (restore); persisted per project (`clio.sessions.<projectId>`).
- `terminalController` (keepAlive) owning the PTY ↔ terminal lifecycle so switching tabs does not kill running `claude` processes.
- Core services: `pty_service`, `process_service`, `shell_env_service` (login-shell `PATH` loader), `storage_service`, `uuid_service`.
- GitHub-dark theme and bundled JetBrains Mono font.

### Changed
- `Session` entity gains a `resumeId` field (defaults to `id`), included in `copyWith`/equality.
- `TerminalController` refactored around a `TerminalBridge`; spawns `claude` lazily at the renderer's exact columns/rows on first ready, and polls `ClaudeSessionService` by PID to reconcile `resumeId`.
- `ProjectSessionsScreen` now keeps all session terminals mounted (`IndexedStack`) so state survives tab switches, and syncs titles from Claude transcripts on load.
- `ShellEnvService` passes `CLAUDE_CODE_NO_FLICKER=1` to the `claude` process.

### Fixed
- Session titles stay in sync with user-assigned titles from the Claude TUI.
- PTY starts at the renderer's exact size, avoiding double-render artifacts in Claude's Ink TUI.

### Dependencies
- Added `flutter_inappwebview ^6.1.5` and `desktop_drop ^0.6.0`.

### Notes
- `riverpod_generator` / `riverpod_lint` resolve to dev prereleases — the only versions compatible with the `riverpod 3.2.1` runtime; they are build-time only.
- `riverpod_lint` 3.x registers through `analysis_server_plugin` (no `custom_lint`).

[Unreleased]: https://github.com/alihamza0173/clio/compare/v0.1.1...HEAD
[0.1.1]: https://github.com/alihamza0173/clio/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/alihamza0173/clio/releases/tag/v0.1.0
