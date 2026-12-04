import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// One colour role: follows the Plasma colour scheme ("Auto") until the user
// switches on "Custom" and picks a shade. While on Auto, the swatch previews
// the colour the scheme currently provides.
RowLayout {
    id: cr

    property color autoColor: "transparent"   // what the scheme gives right now
    property bool custom: false
    property string value: "#ffffff"
    signal customToggled(bool on)
    signal picked(string c)

    QQC2.CheckBox {
        text: "Custom"
        checked: cr.custom
        onToggled: cr.customToggled(checked)
    }
    Rectangle {
        implicitWidth: Kirigami.Units.gridUnit * 1.6
        implicitHeight: Kirigami.Units.gridUnit * 1.6
        radius: 4
        color: cr.custom ? cr.value : cr.autoColor
        border.width: 1
        border.color: Kirigami.Theme.disabledTextColor
    }
    QQC2.Label {
        visible: !cr.custom
        text: "Follows Plasma"
        opacity: 0.7
    }
    ColorField {
        visible: cr.custom
        value: cr.value
        onPicked: c => cr.picked(c)
    }
}
