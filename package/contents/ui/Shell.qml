import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "Focus.js" as Focus

// The popup: a search bar on top (KRunner), an icon rail on the left, one
// panel at a time on the right. Typing anywhere goes to the search bar, and
// results cover the panels until the text is cleared.
Item {
    id: shell

    property var engine
    property var cfg
    property bool expanded: false
    signal closeRequested()
    signal configureRequested()

    readonly property real rad: Math.max(8, cfg.cornerRadius * 0.7)
    readonly property real margin: Math.max(Kirigami.Units.largeSpacing, cfg.cornerRadius * 0.55)

    readonly property var tabs: [
        { id: "home", label: "Home", icon: "go-home", words: "home dashboard monitor cpu memory ram gpu network weather music" },
        { id: "themes", label: "Themes", icon: "preferences-desktop-theme-global", words: "theme themes colour color scheme dark light accent" },
        { id: "wallpaper", label: "Wallpaper", icon: "preferences-desktop-wallpaper", words: "wallpaper background image picture" },
        { id: "controls", label: "Controls", icon: "preferences-desktop", words: "controls wifi wi-fi bluetooth volume sound brightness night light power profile awake caffeine" },
        { id: "audio", label: "Audio", icon: "audio-volume-high", words: "audio sound volume mixer apps app application per-app output speaker speakers headphones mute master" },
        { id: "media", label: "Media", icon: "multimedia-player", words: "media music player now playing song track spotify play pause next previous skip album artist mpris" },
        { id: "settings", label: "Settings", icon: "preferences-system", words: "settings preferences system configure" },
        { id: "session", label: "Session", icon: "system-shutdown", words: "session lock logout log out shutdown shut down restart reboot sleep suspend power" }
    ]

    function indexOfTab(id) {
        for (var i = 0; i < tabs.length; i++) if (tabs[i].id === id) return i
        return 0
    }
    property int tab: indexOfTab(cfg.startTab)

    // The search backend lives in the helper plugin. It is loaded through a
    // Loader so that a missing plugin only disables search; the rail and the
    // panels still show.
    Loader {
        id: runnerLoader
        source: "RunnerBackend.qml"
    }
    Connections {
        target: runnerLoader.item
        ignoreUnknownSignals: true
        function onUpdated() { shell.rebuild() }
        function onResultsArrived() {
            shell.lastResultAt = Date.now()
            shell.stale = false
        }
    }
    readonly property bool pluginMissing: runnerLoader.status === Loader.Error
    readonly property bool runnerAvailable: runnerLoader.item !== null && runnerLoader.item.available
    readonly property bool runnerBusy: runnerLoader.item !== null && runnerLoader.item.busy
    readonly property var runnerResults: runnerLoader.item !== null ? runnerLoader.item.results : []

    // ---- search ----------------------------------------------------------
    property bool userMoved: false
    // Enter was pressed before KRunner had answered for the current text.
    property bool pendingEnter: false
    property double pendingSince: 0
    // `stale`: the query was sent but no results have come back for it yet,
    // so the list on screen belongs to an older query. KRunner's own "busy"
    // flag can say "done" before that happens, so it can't be trusted alone.
    property bool stale: false
    property string lastPushed: ""
    property double pushAt: 0
    property double lastResultAt: 0
    readonly property string queryText: search.text.trim()
    // Read straight from the field: bindings and signal handlers don't run in a
    // guaranteed order, and these functions run from a text-changed handler.
    function currentQuery() { return search.text.trim() }

    ListModel { id: resultModel }

    function rebuild() {
        resultModel.clear()
        var q = currentQuery().toLowerCase()
        if (q.length === 0) return

        // Panels of this popup that match the text ("themes", "wifi", "shutdown"...)
        for (var i = 0; i < tabs.length; i++) {
            var t = tabs[i]
            var hit = t.label.toLowerCase().indexOf(q) === 0
            if (!hit && q.length >= 2) {
                var w = t.words.split(" ")
                for (var k = 0; k < w.length && !hit; k++) hit = w[k].indexOf(q) === 0
            }
            if (hit)
                resultModel.append({ category: "Panels", text: t.label, subtext: "Open this panel", icon: t.icon, runnerIndex: -1, tabId: t.id })
        }
        var r = runnerResults
        for (var j = 0; j < r.length; j++)
            resultModel.append({ category: r[j].category, text: r[j].text, subtext: r[j].subtext, icon: r[j].icon, runnerIndex: r[j].index, tabId: "" })

        if (!userMoved) results.currentIndex = 0
    }

    Timer {
        id: debounce
        interval: 90
        onTriggered: shell.pushQuery()
    }

    function onSearchChanged() {
        userMoved = false
        pendingEnter = false
        enterPoll.stop()
        if (currentQuery().length === 0) {
            debounce.stop()
            lastPushed = ""
            stale = false
            if (runnerLoader.item) runnerLoader.item.clear()
            rebuild()
        } else {
            rebuild()               // local "Panels" matches are instant
            debounce.restart()
        }
    }

    // Send the current text to KRunner now.
    function pushQuery() {
        var r = runnerLoader.item
        if (!r) return
        var t = currentQuery()
        if (t !== lastPushed) {
            lastPushed = t
            stale = t.length > 0
            pushAt = Date.now()
        }
        r.query = search.text
    }

    // Are the results on screen the final answer for the current text?
    function enterReady() {
        var r = runnerLoader.item
        if (!r) return true
        if (r.busy) return false
        var now = Date.now()
        // Sent but nothing came back: give KRunner a moment, then accept that
        // there may simply be no runner results (panel matches still count).
        if (stale) return now - pushAt > 600
        return now - lastResultAt > 120
    }

    // Enter in the search field. The list on screen can be stale (the query is
    // debounced and KRunner answers asynchronously), so instead of running
    // whatever is highlighted, wait until the results are for this text.
    function accept() {
        if (currentQuery().length === 0) return
        if (debounce.running) { debounce.stop(); pushQuery() }
        if (enterReady()) { activate(results.currentIndex); return }
        pendingEnter = true
        pendingSince = Date.now()
        enterPoll.start()
    }

    Timer {
        id: enterPoll
        interval: 40
        repeat: true
        onTriggered: {
            if (!shell.pendingEnter) { stop(); return }
            if (shell.enterReady() || Date.now() - shell.pendingSince > 1500) {
                stop()
                shell.pendingEnter = false
                shell.activate(results.currentIndex)
            }
        }
    }

    function activate(i) {
        if (i < 0 || i >= resultModel.count) return
        var item = resultModel.get(i)
        if (item.tabId !== "") {
            tab = indexOfTab(item.tabId)
            search.text = ""
            return
        }
        if (runnerLoader.item && runnerLoader.item.run(item.runnerIndex)) {
            search.text = ""
            shell.closeRequested()
        }
    }

    // Always open on the start panel (Home by default), with the search box focused.
    onExpandedChanged: {
        tab = indexOfTab(cfg.startTab)
        if (expanded) Qt.callLater(search.focusField)
        else search.text = ""
    }

    // ---- keyboard navigation -------------------------------------------
    // Down/Right = next control, Up/Left = previous, Enter/Space = activate.
    // Every Tile, Chip, rail button, theme/wallpaper cell and swatch takes
    // keyboard focus, so one rule covers the whole popup.
    function navigate(forward) {
        var w = shell.Window.window
        var cur = w ? w.activeFocusItem : null
        if (!cur) { search.focusField(); return }
        var n = cur.nextItemInFocusChain(forward)
        if (n && n !== cur)
            n.forceActiveFocus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason)
    }
    // Move focus from the rail into the current panel's first control.
    function focusPanel() {
        var p = panels.children[tab]
        if (!p) return
        p.forceActiveFocus()
        var n = p.nextItemInFocusChain(true)
        if (n && Focus.isInside(n, p)) n.forceActiveFocus(Qt.TabFocusReason)
    }
    Component.onCompleted: if (expanded) Qt.callLater(search.focusField)

    // Typing with no field focused (after clicking a tile, say) starts a search.
    focus: true
    Keys.onPressed: event => {
        // Arrow keys nobody else wanted (a slider keeps Left/Right for itself)
        if (event.key === Qt.Key_Down || event.key === Qt.Key_Right) { navigate(true); event.accepted = true; return }
        if (event.key === Qt.Key_Up || event.key === Qt.Key_Left) { navigate(false); event.accepted = true; return }
        if (event.key === Qt.Key_Escape) {
            if (!search.activeFocus) search.focusField()
            else shell.closeRequested()
            event.accepted = true
            return
        }
        var printable = event.text.length > 0 && event.text.charCodeAt(0) >= 32
        if (printable && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) {
            search.insert(event.text)
            event.accepted = true
        }
    }

    // ---- layout ------------------------------------------------------------
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: shell.margin
        spacing: Kirigami.Units.largeSpacing

        SearchBar {
            id: search
            Layout.fillWidth: true
            engine: shell.engine
            placeholder: shell.runnerAvailable ? "Search apps, settings, files, calculations…" : "Search panels (apps and files need KRunner, see README)"
            busy: shell.runnerBusy && shell.queryText.length > 0
            onTextChanged: shell.onSearchChanged()
            onMoveDown: { if (shell.queryText.length === 0) shell.navigate(true); else { shell.userMoved = true; results.move(1) } }
            onMoveUp: { if (shell.queryText.length === 0) shell.navigate(false); else { shell.userMoved = true; results.move(-1) } }
            onNavigate: forward => shell.navigate(forward)
            onAccepted: shell.accept()
            onEscaped: {
                if (text.length > 0) text = ""
                else shell.closeRequested()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            visible: shell.pluginMissing || (runnerLoader.status === Loader.Ready && !shell.runnerAvailable)
            implicitHeight: banner.implicitHeight + Kirigami.Units.largeSpacing * 2
            radius: 8
            color: engine.alpha(engine.critCol, 0.18)
            Text {
                id: banner
                anchors.fill: parent
                anchors.margins: Kirigami.Units.largeSpacing
                wrapMode: Text.WordWrap
                color: engine.fg
                font.pixelSize: Kirigami.Units.gridUnit * 0.75
                text: shell.pluginMissing
                    ? "Helper plugin not loaded, so most panels and search are unavailable. Run ./install.sh, then log out and back in."
                    : "The plugin was built without KRunner, so search only finds panels. Install the KRunner dev package (krunner / kf6-krunner-devel / libkf6runner-dev) and re-run ./install.sh."
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Kirigami.Units.largeSpacing

            // ---- rail ---------------------------------------------------------
            ColumnLayout {
                Layout.fillHeight: true
                Layout.alignment: Qt.AlignTop
                spacing: Kirigami.Units.smallSpacing

                Repeater {
                    model: shell.tabs
                    delegate: RailButton {
                        required property int index
                        required property var modelData
                        engine: shell.engine
                        icon: modelData.icon
                        label: modelData.label
                        selected: shell.tab === index && shell.queryText.length === 0
                        onClicked: { search.text = ""; shell.tab = index }
                        onActiveFocusChanged: if (activeFocus) { search.text = ""; shell.tab = index }
                        onPanelRequested: shell.focusPanel()
                    }
                }
                Item { Layout.fillHeight: true }
                RailButton {
                    engine: shell.engine
                    icon: "configure"
                    label: "Configure"
                    onClicked: shell.configureRequested()
                }
            }

            // ---- panels + results -------------------------------------------
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                StackLayout {
                    id: panels
                    anchors.fill: parent
                    currentIndex: shell.tab

                    TabSlot {
                        page: "HomeTab.qml"; engine: shell.engine; cfg: shell.cfg
                        pageActive: shell.expanded && shell.tab === 0 && shell.queryText.length === 0
                    }
                    TabSlot {
                        page: "ThemesTab.qml"; engine: shell.engine; cfg: shell.cfg
                        pageActive: shell.expanded && shell.tab === 1 && shell.queryText.length === 0
                    }
                    TabSlot {
                        page: "WallpaperTab.qml"; engine: shell.engine; cfg: shell.cfg
                        pageActive: shell.expanded && shell.tab === 2 && shell.queryText.length === 0
                        onConfigureRequested: shell.configureRequested()
                    }
                    TabSlot {
                        page: "ControlsTab.qml"; engine: shell.engine; cfg: shell.cfg
                        pageActive: shell.expanded && shell.tab === 3 && shell.queryText.length === 0
                    }
                    TabSlot {
                        page: "AudioTab.qml"; engine: shell.engine; cfg: shell.cfg
                        pageActive: shell.expanded && shell.tab === 4 && shell.queryText.length === 0
                    }
                    TabSlot {
                        page: "MediaTab.qml"; engine: shell.engine; cfg: shell.cfg
                        pageActive: shell.expanded && shell.tab === 5 && shell.queryText.length === 0
                    }
                    TabSlot {
                        page: "SettingsTab.qml"; engine: shell.engine; cfg: shell.cfg
                        pageActive: shell.expanded && shell.tab === 6 && shell.queryText.length === 0
                        onCloseRequested: shell.closeRequested()
                    }
                    TabSlot {
                        page: "SessionTab.qml"; engine: shell.engine; cfg: shell.cfg
                        pageActive: shell.expanded && shell.tab === 7 && shell.queryText.length === 0
                        onCloseRequested: shell.closeRequested()
                    }
                }

                ResultsList {
                    id: results
                    anchors.fill: parent
                    visible: shell.queryText.length > 0
                    engine: shell.engine
                    rad: shell.rad
                    model: resultModel
                    emptyText: shell.runnerBusy ? "Searching…" : "Nothing found for “" + shell.queryText + "”"
                    onActivated: i => shell.activate(i)
                }
            }
        }
    }
}
