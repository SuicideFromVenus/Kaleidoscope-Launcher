import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import "Focus.js" as Focus

// A toggle or action tile: round icon, a label and a one-line state.
Rectangle {
    id: tile

    property var engine
    property real rad: 12
    property string icon: ""
    property string label: ""
    property string subtitle: ""
    property bool checked: false
    property bool available: true
    readonly property color onAccent: engine.lum(engine.colA) > 0.55 ? "#1b1e20" : "#ffffff"
    signal clicked()

    activeFocusOnTab: available
    Keys.onReturnPressed: if (tile.available) clicked()
    Keys.onEnterPressed: if (tile.available) clicked()
    Keys.onSpacePressed: if (tile.available) clicked()
    onActiveFocusChanged: if (activeFocus) Focus.ensureVisible(tile)

    implicitHeight: Kirigami.Units.gridUnit * 3.6
    radius: rad
    opacity: available ? 1 : 0.45
    color: checked ? engine.alpha(engine.colA, 0.24)
         : (area.containsMouse && available ? engine.alpha(engine.fg, 0.12) : engine.alpha(engine.fg, 0.06))
    border.width: checked ? 1 : 0
    border.color: engine.alpha(engine.colA, 0.8)
    Behavior on color { ColorAnimation { duration: 120 } }

    RowLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.largeSpacing

        Rectangle {
            Layout.preferredWidth: Kirigami.Units.gridUnit * 2.1
            Layout.preferredHeight: Layout.preferredWidth
            radius: width / 2
            color: tile.checked ? engine.colA : engine.alpha(engine.fg, 0.10)
            Kirigami.Icon {
                anchors.centerIn: parent
                width: Kirigami.Units.iconSizes.smallMedium
                height: width
                source: tile.icon
                fallback: "applications-other"
                isMask: true
                color: tile.checked ? tile.onAccent : engine.fg
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Text {
                Layout.fillWidth: true
                text: tile.label
                color: engine.fg
                elide: Text.ElideRight
                font.pixelSize: Kirigami.Units.gridUnit * 0.85
                font.weight: Font.DemiBold
            }
            Text {
                Layout.fillWidth: true
                visible: text.length > 0
                text: tile.subtitle
                color: engine.fgDim
                elide: Text.ElideRight
                font.pixelSize: Kirigami.Units.gridUnit * 0.7
            }
        }
    }


    // Keyboard focus ring
    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: "transparent"
        border.width: 2
        border.color: engine.fg
        visible: parent.activeFocus
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        enabled: tile.available
        cursorShape: Qt.PointingHandCursor
        onClicked: tile.clicked()
    }
    QQC2.ToolTip.visible: area.containsMouse && tile.label.length > 0
    QQC2.ToolTip.delay: 600
    QQC2.ToolTip.text: tile.label
}
