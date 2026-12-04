import QtQuick
import QtQuick.Controls as QQC2

QQC2.ComboBox {
    id: c
    property string value: ""
    signal picked(string v)
    textRole: "text"
    valueRole: "value"
    currentIndex: Math.max(0, indexOfValue(value))
    onActivated: picked(currentValue)
}
