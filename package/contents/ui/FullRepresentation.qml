import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// The popup. The tabbed shell needs the helper plugin (processes, colour
// schemes, KRunner, media). If it isn't installed the plain dashboard is shown
// with a note, so a broken install never leaves an empty popup.
Item {
    id: full

    property var engine
    property var cfg
    property bool expanded: false
    signal closeRequested()
    signal configureRequested()

    readonly property real weatherRow: cfg.weatherEnabled && cfg.weatherReadout ? 2 : 0
    Layout.minimumWidth: Kirigami.Units.gridUnit * 36
    Layout.minimumHeight: Kirigami.Units.gridUnit * 27
    Layout.preferredWidth: Kirigami.Units.gridUnit * 48
    Layout.preferredHeight: Kirigami.Units.gridUnit * (33 + weatherRow)

    HudBackground { anchors.fill: parent; engine: full.engine; cfg: full.cfg }

    Loader {
        id: shellLoader
        anchors.fill: parent
        Component.onCompleted: setSource("Shell.qml", {
            engine: full.engine,
            cfg: full.cfg,
            expanded: Qt.binding(() => full.expanded)
        })
    }
    Connections {
        target: shellLoader.item
        ignoreUnknownSignals: true
        function onCloseRequested() { full.closeRequested() }
        function onConfigureRequested() { full.configureRequested() }
    }

    Loader {
        anchors.fill: parent
        active: shellLoader.status === Loader.Error
        sourceComponent: ColumnLayout {
            anchors.fill: parent
            anchors.margins: Math.max(Kirigami.Units.largeSpacing, full.cfg.cornerRadius * 0.55)
            spacing: Kirigami.Units.largeSpacing
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: note.implicitHeight + Kirigami.Units.largeSpacing * 2
                radius: 8
                color: full.engine.alpha(full.engine.critCol, 0.18)
                Text {
                    id: note
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing
                    wrapMode: Text.WordWrap
                    color: full.engine.fg
                    text: "The helper plugin isn't installed, so only the dashboard is available. Run ./install.sh, then log out and back in."
                    font.pixelSize: Kirigami.Units.gridUnit * 0.8
                }
            }
            HomeTab {
                Layout.fillWidth: true
                Layout.fillHeight: true
                engine: full.engine
                cfg: full.cfg
                active: full.expanded
            }
        }
    }
}
