import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property bool cfg_weatherEnabled
    property bool cfg_weatherReadout
    property bool cfg_weatherShowFeels
    property bool cfg_weatherShowRange
    property bool cfg_weatherShowPlace
    property string cfg_weatherUnits
    property string cfg_weatherLocMode
    property string cfg_weatherCity
    property string cfg_weatherLat
    property string cfg_weatherLon
    property int cfg_weatherRefresh
    property bool cfg_weatherOverlay
    property int cfg_weatherIntensity
    property bool cfg_weatherLightning
    property string cfg_weatherPreview

    readonly property bool on: page.cfg_weatherEnabled

    Kirigami.FormLayout {
        QQC2.CheckBox {
            text: "Enable weather"
            checked: page.cfg_weatherEnabled
            onToggled: page.cfg_weatherEnabled = checked
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: "Current conditions from Open-Meteo (no account or API key). Nothing is fetched while this is off."
        }

        // ---- location ------------------------------------------------------
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Location" }

        CfgCombo {
            Kirigami.FormData.label: "Find my location:"
            enabled: page.on
            model: [
                { text: "Automatically (from IP address)", value: "auto" },
                { text: "By city name", value: "city" },
                { text: "By coordinates", value: "manual" }
            ]
            value: page.cfg_weatherLocMode
            onPicked: v => page.cfg_weatherLocMode = v
        }
        QQC2.TextField {
            Kirigami.FormData.label: "City:"
            enabled: page.on && page.cfg_weatherLocMode === "city"
            visible: page.cfg_weatherLocMode === "city"
            Layout.preferredWidth: Kirigami.Units.gridUnit * 14
            placeholderText: "e.g. Detroit, MI"
            text: page.cfg_weatherCity
            onEditingFinished: page.cfg_weatherCity = text
        }
        QQC2.Label {
            visible: page.cfg_weatherLocMode === "city"
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: "Add a state, region or country after a comma to pick the right one, for example \"Paris, France\" or \"Portland, OR\"."
        }
        QQC2.TextField {
            Kirigami.FormData.label: "Latitude:"
            enabled: page.on
            visible: page.cfg_weatherLocMode === "manual"
            Layout.preferredWidth: Kirigami.Units.gridUnit * 8
            placeholderText: "42.33"
            text: page.cfg_weatherLat
            onEditingFinished: page.cfg_weatherLat = text
        }
        QQC2.TextField {
            Kirigami.FormData.label: "Longitude:"
            enabled: page.on
            visible: page.cfg_weatherLocMode === "manual"
            Layout.preferredWidth: Kirigami.Units.gridUnit * 8
            placeholderText: "-83.05"
            text: page.cfg_weatherLon
            onEditingFinished: page.cfg_weatherLon = text
        }
        QQC2.Label {
            visible: page.cfg_weatherLocMode === "auto"
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: "Looks up an approximate position from your public IP address using ipwho.is, and re-checks hourly so it follows a laptop between networks. Choose a city or coordinates instead if you'd rather not make that request (a VPN will also skew it)."
        }

        // ---- readout -------------------------------------------------------
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Temperature readout" }

        QQC2.CheckBox {
            text: "Show temperature and conditions in the popup"
            enabled: page.on
            checked: page.cfg_weatherReadout
            onToggled: page.cfg_weatherReadout = checked
        }
        CfgCombo {
            Kirigami.FormData.label: "Units:"
            enabled: page.on
            model: [
                { text: "Automatic (follow system region)", value: "auto" },
                { text: "Celsius (°C)", value: "metric" },
                { text: "Fahrenheit (°F)", value: "imperial" }
            ]
            value: page.cfg_weatherUnits
            onPicked: v => page.cfg_weatherUnits = v
        }
        QQC2.CheckBox {
            Kirigami.FormData.label: "Details:"
            text: "Feels-like temperature"
            enabled: page.on && page.cfg_weatherReadout
            checked: page.cfg_weatherShowFeels
            onToggled: page.cfg_weatherShowFeels = checked
        }
        QQC2.CheckBox {
            text: "Today's high and low"
            enabled: page.on && page.cfg_weatherReadout
            checked: page.cfg_weatherShowRange
            onToggled: page.cfg_weatherShowRange = checked
        }
        QQC2.CheckBox {
            text: "Place name"
            enabled: page.on && page.cfg_weatherReadout
            checked: page.cfg_weatherShowPlace
            onToggled: page.cfg_weatherShowPlace = checked
        }

        // ---- overlay -------------------------------------------------------
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Weather overlay" }

        QQC2.CheckBox {
            text: "Draw rain, snow, storms and fog over the popup"
            enabled: page.on
            checked: page.cfg_weatherOverlay
            onToggled: page.cfg_weatherOverlay = checked
        }
        CfgSlider {
            Kirigami.FormData.label: "Intensity:"
            enabled: page.on && page.cfg_weatherOverlay
            from: 20; to: 150; value: page.cfg_weatherIntensity; suffix: "%"
            onPicked: v => page.cfg_weatherIntensity = v
        }
        QQC2.CheckBox {
            text: "Lightning flashes during thunderstorms"
            enabled: page.on && page.cfg_weatherOverlay
            checked: page.cfg_weatherLightning
            onToggled: page.cfg_weatherLightning = checked
        }
        CfgCombo {
            Kirigami.FormData.label: "Preview effect:"
            enabled: page.on && page.cfg_weatherOverlay
            model: [
                { text: "Off (use the real weather)", value: "off" },
                { text: "Rain", value: "rain" },
                { text: "Snow", value: "snow" },
                { text: "Thunderstorm", value: "storm" },
                { text: "Fog", value: "fog" }
            ]
            value: page.cfg_weatherPreview
            onPicked: v => page.cfg_weatherPreview = v
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: "Preview forces an effect so you can tune intensity without waiting for bad weather. Set it back to Off when you're done. The overlay stays off if Plasma's animation speed is set to instant."
        }

        // ---- updates -------------------------------------------------------
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Updates" }

        CfgSlider {
            Kirigami.FormData.label: "Refresh every:"
            enabled: page.on
            from: 5; to: 60; stepSize: 5; value: page.cfg_weatherRefresh; suffix: " min"
            onPicked: v => page.cfg_weatherRefresh = v
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: "If a refresh fails, the last reading stays on screen (dimmed once it's old) and retries back off automatically. The last reading is cached so the widget isn't blank after a restart."
        }
    }
}
