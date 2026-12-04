import QtQuick
import org.kaleidoscope.audio

Item {
    readonly property bool hasBattery: src.hasBattery
    readonly property real percent: src.percent
    readonly property bool charging: src.charging
    readonly property bool pluggedIn: src.pluggedIn
    readonly property string status: src.status

    BatterySource {
        id: src
        running: true
        interval: 5000
    }
}
