import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

RowLayout {
    id: r
    property alias from: s.from
    property alias to: s.to
    property alias stepSize: s.stepSize
    property int value: 0
    property string suffix: ""
    signal picked(int v)

    QQC2.Slider {
        id: s
        Layout.fillWidth: true
        Layout.minimumWidth: Kirigami.Units.gridUnit * 10
        stepSize: 1
        value: r.value
        onMoved: r.picked(Math.round(value))
    }
    QQC2.Label {
        text: r.value + r.suffix
        Layout.minimumWidth: Kirigami.Units.gridUnit * 3
    }
}
