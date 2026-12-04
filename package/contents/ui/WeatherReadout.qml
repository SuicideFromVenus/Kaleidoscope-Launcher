import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Icon, temperature, condition and a one-line detail strip.
// Dims when the reading is old (offline / suspended) instead of lying about it.
RowLayout {
    id: ro

    property var engine
    property var cfg
    readonly property var wx: engine.weather

    visible: cfg.weatherEnabled && cfg.weatherReadout
    spacing: Kirigami.Units.largeSpacing
    opacity: wx.stale ? 0.55 : 1

    Kirigami.Icon {
        source: wx.hasData ? wx.iconName : "weather-none-available"
        Layout.preferredWidth: Kirigami.Units.gridUnit * 2.4
        Layout.preferredHeight: Kirigami.Units.gridUnit * 2.4
    }
    Text {
        visible: wx.hasData
        text: wx.tempText
        color: engine.fg
        font.pixelSize: Kirigami.Units.gridUnit * 1.9
        font.weight: Font.DemiBold
    }
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 0
        Text {
            Layout.fillWidth: true
            text: wx.hasData ? wx.label : wx.statusText
            color: engine.fg
            elide: Text.ElideRight
            font.pixelSize: Kirigami.Units.gridUnit * 0.9
        }
        Text {
            Layout.fillWidth: true
            visible: text.length > 0
            text: wx.detailText
            color: engine.fgDim
            elide: Text.ElideRight
            font.pixelSize: Kirigami.Units.gridUnit * 0.7
        }
    }
}
