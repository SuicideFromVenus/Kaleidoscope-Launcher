import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// One entry in the left rail: icon with its name underneath.
Rectangle {
    id: btn

    property var engine
    property string icon: ""
    property string label: ""
    property bool selected: false
    readonly property color onAccent: engine.lum(engine.colA) > 0.55 ? "#1b1e20" : "#ffffff"
    signal clicked()
    signal panelRequested()      // Right arrow / Enter: move into the panel

    activeFocusOnTab: true
    Keys.onReturnPressed: { clicked(); panelRequested() }
    Keys.onEnterPressed: { clicked(); panelRequested() }
    Keys.onSpacePressed: { clicked(); panelRequested() }
    Keys.onRightPressed: panelRequested()

    implicitWidth: Kirigami.Units.gridUnit * 4.2
    implicitHeight: Kirigami.Units.gridUnit * 2.7
    radius: Kirigami.Units.gridUnit * 0.8
    color: selected ? engine.colA : (area.containsMouse ? engine.alpha(engine.fg, 0.12) : "transparent")
    Behavior on color { ColorAnimation { duration: 120 } }

    Column {
        anchors.centerIn: parent
        spacing: Kirigami.Units.smallSpacing
        Kirigami.Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Kirigami.Units.iconSizes.smallMedium
            height: width
            source: btn.icon
            fallback: "applications-other"
            isMask: true
            color: btn.selected ? btn.onAccent : engine.fg
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            width: btn.width - Kirigami.Units.smallSpacing * 2
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: btn.label
            color: btn.selected ? btn.onAccent : engine.fg
            font.pixelSize: Kirigami.Units.gridUnit * 0.66
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: "transparent"
        border.width: 2
        border.color: engine.fg
        visible: btn.activeFocus
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: btn.clicked()
    }
    QQC2.ToolTip.visible: area.containsMouse
    QQC2.ToolTip.delay: 500
    QQC2.ToolTip.text: btn.label
    Accessible.role: Accessible.Button
    Accessible.name: btn.label
}
