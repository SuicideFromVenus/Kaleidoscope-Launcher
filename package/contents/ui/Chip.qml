import QtQuick
import org.kde.kirigami as Kirigami
import "Focus.js" as Focus

// A small pill used for filters and option pickers.
Rectangle {
    id: chip

    property var engine
    property string text: ""
    property bool checked: false
    property bool available: true
    readonly property color onAccent: engine.lum(engine.colA) > 0.55 ? "#1b1e20" : "#ffffff"
    signal clicked()

    activeFocusOnTab: available
    Keys.onReturnPressed: if (chip.available) clicked()
    Keys.onEnterPressed: if (chip.available) clicked()
    Keys.onSpacePressed: if (chip.available) clicked()
    onActiveFocusChanged: if (activeFocus) Focus.ensureVisible(chip)

    implicitWidth: label.implicitWidth + Kirigami.Units.gridUnit * 1.4
    implicitHeight: Kirigami.Units.gridUnit * 1.9
    radius: height / 2
    opacity: available ? 1 : 0.45
    color: checked ? engine.colA : (area.containsMouse && available ? engine.alpha(engine.fg, 0.14) : engine.alpha(engine.fg, 0.07))
    Behavior on color { ColorAnimation { duration: 120 } }

    Text {
        id: label
        anchors.centerIn: parent
        text: chip.text
        color: chip.checked ? chip.onAccent : engine.fg
        font.pixelSize: Kirigami.Units.gridUnit * 0.75
        font.weight: chip.checked ? Font.DemiBold : Font.Normal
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
        enabled: chip.available
        cursorShape: Qt.PointingHandCursor
        onClicked: chip.clicked()
    }
}
