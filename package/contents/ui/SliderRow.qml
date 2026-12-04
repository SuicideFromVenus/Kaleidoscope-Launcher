import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Icon button + slider + percentage. Used for volume and brightness.
Rectangle {
    id: row

    property var engine
    property real rad: 12
    property string icon: ""
    property string label: ""
    property real value: 0          // 0..1
    property real from: 0
    property bool available: true
    property bool iconClickable: false
    readonly property bool dragging: slider.pressed
    signal moved(real v)
    signal iconClicked()

    implicitHeight: Kirigami.Units.gridUnit * 3
    radius: rad
    color: engine.alpha(engine.fg, 0.06)
    opacity: available ? 1 : 0.45

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Kirigami.Units.largeSpacing
        anchors.rightMargin: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.largeSpacing

        Rectangle {
            Layout.preferredWidth: Kirigami.Units.gridUnit * 2
            Layout.preferredHeight: Layout.preferredWidth
            radius: width / 2
            color: iconArea.containsMouse && row.iconClickable ? engine.alpha(engine.fg, 0.16) : engine.alpha(engine.fg, 0.08)
            Kirigami.Icon {
                anchors.centerIn: parent
                width: Kirigami.Units.iconSizes.smallMedium
                height: width
                source: row.icon
                fallback: "applications-other"
                isMask: true
                color: engine.fg
            }
            activeFocusOnTab: row.iconClickable && row.available
            Keys.onReturnPressed: row.iconClicked()
            Keys.onEnterPressed: row.iconClicked()
            Keys.onSpacePressed: row.iconClicked()
            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: "transparent"
                border.width: 2
                border.color: engine.fg
                visible: parent.activeFocus
            }
            MouseArea {
                id: iconArea
                anchors.fill: parent
                hoverEnabled: true
                enabled: row.iconClickable && row.available
                cursorShape: Qt.PointingHandCursor
                onClicked: row.iconClicked()
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Text {
                text: row.label
                color: engine.fg
                font.pixelSize: Kirigami.Units.gridUnit * 0.75
            }
            QQC2.Slider {
                id: slider
                Layout.fillWidth: true
                enabled: row.available
                from: row.from
                to: 1
                value: row.value
                onMoved: row.moved(value)
            }
        }
        Text {
            Layout.minimumWidth: Kirigami.Units.gridUnit * 2.4
            horizontalAlignment: Text.AlignRight
            text: row.available ? Math.round(slider.value * 100) + "%" : "–"
            color: engine.fgDim
            font.pixelSize: Kirigami.Units.gridUnit * 0.8
        }
    }
}
