import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.kirigami as Kirigami

// One metric. "arc" style is a dial, "bar" style is a slim gradient bar.
Item {
    id: g

    property var engine
    property var cfg
    property string label: ""
    property real value: 0
    property string valueText: Math.round(value * 100) + "%"
    property real shown: value
    property bool battery: false     // low values are bad, charging is good
    property bool charging: false
    readonly property bool arcStyle: cfg.gaugeStyle === "arc"
    readonly property color accent: battery ? engine.batteryColor(shown, charging) : engine.levelColor(shown)

    Behavior on shown { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
    onShownChanged: arc.requestPaint()
    onAccentChanged: arc.requestPaint()
    Connections {
        target: g.engine
        function onFgChanged() { arc.requestPaint() }
        function onTrackChanged() { arc.requestPaint() }
    }

    implicitHeight: arcStyle ? Kirigami.Units.gridUnit * 5.5 : Kirigami.Units.gridUnit * 1.7

    // ---- arc dial --------------------------------------------------------
    Item {
        anchors.fill: parent
        visible: g.arcStyle

        MultiEffect {
            anchors.fill: arc
            source: arc
            visible: g.cfg.glowIntensity > 1
            blurEnabled: true
            blurMax: 24
            blur: 0.8
            brightness: 0.2
            opacity: Math.min(1, g.cfg.glowIntensity / 100)
            autoPaddingEnabled: false
        }
        Canvas {
            id: arc
            anchors.fill: parent
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                var cx = width / 2, cy = height / 2
                var R = Math.min(width, height) / 2 - 5
                if (R < 10) return
                var a0 = 0.75 * Math.PI, sweep = 1.5 * Math.PI
                ctx.lineCap = "round"
                ctx.lineWidth = 3
                ctx.strokeStyle = g.engine.track
                ctx.beginPath(); ctx.arc(cx, cy, R, a0, a0 + sweep); ctx.stroke()
                ctx.lineWidth = 5
                ctx.strokeStyle = g.accent
                if (g.shown > 0.004) { ctx.beginPath(); ctx.arc(cx, cy, R, a0, a0 + sweep * g.shown); ctx.stroke() }
            }
        }
        ColumnLayout {
            anchors.centerIn: parent
            spacing: 0
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: g.valueText
                color: g.engine.fg
                font.pixelSize: Math.max(11, Math.min(g.width, g.height) * 0.22)
                font.weight: Font.DemiBold
            }
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: g.label
                color: g.engine.fgDim
                font.pixelSize: Math.max(9, Math.min(g.width, g.height) * 0.12)
            }
        }
    }

    // ---- slim bar --------------------------------------------------------
    ColumnLayout {
        anchors.fill: parent
        visible: !g.arcStyle
        spacing: 2
        RowLayout {
            Layout.fillWidth: true
            Text { text: g.label; color: g.engine.fgDim; font.pixelSize: Kirigami.Units.gridUnit * 0.7; Layout.fillWidth: true }
            Text { text: g.valueText; color: g.engine.fg; font.pixelSize: Kirigami.Units.gridUnit * 0.75; font.weight: Font.DemiBold }
        }
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 6
            Rectangle { anchors.fill: parent; radius: height / 2; color: g.engine.track }
            Rectangle {
                width: Math.max(parent.height, parent.width * g.shown)
                height: parent.height
                radius: height / 2
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: g.engine.gradientColor(0.1) }
                    GradientStop { position: 1; color: g.accent }
                }
                layer.enabled: g.cfg.glowIntensity > 1
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: g.accent
                    shadowBlur: 0.8
                    shadowOpacity: g.cfg.glowIntensity / 100
                    shadowVerticalOffset: 0
                    shadowHorizontalOffset: 0
                }
            }
        }
    }
}
