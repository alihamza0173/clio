(function () {
  'use strict';

  var themes = {
    dark: {
      background: '#262624',
      foreground: '#FAF9F5',
      cursor: '#FAF9F5',
      cursorAccent: '#262624',
      selectionBackground: '#4A4843',
      black: '#5C5A54',
      red: '#E5705F',
      green: '#7FB77E',
      yellow: '#E0AF52',
      blue: '#86A8D9',
      magenta: '#C39BD3',
      cyan: '#7FBFB8',
      white: '#C2C0B6',
      brightBlack: '#87857D',
      brightRed: '#F08E7F',
      brightGreen: '#9CCF9A',
      brightYellow: '#EDC677',
      brightBlue: '#A6C2EA',
      brightMagenta: '#D7B7E3',
      brightCyan: '#9DD6CF',
      brightWhite: '#FAF9F5'
    },
    light: {
      background: '#FAF9F5',
      foreground: '#141413',
      cursor: '#141413',
      cursorAccent: '#FAF9F5',
      selectionBackground: '#DDD9CC',
      black: '#141413',
      red: '#B3402F',
      green: '#3E7D41',
      yellow: '#8A6100',
      blue: '#2F62A8',
      magenta: '#8547A0',
      cyan: '#1F7A73',
      white: '#6B6A64',
      brightBlack: '#57564F',
      brightRed: '#C24E3B',
      brightGreen: '#347A38',
      brightYellow: '#7A5600',
      brightBlue: '#3A6FB8',
      brightMagenta: '#9655B2',
      brightCyan: '#17706A',
      brightWhite: '#3D3D3A'
    }
  };
  var initial = window.clioInitial || { mode: 'dark', fontSize: 12 };

  // OSC 8 hyperlinks (what claude emits for PR/issue URLs) are resolved by
  // xterm's own link provider, not by WebLinksAddon. Without a linkHandler it
  // falls back to confirm() + window.open(), which the webview services by
  // navigating itself — the terminal is replaced by a blank page. Route both
  // link kinds to Dart instead so the OS browser opens them.
  var linkHandler = {
    allowNonHttpProtocols: false,
    activate: function (event, uri) {
      if (event) event.preventDefault();
      postToDart({ type: 'link', url: uri });
    }
  };

  var term = new Terminal({
    fontFamily: 'JetBrains Mono, monospace',
    fontSize: initial.fontSize,
    lineHeight: 1.0,
    scrollback: 10000,
    allowProposedApi: true,
    cursorBlink: true,
    cursorStyle: 'block',
    cursorInactiveStyle: 'block',
    macOptionIsMeta: true,
    linkHandler: linkHandler,
    theme: themes[initial.mode]
  });

  // Flutter owns the physical keyboard and writes encoded bytes straight to the
  // pty; xterm must stay render-only. On Windows the InAppWebView (unlike
  // WKWebView on macOS) gives the textarea real keyboard focus, so without this
  // every key is sent twice (Flutter + xterm.onData) and a stray Enter
  // auto-submits a message to claude.
  term.attachCustomKeyEventHandler(function () { return false; });

  var fitAddon = new FitAddon.FitAddon();
  term.loadAddon(fitAddon);

  try {
    term.loadAddon(new Unicode11Addon.Unicode11Addon());
    term.unicode.activeVersion = '11';
  } catch (e) { }

  try {
    term.loadAddon(new WebLinksAddon.WebLinksAddon(linkHandler.activate));
  } catch (e) { }

  // ---- Dart bridge ----

  var queue = [];
  function rawPost(s) { window.flutter_inappwebview.callHandler('clio', s); }
  function postToDart(msg) {
    var s = JSON.stringify(msg);
    if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) {
      rawPost(s);
    } else {
      queue.push(s);
    }
  }
  function flushQueue() {
    if (!(window.flutter_inappwebview && window.flutter_inappwebview.callHandler)) return;
    for (var i = 0; i < queue.length; i++) rawPost(queue[i]);
    queue = [];
  }
  window.addEventListener('flutterInAppWebViewPlatformReady', flushQueue);

  function b64ToBytes(b64) {
    var bin = atob(b64);
    var len = bin.length;
    var bytes = new Uint8Array(len);
    for (var i = 0; i < len; i++) bytes[i] = bin.charCodeAt(i);
    return bytes;
  }

  // PTY output -> terminal. Always force a recomposite: a one-off redraw after
  // an idle period (e.g. claude's "jump to bottom") otherwise paints to a
  // surface WKWebView never presents, leaving a black screen until a manual
  // scroll. scheduleNudge is rAF-throttled, so at most one toggle per frame.
  window.clioWrite = function (b64) {
    term.write(b64ToBytes(b64));
    scheduleNudge();
  };
  // Clipboard / drag-drop paste -> respects bracketed-paste mode, fires onData
  window.clioPaste = function (text) { term.paste(text); };
  window.clioFocus = function () { term.focus(); };
  window.clioNudge = function () { doFit(); };
  window.clioCopy = function () { return term.getSelection(); };
  function applyPageColors(mode) {
    document.documentElement.className = mode;
  }
  applyPageColors(initial.mode);

  window.clioSetTheme = function (settings) {
    term.options.theme = themes[settings.mode];
    term.options.fontSize = settings.fontSize;
    applyPageColors(settings.mode);
    doFit();
  };

  // Only fires from clioPaste (the webview never holds keyboard focus).
  term.onData(function (data) { postToDart({ type: 'data', data: data }); });

  var lastCols = 0;
  var lastRows = 0;
  var sentReady = false;

  term.onResize(function (size) {
    if (size.cols === lastCols && size.rows === lastRows) return;
    lastCols = size.cols;
    lastRows = size.rows;
    if (sentReady) postToDart({ type: 'resize', cols: size.cols, rows: size.rows });
  });

  var nudgeUntil = 0;
  var nudgeQueued = false;

  function repaintNudge() {
    // Some WKWebView platform views present a black surface (while still
    // receiving events) until the native compositing layer is forced to
    // re-present. A body-opacity toggle alone is not always enough, so we also
    // toggle a compositing transform on the terminal element to force the
    // CALayer to rebuild and present a fresh frame.
    var b = document.body;
    var el = document.getElementById('terminal');
    b.style.opacity = '0.999';
    if (el) el.style.transform = 'translateZ(0)';
    requestAnimationFrame(function () {
      b.style.opacity = '1';
      if (el) el.style.transform = 'none';
      try { term.refresh(0, term.rows - 1); } catch (e) { }
    });
  }

  function scheduleNudge() {
    if (nudgeQueued) return;
    nudgeQueued = true;
    requestAnimationFrame(function () {
      nudgeQueued = false;
      repaintNudge();
    });
  }

  function doFit() {
    var el = document.getElementById('terminal');
    if (!el || el.clientWidth < 8 || el.clientHeight < 8) return;
    try {
      fitAddon.fit();
    } catch (e) { }
    // Keep forcing recomposites while Claude repaints (a long/heavy session can
    // take a while to fully redraw after the resize).
    nudgeUntil = Date.now() + 1500;
    scheduleNudge();
    setTimeout(scheduleNudge, 250);
    setTimeout(scheduleNudge, 700);
  }

  function tryReady() {
    if (sentReady) return;
    doFit();
    if (term.cols >= 10 && term.rows >= 4) {
      sentReady = true;
      postToDart({ type: 'ready', cols: term.cols, rows: term.rows });
      term.focus();
    } else {
      requestAnimationFrame(tryReady);
    }
  }

  var resizeTimer = null;
  function scheduleFit() {
    if (resizeTimer) clearTimeout(resizeTimer);
    resizeTimer = setTimeout(function () {
      resizeTimer = null;
      doFit();
    }, 90);
  }

  var ro = new ResizeObserver(function () {
    if (!sentReady) tryReady();
    else scheduleFit();
  });

  // xterm measures the cell size on open() and does not re-measure when a web
  // font arrives, so opening early sizes the grid with the fallback font and
  // its bottom rows are clipped once the real one is applied.
  function start() {
    term.open(document.getElementById('terminal'));

    // Flutter owns the real keyboard focus, so the textarea is always OS-blurred
    // and xterm would render the inactive (hollow, non-blinking) cursor. Re-assert
    // a synthetic focus so xterm renders the active, blinking block cursor.
    var ta = term.textarea;
    if (ta) {
      ta.addEventListener('blur', function () {
        requestAnimationFrame(function () {
          ta.dispatchEvent(new FocusEvent('focus'));
        });
      });
      ta.dispatchEvent(new FocusEvent('focus'));
    }

    ro.observe(document.getElementById('terminal'));
    tryReady();
  }
  if (document.fonts && document.fonts.load) {
    Promise.all([
      document.fonts.load('400 13px "JetBrains Mono"'),
      document.fonts.load('700 13px "JetBrains Mono"')
    ]).then(start, start);
  } else {
    start();
  }
})();
