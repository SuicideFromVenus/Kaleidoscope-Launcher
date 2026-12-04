import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.kirigami as Kirigami

// The original dashboard: weather, wallpaper + visualizer, gauges, network.
// Laid out in two columns now that the popup is wider.
TabPage {
    id: full

    readonly property bool showBat: cfg.showBattery && engine.hasBattery
    readonly property bool anyGauge: cfg.showCpu || cfg.showRam || cfg.showGpu || cfg.showTemp || showBat
    readonly property int gaugeCount: (cfg.showCpu ? 1 : 0) + (cfg.showRam ? 1 : 0) + (cfg.showGpu ? 1 : 0) + (cfg.showTemp ? 1 : 0) + (showBat ? 1 : 0)
    readonly property string logoUrl: {
        var s = cfg.logoSource
        return s.length > 0 && s.charAt(0) === "/" ? "file://" + s : s
    }

    RowLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.largeSpacing

        // ---- left: title, weather, wallpaper + visualizer ------------------
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: Kirigami.Units.gridUnit * 20
            spacing: Kirigami.Units.largeSpacing

            RowLayout {
                Layout.fillWidth: true
                visible: cfg.showTitle
                Text {
                    text: cfg.titleText
                    color: engine.fg
                    font.pixelSize: Kirigami.Units.gridUnit * 1.1
                    font.weight: Font.DemiBold
                }
                Item { Layout.fillWidth: true }
                Rectangle {
                    width: 8; height: 8; radius: 4
                    color: engine.audioActive ? engine.gradientColor(0.5) : engine.fgDim
                    opacity: engine.audioActive ? 0.6 + engine.level * 0.4 : 0.5
                }
                Text {
                    text: engine.statusText
                    color: engine.fgDim
                    font.pixelSize: Kirigami.Units.gridUnit * 0.7
                }
            }

            WeatherReadout {
                Layout.fillWidth: true
                engine: full.engine
                cfg: full.cfg
            }

            Item {
                id: vizArea
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: Kirigami.Units.gridUnit * 5
                visible: cfg.vizEnabled || cfg.logoSource.length > 0 || cfg.overlaySource === "wallpaper"

                readonly property bool wallpaperShown: cfg.overlaySource === "wallpaper"
                    && wpLoader.item !== null && wpLoader.item.ready

                Loader {
                    id: wpLoader
                    anchors.fill: parent
                    active: cfg.overlaySource === "wallpaper"
                    visible: vizArea.wallpaperShown
                    sourceComponent: WallpaperLayer {
                        engine: full.engine
                        cfg: full.cfg
                        radius: Math.max(4, cfg.cornerRadius * 0.6)
                    }
                }

                Kirigami.Icon {
                    id: logo
                    visible: cfg.logoSource.length > 0 && !vizArea.wallpaperShown
                    anchors.centerIn: parent
                    source: full.logoUrl
                    fallback: "start-here-kde-symbolic"
                    width: Math.min(vizArea.width, vizArea.height) * cfg.logoScale / 100
                    height: width
                    isMask: cfg.logoTint
                    color: engine.logoCol
                    opacity: cfg.logoOpacity / 100
                    scale: cfg.logoPulse ? 1 + engine.bass * 0.06 : 1
                    layer.enabled: cfg.showHalo && cfg.glowIntensity > 1
                    layer.effect: MultiEffect {
                        shadowEnabled: true
                        shadowColor: engine.glowCol
                        shadowBlur: 1.0
                        shadowOpacity: cfg.glowIntensity / 100 * (0.5 + engine.bass * 0.5)
                        shadowHorizontalOffset: 0
                        shadowVerticalOffset: 0
                    }
                }

                Visualizer {
                    anchors.fill: parent
                    visible: cfg.vizEnabled
                    engine: full.engine
                    cfg: full.cfg
                    opacity: cfg.fadeWhenIdle && !engine.audioActive && !cfg.demoWhenIdle ? 0.25 : 1
                    Behavior on opacity { NumberAnimation { duration: 600 } }
                }
            }
        }

        // ---- right: now playing, gauges, network ---------------------------
        ColumnLayout {
            Layout.fillHeight: true
            Layout.preferredWidth: Kirigami.Units.gridUnit * 15
            Layout.maximumWidth: Kirigami.Units.gridUnit * 19
            spacing: Kirigami.Units.largeSpacing

            // Loaded on demand: it needs the helper plugin, and the dashboard
            // should still work without it.
            Loader {
                id: mediaLoader
                Layout.fillWidth: true
                Layout.preferredHeight: item ? item.implicitHeight : 0
                visible: item !== null && item.shown
                Component.onCompleted: setSource("MediaCard.qml", {
                    engine: full.engine,
                    rad: Qt.binding(() => full.rad),
                    active: Qt.binding(() => full.active),
                    width: Qt.binding(() => mediaLoader.width)
                })
            }

            GridLayout {
                Layout.fillWidth: true
                visible: full.anyGauge
                columns: cfg.gaugeStyle === "arc" ? Math.max(1, Math.min(3, full.gaugeCount)) : 1
                columnSpacing: Kirigami.Units.smallSpacing
                rowSpacing: Kirigami.Units.smallSpacing

                Gauge {
                    visible: cfg.showCpu
                    Layout.fillWidth: true
                    engine: full.engine; cfg: full.cfg
                    label: "CPU"; value: engine.cpu
                }
                Gauge {
                    visible: cfg.showRam
                    Layout.fillWidth: true
                    engine: full.engine; cfg: full.cfg
                    label: "RAM"; value: engine.ram
                }
                Gauge {
                    visible: cfg.showGpu
                    Layout.fillWidth: true
                    engine: full.engine; cfg: full.cfg
                    label: "GPU"; value: engine.gpu
                    valueText: engine.hasGpu ? Math.round(engine.gpu * 100) + "%" : "–"
                }
                Gauge {
                    visible: cfg.showTemp
                    Layout.fillWidth: true
                    engine: full.engine; cfg: full.cfg
                    label: "Temp"; value: engine.temp
                    valueText: engine.hasTemp ? Math.round(engine.tempC) + "°" : "–"
                }
                Gauge {
                    visible: full.showBat
                    Layout.fillWidth: true
                    engine: full.engine; cfg: full.cfg
                    label: "BAT"; value: engine.battery
                    battery: true
                    charging: engine.batteryCharging
                    valueText: Math.round(engine.battery * 100) + "%" + (engine.batteryCharging ? " ⚡" : "")
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: cfg.showNet
                spacing: Kirigami.Units.smallSpacing

                Repeater {
                    model: [
                        { arrow: "↓", down: true },
                        { arrow: "↑", down: false }
                    ]
                    delegate: ColumnLayout {
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: 0
                        Text {
                            text: modelData.arrow + " " + (modelData.down ? engine.downText : engine.upText)
                            color: engine.fg
                            font.pixelSize: Kirigami.Units.gridUnit * 0.8
                        }
                        Sparkline {
                            Layout.fillWidth: true
                            Layout.preferredHeight: Kirigami.Units.gridUnit * 1.6
                            history: modelData.down ? engine.downHist : engine.upHist
                            color: modelData.down ? engine.netDownCol : engine.netUpCol
                        }
                    }
                }
            }

            Item { Layout.fillHeight: true }
        }
    }

    // Rain / snow / storm / fog over the dashboard only.
    WeatherOverlay {
        anchors.fill: parent
        engine: full.engine
        cfg: full.cfg
    }
}
