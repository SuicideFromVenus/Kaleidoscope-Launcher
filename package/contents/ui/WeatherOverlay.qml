import QtQuick
import org.kde.kirigami as Kirigami

// Rain / snow / thunderstorm / fog drawn over the popup.
//
// Built from plain scene-graph items positioned from ONE shared clock
// (FrameAnimation), so there is no per-frame Canvas repaint and the cost
// is a few hundred small rectangles. Everything is sized in grid units and
// particle counts follow the popup's area, so it scales with DPI and with the
// widget being resized. Drops lean with the real wind direction and speed.
// Turned off entirely when Plasma's animation speed is set to instant.
Item {
    id: ov

    property var engine
    property var cfg

    readonly property var wx: engine.weather
    readonly property string kind: wx.kind
    readonly property real lvl: Math.max(0, Math.min(1.5, wx.level * cfg.weatherIntensity / 100))
    readonly property real drift: wx.drift

    readonly property real gu: Kirigami.Units.gridUnit
    readonly property real area: (width / gu) * (height / gu)
    readonly property bool motionOk: Kirigami.Units.longDuration > 0

    // Keep showing the previous effect while it fades out.
    property string shownKind: "none"
    onKindChanged: if (kind !== "none") shownKind = kind

    readonly property bool rainy: shownKind === "rain" || shownKind === "storm"
    readonly property int rainCount: lvl < 0.02 ? 0 : Math.min(320, Math.max(8, Math.round(area * (0.04 + 0.16 * lvl))))
    readonly property int snowCount: lvl < 0.02 ? 0 : Math.min(260, Math.max(8, Math.round(area * (0.03 + 0.12 * lvl))))
    readonly property real rainSpeed: gu * (22 + 14 * lvl)
    readonly property real snowSpeed: gu * (2.2 + 3.0 * lvl)
    readonly property real alphaScale: Math.min(1.2, 0.55 + 0.6 * lvl)

    readonly property color rainColor: engine.mix(engine.fg, engine.weatherCol, 0.35)
    readonly property color snowColor: engine.mix(engine.fg, engine.weatherCol, 0.2)
    readonly property color fogColor: engine.mix(engine.fg, engine.weatherCol, 0.15)
    readonly property color flashColor: engine.mix(Qt.color("#ffffff"), engine.weatherCol, 0.3)

    property real time: 0

    enabled: false
    clip: true
    opacity: kind !== "none" && motionOk && width > 0 && height > 0 ? 1 : 0
    visible: opacity > 0.01
    Behavior on opacity { NumberAnimation { duration: Kirigami.Units.veryLongDuration } }

    // Stable pseudo-random per particle, so changing the count doesn't reshuffle.
    function rnd(i, k) {
        var x = Math.sin(i * 12.9898 + k * 78.233) * 43758.5453
        return x - Math.floor(x)
    }

    FrameAnimation {
        running: ov.visible
        onTriggered: ov.time += frameTime
    }

    // ---- rain (also used by thunderstorms) --------------------------------
    Repeater {
        model: ov.rainy ? ov.rainCount : 0
        delegate: Rectangle {
            required property int index
            readonly property real r1: ov.rnd(index, 1)
            readonly property real r2: ov.rnd(index, 2)
            readonly property real r3: ov.rnd(index, 3)
            readonly property real r4: ov.rnd(index, 4)
            readonly property real len: ov.gu * (0.8 + 0.9 * r3)
            readonly property real travel: ov.height + 2 * len
            readonly property real p: (r2 + ov.time * ov.rainSpeed * (0.8 + 0.4 * r1) / travel) % 1

            width: Math.max(1, Math.round(ov.gu * 0.07))
            height: len
            radius: width / 2
            color: ov.rainColor
            opacity: (0.16 + 0.34 * r3) * ov.alphaScale
            rotation: -Math.atan(ov.drift) * 180 / Math.PI
            y: p * travel - len
            x: r4 * (ov.width + Math.abs(ov.drift) * ov.height) - Math.max(0, ov.drift) * ov.height + ov.drift * y
        }
    }

    // ---- snow ------------------------------------------------------------
    Repeater {
        model: ov.shownKind === "snow" ? ov.snowCount : 0
        delegate: Rectangle {
            required property int index
            readonly property real r1: ov.rnd(index, 1)
            readonly property real r2: ov.rnd(index, 2)
            readonly property real r3: ov.rnd(index, 3)
            readonly property real r4: ov.rnd(index, 4)
            readonly property real r5: ov.rnd(index, 5)
            readonly property real r6: ov.rnd(index, 6)
            readonly property real size: ov.gu * (0.15 + 0.25 * r3)
            readonly property real travel: ov.height + 2 * size
            readonly property real p: (r2 + ov.time * ov.snowSpeed * (0.6 + 0.8 * r1) / travel) % 1
            readonly property real sway: Math.sin(ov.time * (0.6 + 0.9 * r5) + r6 * 6.2832) * ov.gu * (0.6 + 0.8 * r4)

            width: size
            height: size
            radius: size / 2
            color: ov.snowColor
            opacity: (0.35 + 0.5 * r4) * Math.min(1, ov.alphaScale + 0.2)
            y: p * travel - size
            x: r4 * ov.width + ov.drift * y * 0.6 + sway
        }
    }

    // ---- fog: slow drifting soft bands -----------------------------------
    Repeater {
        model: ov.shownKind === "fog" ? 3 : 0
        delegate: Rectangle {
            required property int index
            width: ov.width * 1.6
            height: ov.height * 0.45
            y: ov.height * (0.05 + 0.3 * index)
            x: -ov.width * 0.3 + Math.sin(ov.time * 0.05 * (1 + index * 0.4) + index * 2) * ov.width * 0.2
            opacity: 0.05 + 0.10 * ov.lvl
            gradient: Gradient {
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.5; color: ov.fogColor }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }
    }

    // ---- lightning: one soft flash every 5-14 s, never a strobe ---------
    Rectangle {
        id: flash
        anchors.fill: parent
        color: ov.flashColor
        opacity: 0
    }
    SequentialAnimation {
        id: bolt
        NumberAnimation { target: flash; property: "opacity"; to: 0.2; duration: 60 }
        NumberAnimation { target: flash; property: "opacity"; to: 0; duration: 650; easing.type: Easing.OutQuad }
    }
    Timer {
        running: ov.visible && ov.shownKind === "storm" && ov.cfg.weatherLightning
        repeat: true
        interval: 6000
        onTriggered: { bolt.restart(); interval = 5000 + Math.random() * 9000 }
    }
}
