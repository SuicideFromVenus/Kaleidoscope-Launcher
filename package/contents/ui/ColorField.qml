import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

RowLayout {
    id: cf
    property string value: "#ffffff"
    signal picked(string c)

    Rectangle {
        implicitWidth: Kirigami.Units.gridUnit * 1.6
        implicitHeight: Kirigami.Units.gridUnit * 1.6
        radius: 4
        color: cf.value
        border.width: 1
        border.color: Kirigami.Theme.disabledTextColor
    }
    QQC2.TextField {
        text: cf.value
        Layout.preferredWidth: Kirigami.Units.gridUnit * 7
        onEditingFinished: if (Qt.color(text) !== undefined) cf.picked(text)
    }
    QQC2.Button {
        icon.name: "color-management"
        onClicked: dlg.open()
    }
    ColorDialog {
        id: dlg
        selectedColor: cf.value
        onAccepted: cf.picked(selectedColor.toString())
    }
}
