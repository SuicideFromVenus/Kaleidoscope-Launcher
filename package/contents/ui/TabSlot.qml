import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Hosts one panel. A panel that fails to load (usually because the helper
// plugin isn't installed) shows what went wrong instead of taking the whole
// popup down with it.
Loader {
    id: slot

    property string page: ""
    property var engine
    property var cfg
    property bool pageActive: false
    property bool visited: false
    property string errorText: ""
    signal closeRequested()
    signal configureRequested()

    active: visited
    onPageActiveChanged: if (pageActive) visited = true
    Component.onCompleted: {
        if (pageActive) visited = true
        setSource(page, {
            engine: slot.engine,
            cfg: slot.cfg,
            active: Qt.binding(() => slot.pageActive)
        })
    }
    onStatusChanged: {
        if (status === Loader.Error) {
            var c = Qt.createComponent(page)
            errorText = c.errorString()
        }
    }

    Connections {
        target: slot.item
        ignoreUnknownSignals: true
        function onCloseRequested() { slot.closeRequested() }
        function onConfigureRequested() { slot.configureRequested() }
    }

    Rectangle {
        anchors.fill: parent
        visible: slot.status === Loader.Error
        radius: 10
        color: slot.engine.alpha(slot.engine.fg, 0.06)
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing * 2
            spacing: Kirigami.Units.largeSpacing
            Text {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: slot.engine.fg
                font.pixelSize: Kirigami.Units.gridUnit * 1.0
                font.weight: Font.DemiBold
                text: "This panel couldn't load"
            }
            Text {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: slot.engine.fgDim
                font.pixelSize: Kirigami.Units.gridUnit * 0.8
                text: "It needs the helper plugin. Run ./install.sh, then log out and back in."
            }
            Text {
                Layout.fillWidth: true
                Layout.fillHeight: true
                wrapMode: Text.WrapAnywhere
                elide: Text.ElideRight
                color: slot.engine.fgDim
                font.pixelSize: Kirigami.Units.gridUnit * 0.65
                font.family: "monospace"
                text: slot.errorText
            }
        }
    }
}
