import QtQuick

// Glass / solid / transparent panel fill. "plasma" draws nothing here, so the
// system theme's own frame shows through.
// The panel icon reuses this as its backdrop tile via the override properties.
Item {
    id: bg
    property var engine
    property var cfg
    property string styleOverride: ""
    property real radiusOverride: -1

    readonly property string style: styleOverride.length > 0 ? styleOverride : cfg.backgroundStyle
    readonly property real r: radiusOverride >= 0 ? radiusOverride : cfg.cornerRadius

    Rectangle {
        anchors.fill: parent
        visible: bg.style === "glass" || bg.style === "solid"
        radius: bg.r
        color: engine.alpha(engine.baseCol, bg.style === "solid" ? 1 : cfg.backgroundOpacity / 100)
    }
    Rectangle {
        anchors.fill: parent
        visible: bg.style === "glass" && cfg.accentTint
        radius: bg.r
        gradient: Gradient {
            GradientStop { position: 0; color: engine.alpha(engine.colA, 0.10 * cfg.backgroundOpacity / 100 + 0.02) }
            GradientStop { position: 1; color: engine.alpha(engine.colC, 0.06 * cfg.backgroundOpacity / 100) }
        }
    }
}
