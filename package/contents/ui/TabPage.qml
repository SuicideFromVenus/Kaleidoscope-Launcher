import QtQuick

// Base for every tab: the shared palette and sizing, so tabs agree.
Item {
    id: page

    property var engine
    property var cfg
    // True while this tab is the one on screen. Tabs poll or load only then.
    property bool active: false

    signal closeRequested()
    signal configureRequested()

    readonly property real rad: Math.max(8, cfg.cornerRadius * 0.7)
    readonly property color surface: engine.alpha(engine.fg, 0.06)
    readonly property color surfaceHi: engine.alpha(engine.fg, 0.12)
    readonly property color accent: engine.colA
    readonly property color accentSoft: engine.alpha(engine.colA, 0.24)
    readonly property color onAccent: engine.lum(engine.colA) > 0.55 ? "#1b1e20" : "#ffffff"
}
