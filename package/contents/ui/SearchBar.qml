import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// The search field. It owns no results; the shell reads `text` and the
// navigation signals.
Rectangle {
    id: bar

    property var engine
    property string placeholder: "Search"
    property bool busy: false
    property alias text: field.text
    signal moveUp()
    signal moveDown()
    signal accepted()
    signal escaped()
    signal navigate(bool forward)

    function focusField() { field.forceActiveFocus() }
    function insert(t) {
        field.text = field.text + t
        field.cursorPosition = field.length
        field.forceActiveFocus()
    }

    implicitHeight: Kirigami.Units.gridUnit * 2.5
    radius: height / 2
    color: engine.alpha(engine.fg, field.activeFocus ? 0.11 : 0.07)
    border.width: field.activeFocus ? 1 : 0
    border.color: engine.alpha(engine.colA, 0.7)
    Behavior on color { ColorAnimation { duration: 120 } }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Kirigami.Units.largeSpacing * 1.5
        anchors.rightMargin: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.largeSpacing

        Kirigami.Icon {
            Layout.preferredWidth: Kirigami.Units.iconSizes.small
            Layout.preferredHeight: Layout.preferredWidth
            source: "search"
            isMask: true
            color: engine.fgDim
        }

        QQC2.TextField {
            id: field
            Layout.fillWidth: true
            Layout.fillHeight: true
            background: null
            color: engine.fg
            placeholderText: bar.placeholder
            placeholderTextColor: engine.fgDim
            selectionColor: engine.colA
            selectedTextColor: engine.lum(engine.colA) > 0.55 ? "#1b1e20" : "#ffffff"
            font.pixelSize: Kirigami.Units.gridUnit * 0.95
            verticalAlignment: TextInput.AlignVCenter
            inputMethodHints: Qt.ImhNoPredictiveText
            Accessible.name: "Search"

            Keys.onUpPressed: bar.moveUp()
            Keys.onDownPressed: bar.moveDown()
            // With nothing typed, Left/Right move between controls instead
            // of the (pointless) cursor.
            Keys.onLeftPressed: event => {
                if (field.text.length === 0) { bar.navigate(false); event.accepted = true }
                else event.accepted = false
            }
            Keys.onRightPressed: event => {
                if (field.text.length === 0) { bar.navigate(true); event.accepted = true }
                else event.accepted = false
            }
            Keys.onReturnPressed: bar.accepted()
            Keys.onEnterPressed: bar.accepted()
            Keys.onEscapePressed: bar.escaped()
        }

        QQC2.BusyIndicator {
            Layout.preferredWidth: Kirigami.Units.gridUnit * 1.3
            Layout.preferredHeight: Layout.preferredWidth
            running: bar.busy
            visible: bar.busy
        }

        Kirigami.Icon {
            visible: field.text.length > 0
            Layout.preferredWidth: Kirigami.Units.iconSizes.small
            Layout.preferredHeight: Layout.preferredWidth
            source: "edit-clear"
            isMask: true
            color: engine.fgDim
            MouseArea {
                anchors.fill: parent
                anchors.margins: -4
                cursorShape: Qt.PointingHandCursor
                onClicked: { field.text = ""; field.forceActiveFocus() }
            }
        }
    }
}
