import QtQuick

// Glass / solid / transparent panel fill. "plasma" draws nothing here, so the
// system theme's own frame shows through.
// The panel icon reuses this as its backdrop tile via the override properties.
//
// Glass is built from four layers, each with its own setting:
//   base fill      backgroundOpacity  how see-through the pane is
//   accent tint    glassTint          palette wash over the base (if accentTint)
//   sheen          glassSheen         soft light falling from the top edge
//   edge highlight glassBorder        thin bright rim around the pane
Item {
    id: bg
    property var engine
    property var cfg
    property string styleOverride: ""
    property real radiusOverride: -1

    readonly property string style: styleOverride.length > 0 ? styleOverride : cfg.backgroundStyle
    readonly property real r: radiusOverride >= 0 ? radiusOverride : cfg.cornerRadius
    readonly property bool glass: style === "glass"

    // Settings as 0..1 fractions; fall back to the old look if a key is missing.
    readonly property real opac: cfg.backgroundOpacity / 100
    readonly property real tint: (cfg.glassTint !== undefined ? cfg.glassTint : 40) / 100
    readonly property real rim: (cfg.glassBorder !== undefined ? cfg.glassBorder : 0) / 100
    readonly property int rimWidth: cfg.glassBorderWidth !== undefined ? Math.max(1, cfg.glassBorderWidth) : 1
    readonly property real sheen: (cfg.glassSheen !== undefined ? cfg.glassSheen : 0) / 100

    // Base fill
    Rectangle {
        anchors.fill: parent
        visible: bg.glass || bg.style === "solid"
        radius: bg.r
        color: engine.alpha(engine.baseCol, bg.style === "solid" ? 1 : bg.opac)
    }
    // Accent tint (default strength 40% reproduces the original look)
    Rectangle {
        anchors.fill: parent
        visible: bg.glass && cfg.accentTint && bg.tint > 0
        radius: bg.r
        gradient: Gradient {
            GradientStop { position: 0; color: engine.alpha(engine.colA, 0.25 * bg.tint * bg.opac + 0.05 * bg.tint) }
            GradientStop { position: 1; color: engine.alpha(engine.colC, 0.15 * bg.tint * bg.opac) }
        }
    }
    // Sheen: light from above, fading out by mid-pane
    Rectangle {
        anchors.fill: parent
        visible: bg.glass && bg.sheen > 0
        radius: bg.r
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.22 * bg.sheen) }
            GradientStop { position: 0.45; color: Qt.rgba(1, 1, 1, 0.04 * bg.sheen) }
            GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0) }
        }
    }
    // Edge highlight
    Rectangle {
        anchors.fill: parent
        visible: bg.glass && bg.rim > 0
        radius: bg.r
        color: "transparent"
        border.width: bg.rimWidth
        border.color: Qt.rgba(1, 1, 1, 0.5 * bg.rim)
    }
}
