::  Tests for /lib/urui-js.
::
/-  urui
/+  *test, ucfg=urui-config, ujs=urui-js
|%
::
++  fixture-config
  ::  Consumer-neutral values used by %urui-fixture.
  ^-  app-config:urui
  %*  .  *app-config:urui
    name.app-id             %urui-fixture
    title.app-id            'urui fixture'
    base.app-id             '/apps/urui-fixture'
    storage-key.app-id      'urui-fixture.session.v1'
    storage-version.app-id  1
    render-debounce.limits  350
    save-debounce.limits    150
    min-explorer.limits     180
    divider.limits          10
    pane-min.limits         25
    pane-max.limits         70
    max-source.limits       262.144
    slots
      :~  ['paneWidth' %urui %scalar ~]
          ['explorerWidth' %urui %scalar ~]
          ['explorerOpen' %urui %scalar ~]
          ['explorerView' %urui %scalar ~]
          ['explorerOrder' %urui %scalar ~]
          ['docsTabs' %urui %tabs ~]
          ['nextDocs' %urui %next ~]
          ['refTabs' %urui %tabs ~]
          ['nextRef' %urui %next ~]
      ==
    docs-root  `'/docs/d/urui-fixture/'
  ==
::
++  fixture-spec
  ^-  shell-spec:urui
  %*  .  *shell-spec:urui
    app-config  fixture-config
  ==
::
++  config-source
  (trip (emit:ucfg fixture-spec))
::
++  core-source
  (trip core:ujs)
::
++  has
  |=  [needle=tape source=tape]
  ^-  ?
  ?=(^ (find needle source))
::
++  test-public-api
  =/  needles=(list @t)
    :~  'window.urui = Object.freeze(api)'
        'boot(next = {})'
        'status: (...args)'
        '\27create\27, \27close\27, \27select\27'
        '\27update\27, \27list\27, \27active\27'
        '\27primary\27, \27secondary\27'
        '\27show\27, \27refreshTree\27, \27addRef\27, \27openDocs\27'
        '\27get\27, \27set\27, \27select\27, \27panel\27, \27reveal\27'
        '\27save\27, \27queue\27, \27get\27, \27set\27'
        '\27browse\27, \27load\27, \27save\27, \27delete\27'
        '\27paneWidth\27, \27explorerWidth\27'
        '\27show\27, \27clear\27'
    ==
  %-  zing
  %+  turn  needles
  |=  needle=@t
  (expect !>((has (trip needle) core-source)))
::
++  test-boot-contract
  ;:  weld
    (expect !>((has "let booted = false" core-source)))
    (expect !>((has "urui.boot called more than once" core-source)))
    (expect !>((has "hook(null, 'onReady')?.(api)" core-source)))
    (expect !>((has "hook installed" core-source)))
    (expect !>((has "return target(...args)" core-source)))
  ==
::
++  test-theme-switcher
  =/  source  (trip (theme-bootstrap:ujs 'urui-fixture.session.v1' 1))
  =/  needles=(list tape)
    :~  "'system', 'light', 'dark'"
        "preferences?.theme"
        "dataset.effectiveTheme"
        "prefers-color-scheme: dark"
        "localStorage.getItem(key)"
        "saved?.version ==="
        "themes.includes(candidate)"
        "matchMedia("
        "root.style.colorScheme"
        "urui-fixture.session.v1"
    ==
  %-  zing
  %+  turn  needles
  |=  needle=tape
  (expect !>((has needle source)))
::
++  test-docs-help-contract
  =/  config-needles=(list tape)
    :~  "\"docsRoot\":\"/docs/d/urui-fixture/\""
        "\"permanentViews\""
    ==
  =/  api-needles=(list tape)
    :~  "'show', 'refreshTree', 'addRef', 'openDocs'"
        "help: (...args)"
    ==
  =/  config-tests=tang
    %-  zing
    %+  turn  config-needles
    |=  needle=tape
    (expect !>((has needle config-source)))
  =/  api-tests=tang
    %-  zing
    %+  turn  api-needles
    |=  needle=tape
    (expect !>((has needle core-source)))
  (weld config-tests api-tests)
::
++  test-responsive-layout-contract
  =/  needles=(list tape)
    :~  "\"minExplorer\":180"
        "\"divider\":10"
        "\"paneMin\":25"
        "\"paneMax\":70"
    ==
  =/  tests=tang
    %-  zing
    %+  turn  needles
    |=  needle=tape
    (expect !>((has needle config-source)))
  ;:  weld
    tests
    (expect !>((has "'paneWidth', 'explorerWidth'" core-source)))
  ==
::
++  test-editor-usability
  =/  source  (trip editor-adapter:ujs)
  =/  needles=(list tape)
    :~  "const assets = options.assets"
        "window.ace.edit(host)"
        "let aceMode = options.mode || assets.mode"
        "session.setMode(aceMode)"
        "setMode(next)"
        "session.setUseWorker(assets.useWorker)"
        "showPrintMargin: false"
        "tabSize: 2"
        "useSoftTabs: true"
        "wrap: true"
        "addCommands(beautify.commands)"
        "bindKey('Ctrl-T', 'transposeletters')"
        "setDiagnostic"
        "onChange(listener)"
        "aria-label"
        "aria-labelledby"
        "aria-describedby"
        "aria-invalid"
    ==
  =/  tests=tang
    %-  zing
    %+  turn  needles
    |=  needle=tape
    (expect !>((has needle source)))
  ;:  weld
    tests
    (expect !>(?=(~ (find "DOT" source))))
  ==
::
++  test-persistence-and-url-import-contract
  =/  config-needles=(list tape)
    :~  "\"storageKey\":\"urui-fixture.session.v1\""
        "\"storageVersion\":1"
        "\"key\":\"paneWidth\""
        "\"key\":\"explorerWidth\""
        "\"key\":\"explorerOpen\""
        "\"key\":\"explorerView\""
        "\"key\":\"explorerOrder\""
        "\"key\":\"docsTabs\""
        "\"key\":\"nextDocs\""
        "\"key\":\"refTabs\""
        "\"key\":\"nextRef\""
        "\"owner\":\"urui\""
        "\"shape\":\"tabs\""
    ==
  =/  api-needles=(list tape)
    :~  "session: methods('session', ['save', 'queue', 'get', 'set'])"
        "files: methods('files', ['browse', 'load', 'save', 'delete'])"
    ==
  =/  config-tests=tang
    %-  zing
    %+  turn  config-needles
    |=  needle=tape
    (expect !>((has needle config-source)))
  =/  api-tests=tang
    %-  zing
    %+  turn  api-needles
    |=  needle=tape
    (expect !>((has needle core-source)))
  (weld config-tests api-tests)
::
++  test-shell-runtime-contract
  ::  The runtime owns the frame urui emits, and names no consumer.
  =/  source  (trip runtime:ujs)
  =/  needles=(list tape)
    :~  "const config = window.URUI_CONFIG"
        "config.limits ||"
        "limits.paneMin ?? 25"
        "limits.paneMax ?? 70"
        "limits.minExplorer ?? 180"
        "limits.divider ?? 10"
        "(max-width: 760px)"
        "role('reference')"
        "#explorer-resizer"
        "#explorer-collapse"
        "#help-panel"
        "#close-help"
        "#splitter"
        "#workbench"
        "#workspace"
        "requestAnimationFrame"
        "themes.includes(candidate)"
        "root.dataset.effectiveTheme = effective"
        "root.style.colorScheme = effective"
        "prefers-color-scheme: dark"
        "--editor-width"
        "--explorer-width"
        "explorer-collapsed"
        "Collapse explorer"
        "Expand explorer"
        "aria-expanded"
        "function wire()"
        "if (options.onChange) options.onChange()"
        "else queueSaveSession()"
        "options.editors"
    ==
  =/  tests=tang
    %-  zing
    %+  turn  needles
    |=  needle=tape
    (expect !>((has needle source)))
  ;:  weld
    tests
    (expect !>((has "runtime: createRuntime" core-source)))
    (expect !>((has "function createRuntime(options =" core-source)))
    (expect !>(?=(~ (find "DOT" source))))
  ==
::
++  test-document-tab-contract
  ::  Document tabs are urui's `files` stores; the strip markup, labels,
  ::  and dirtiness belong to urui, not to a consumer.
  =/  source  (trip documents:ujs)
  =/  runtime  (trip runtime:ujs)
  =/  needles=(list tape)
    :~  "config.files || null"
        "document-tab-control"
        "document-tab-add-control"
        "data-document-tab"
        "aria-selected"
        "Unsaved changes; close tab"
        "Discard unsaved changes in"
        "effectAllowed = 'copyMove'"
        "dropEffect = 'move'"
        "is-dragging"
        "syncLevelsBelow(name)"
        "docHooks(name).activate"
        "docHooks(name).afterActivate"
    ==
  =/  tests=tang
    %-  zing
    %+  turn  needles
    |=  needle=tape
    (expect !>((has needle source)))
  ;:  weld
    tests
    (expect !>((has "syncExplorerTabOrder()" runtime)))
    ::  the retired $doc-kind store and its hooks are gone
    (expect !>(?=(~ (find "config.kinds" runtime))))
    (expect !>(?=(~ (find "tabHooks" runtime))))
    (expect !>(?=(~ (find "onTabsRendered" runtime))))
    (expect !>(?=(~ (find "dotTabs" source))))
    (expect !>(?=(~ (find "svgTabs" source))))
  ==
::
++  test-pane-contract
  ::  `config.panes` is the whole declaration: three panes, each an
  ::  ordered list of bands, one of them a stack of tab levels.  The
  ::  runtime reads names out of it and spells none of them itself.
  =/  source  (trip runtime:ujs)
  =/  needles=(list tape)
    :~  "config.panes"
        "'reference', 'editor', 'result'"
        "`$\{paneId}-$\{levelName}-tabs`"
        "`#$\{paneId}-$\{name}-toggle`"
        "band.item?.kind !== 'tabs'"
        "return band.item?.kind === kind"
        "paneItem(paneId, 'panel')"
        ::  mode, not a level, is what forbids the `+` and the close
        "mode === 'read-only'"
        "function levelAddLabel"
        "function levelCloses"
        "if (paneReadOnly(paneId)) return undefined"
        ::  the four sources a level's tabs come from
        "level.source === 'fixed'"
        "level.source === 'dynamic'"
        "level.source === 'documents'"
        "item.source === 'views'"
        ::  reveal is keyed by the band's own reveal.key
        "paneBands[reveal.key]"
        "case 'paneBands':"
        "case 'panePaths':"
        "function validBandRecord"
        "function validPathRecord"
        ::  depth, the generated chain, and the cached content panel
        "function levelChain"
        "function renderDeepLevels"
        "pane-levels"
        "pane-level-content"
        "dataset.paneTab"
        "dataset.paneDepth"
        "strip.dataset.depth = String(depth)"
        "function levelContent"
        "function attachContent"
        ::  the consumer's four hooks and the store binding
        "options.panes?.onSelect"
        "options.panes?.onAdd"
        "options.panes?.onClose"
        "options.panes?.onRendered"
        "function levelForKind"
        "function setLevelTabs"
        "function selectLevel"
    ==
  =/  tests=tang
    %-  zing
    %+  turn  needles
    |=  needle=tape
    (expect !>((has needle source)))
  ;:  weld
    tests
    (expect !>((has "\"panes\"" config-source)))
    (expect !>((has "panes: methods('panes', [" core-source)))
    ::  the `+` is declared, never hooked
    (expect !>(?=(~ (find "tabHooks(name).add" source))))
    ::  and no pane, band, or level name is spelled in the runtime
    (expect !>(?=(~ (find "explorer-view-tabs" source))))
    (expect !>(?=(~ (find "editorControls" source))))
  ==
::
++  test-explorer-contract
  ::  One strip holds the permanent file trees, documentation tabs and
  ::  reference tabs; the trees, their context menu, and the `doc.toc`
  ::  format are urui's, and none of it names a consumer.
  =/  source  (trip runtime:ujs)
  =/  documents  (trip documents:ujs)
  =/  needles=(list tape)
    :~  "config.permanentViews"
        "config.docsRoot"
        "config.appId?.title"
        "data-explorer-view"
        "explorerTabId"
        "docs-tab-control"
        "ref-tab-control"
        "docs-explorer-panel"
        "ref-explorer-panel"
        "docs-explorer-frame"
        "ref-source"
        "aria-labelledby"
        "reference'"
        "aria-haspopup"
        "docs-help-group"
        "docs-help-summary"
        "docs-help-subnav"
        "docs-help-link"
        "doc.toc"
        "text/plain"
        "x-docs-version"
    ==
  =/  tree-needles=(list tape)
    :~  "explorer-file-row"
        "file-tree-file"
        "file-tree-actions"
        "file-tree-folder"
        "file-tree-list"
        "Unable to load files:"
        "`#$\{tree.view}-tree`"
    ==
  =/  tests=tang
    %-  zing
    %+  turn  needles
    |=  needle=tape
    (expect !>((has needle source)))
  =/  tree-tests=tang
    %-  zing
    %+  turn  tree-needles
    |=  needle=tape
    (expect !>((has needle documents)))
  ;:  weld
    tests
    tree-tests
    ::  the `{kind}-files` view rule and the Clay tree are retired
    (expect !>(?=(~ (find "-files`" source))))
    (expect !>(?=(~ (find "Clay" source))))
    (expect !>(?=(~ (find "dot-files" source))))
    (expect !>(?=(~ (find "svg-files" source))))
  ==
::
++  test-session-contract
  ::  The record is described slot by slot by `config.slots`, each slot
  ::  naming the json key already on disk, so no migration is written.
  =/  source  (trip runtime:ujs)
  =/  documents  (trip documents:ujs)
  =/  needles=(list tape)
    :~  "config.appId?.storageKey"
        "config.appId?.storageVersion"
        "config.slots"
        "saved.version !== storageVersion"
        "localStorage.setItem(storageKey"
        "localStorage.getItem(storageKey)"
        "readEnvelope"
        "writeEnvelope"
        "key.split('.')"
        "slot.owner === 'app'"
        "options.session?.read?.(slot.key)"
        "options.session?.validate?.(slot.key, raw)"
        "highestId"
        "Number.isSafeInteger(value)"
        "limits.saveDebounce ?? 150"
        "beforeunload"
        "Source must be text"
        "Source contains a null byte"
        "-byte limit"
        "TextEncoder"
        "TextDecoder"
        "is not canonical"
        "applySession(record)"
    ==
  =/  tests=tang
    %-  zing
    %+  turn  needles
    |=  needle=tape
    (expect !>((has needle source)))
  ;:  weld
    tests
    ::  a store restores its app fields, and its own share parameter
    (expect !>((has "fields?.validate?.(candidate, base, seen)" documents)))
    (expect !>((has "searchParams.get(spec.name)" documents)))
    (expect !>(?=(~ (find "config.shareParam" source))))
    ::  the slot keys are data, never spelled out in the runtime
    (expect !>(?=(~ (find "dotTabs" source))))
    (expect !>(?=(~ (find "activeDotTabId" source))))
    (expect !>(?=(~ (find "autoRender" source))))
    (expect !>(?=(~ (find "DOT" source))))
  ==
::
++  test-files-contract
  ::  One json wire for every store: path segments, a `base` hash, and
  ::  typed conflicts the confirm dialog answers.  The header transport,
  ::  `window.prompt`, and the Clay error modal are retired.
  =/  source  (trip documents:ujs)
  =/  runtime  (trip runtime:ujs)
  =/  needles=(list tape)
    :~  "op: 'browse'"
        "op: 'load'"
        "op: 'save'"
        "op: 'delete'"
        "base: choices.base ?? null"
        "overwrite: Boolean(choices.overwrite)"
        "cause?.code === 'exists'"
        "cause?.code === 'changed'"
        "confirmDialog('delete'"
        "This cannot be undone."
    ==
  =/  tests=tang
    %-  zing
    %+  turn  needles
    |=  needle=tape
    (expect !>((has needle source)))
  ;:  weld
    tests
    (expect !>(?=(~ (find "pathHeader" source))))
    (expect !>(?=(~ (find "window.prompt" source))))
    (expect !>(?=(~ (find "window.prompt" runtime))))
    (expect !>(?=(~ (find "clay-error" runtime))))
  ==
::
++  test-boot-and-validation-contract
  =/  source  (trip runtime:ujs)
  =/  needles=(list tape)
    :~  "validateConfig();"
        "urui config: "
        "function start(restore)"
        "restore?.(saved);"
        "onChange: onExplorerChange"
        "function docPaneReadOnly(name)"
    ==
  %-  zing
  %+  turn  needles
  |=  needle=tape
  (expect !>((has needle source)))
::
++  test-shortcut-contract
  =/  source  (trip shortcuts:ujs)
  =/  needles=(list tape)
    :~  "shortcutCommands.set(command, handler)"
        "config.shortcuts"
        "contexts[shortcut.when]"
        "const modal = topModal()"
        "modal.close()"
        "modalTrapTab(event, modal.element())"
        "menu.close(true)"
        "parts.includes('alt')"
        "editor.isFocused?.(target)"
        "if (inEditor) return"
        "handler(event)"
    ==
  %-  zing
  %+  turn  needles
  |=  needle=tape
  (expect !>((has needle source)))
::
++  test-urui-owned-commands
  ::  urui draws both dialogs and every store action, so it registers
  ::  their commands: an app gets F1, F2 and a store's four chords by
  ::  declaring rows, with no javascript of its own.
  =/  runtime  (trip runtime:ujs)
  =/  documents  (trip documents:ujs)
  =/  needles=(list [source=tape needle=tape])
    :~  [runtime "registerShortcut('settings'"]
        [runtime "registerShortcut('help'"]
        [documents "registerShortcut(`open:$\{name}`"]
        [documents "registerShortcut(`save:$\{name}`"]
        [documents "registerShortcut(`save-as:$\{name}`"]
        [documents "registerShortcut(`copy:$\{name}`"]
    ==
  %-  zing
  %+  turn  needles
  |=  [source=tape needle=tape]
  (expect !>((has needle source)))
::
++  test-dialog-drag-contract
  ::  Every dialog moves by its header, or by its card where it has no
  ::  header -- Settings, Help, the file dialog that Open and Save As
  ::  share, the confirmation, and a consumer's own.  Each covers the
  ::  thing it asks about, which is what the user may need to see.
  ::
  ::  A transform, not a layout change, so the card's height bound, its
  ::  scrolling and the focus trap are untouched; pointer capture, as
  ::  the resizers use; the header's controls stay clickable; and
  ::  closing any of them returns it to the middle.
  =/  runtime  (trip runtime:ujs)
  =/  documents  (trip documents:ujs)
  =/  needles=(list [source=tape needle=tape])
    :~  [runtime "function enableDialogDrag(card)"]
        [runtime "card.querySelector?.('.pane-header') || card"]
        [runtime "closest?.('button, a, input, select')"]
        [runtime "handle.setPointerCapture?.(event.pointerId)"]
        [runtime "card.style.transform = offset.x || offset.y"]
        [runtime "function holdDialogs()"]
        [runtime "function resetDialogDrag(root)"]
        [runtime "function dialogCard(element)"]
        ::  closing any dialog recentres it, in one place
        [runtime "if (wasOpen) resetDialogDrag(element)"]
        [runtime "enableDialogDrag(elements.helpCard)"]
        [runtime "enableDialogDrag(elements.settingsCard)"]
        ::  a consumer's dialog unless it opts out
        [runtime "choices.drag !== false"]
        [runtime "holdDialogs();"]
        ::  Open, Save As and the confirmations
        [documents "function enableDocumentDrags()"]
        [documents "dialogCard(docElement('urui-file-dialog'))"]
        [documents "dialogCard(docElement('urui-confirm'))"]
        [documents "enableDocumentDrags();"]
    ==
  %-  zing
  %+  turn  needles
  |=  [source=tape needle=tape]
  (expect !>((has needle source)))
::
++  test-json-wire-contract
  ::  One POST and one envelope decode for every consumer route, with
  ::  the error carrying what the toast and the retry paths read.
  ::  Two consumers each had their own copy of this.
  =/  source  (trip runtime:ujs)
  =/  needles=(list tape)
    :~  "async function request(url, body, options = \{})"
        "function requestError(body, status)"
        "credentials: 'same-origin'"
        "'content-type': 'application/json'"
        "Server returned invalid JSON"
        "raised.retryable = Boolean(error.retryable)"
        "raised.code = error.code ?? null"
        "options.failed"
        "parsed?.ok === false"
    ==
  %-  zing
  %+  turn  needles
  |=  needle=tape
  (expect !>((has needle source)))
::
++  test-row-keys-and-tree-commands
  ::  Delete and Alt-Enter belong to the focused row, not to the chord
  ::  table: they mean something only there, and the dispatcher gates
  ::  on editor focus rather than on which control is focused.  This is
  ::  how Shift-F10 already works, through the browser's own
  ::  `contextmenu` on the focused element.
  ::
  ::  `display:{store}` and `refresh-tree` are commands, because a
  ::  chord for either is an app-wide one.
  =/  source  (trip documents:ujs)
  =/  needles=(list tape)
    :~  "file.addEventListener('keydown'"
        "event.altKey && event.key === 'Enter'"
        "event.key === 'Delete' && !docPaneReadOnly(name)"
        "docRemove(name, path)"
        "registerShortcut(`display:$\{name}`"
        "registerShortcut('refresh-tree'"
        "storeConfig.preview"
    ==
  %-  zing
  %+  turn  needles
  |=  needle=tape
  (expect !>((has needle source)))
::
++  test-key-badge-contract
  ::  A declared chord puts its binding on its control -- in
  ::  `aria-keyshortcuts`, in the tooltip, and as a <kbd> badge -- so a
  ::  rebind cannot leave a stale badge behind.  urui's own two
  ::  dialogs and `{store}-{action}` are found by convention; a
  ::  consumer's own control opts in with `data-chord`.
  =/  source  (trip runtime:ujs)
  =/  needles=(list tape)
    :~  "function applyKeyBadges()"
        "function chordControl(command)"
        "\{help: 'help', settings: 'settings'}"
        "`$\{store}-$\{action}`"
        "[data-chord="
        "setAttribute('aria-keyshortcuts', bindings.join(' '))"
        ::  a tip sets the wording; urui still supplies the key
        "!control.title.includes(bindings[0])"
        ::  one control may carry several bindings; the badge shows the
        ::  first and the tooltip lists them
        "bindings.join(' or ')"
        "badge.textContent = bindings[0]"
        ::  the visible badge is the header toolbar's alone
        "control.closest?.('.app-header')"
        "applyKeyBadges();"
    ==
  %-  zing
  %+  turn  needles
  |=  needle=tape
  (expect !>((has needle source)))
--
