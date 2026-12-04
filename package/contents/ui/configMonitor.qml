import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property bool cfg_showCpu
    property bool cfg_showRam
    property bool cfg_showGpu
    property bool cfg_showTemp
    property bool cfg_showBattery
    property int cfg_batteryWarn
    property int cfg_batteryCrit
    property bool cfg_showNet
    property string cfg_gaugeStyle
    property int cfg_warnLevel
    property int cfg_critLevel
    property int cfg_updateInterval
    property int cfg_tempMax
    property string cfg_cpuSensor
    property string cfg_ramUsedSensor
    property string cfg_ramTotalSensor
    property string cfg_gpuSensor
    property string cfg_tempSensor
    property string cfg_netDownSensor
    property string cfg_netUpSensor

    Kirigami.FormLayout {
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Show" }
        QQC2.CheckBox { text: "CPU"; checked: page.cfg_showCpu; onToggled: page.cfg_showCpu = checked }
        QQC2.CheckBox { text: "Memory"; checked: page.cfg_showRam; onToggled: page.cfg_showRam = checked }
        QQC2.CheckBox { text: "GPU"; checked: page.cfg_showGpu; onToggled: page.cfg_showGpu = checked }
        QQC2.CheckBox { text: "Temperature"; checked: page.cfg_showTemp; onToggled: page.cfg_showTemp = checked }
        QQC2.CheckBox { text: "Battery (hidden automatically when there is none)"; checked: page.cfg_showBattery; onToggled: page.cfg_showBattery = checked }
        QQC2.CheckBox { text: "Network graphs"; checked: page.cfg_showNet; onToggled: page.cfg_showNet = checked }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Gauges" }
        CfgCombo {
            Kirigami.FormData.label: "Style:"
            model: [ { text: "Dials", value: "arc" }, { text: "Slim bars", value: "bar" } ]
            value: page.cfg_gaugeStyle
            onPicked: v => page.cfg_gaugeStyle = v
        }
        CfgSlider {
            Kirigami.FormData.label: "Turns amber at:"
            from: 10; to: 99; value: page.cfg_warnLevel; suffix: "%"
            onPicked: v => page.cfg_warnLevel = v
        }
        CfgSlider {
            Kirigami.FormData.label: "Turns red at:"
            from: 10; to: 100; value: page.cfg_critLevel; suffix: "%"
            onPicked: v => page.cfg_critLevel = v
        }
        CfgSlider {
            Kirigami.FormData.label: "Battery amber at or below:"
            from: 5; to: 60; value: page.cfg_batteryWarn; suffix: "%"
            onPicked: v => page.cfg_batteryWarn = v
        }
        CfgSlider {
            Kirigami.FormData.label: "Battery red at or below:"
            from: 2; to: 40; value: page.cfg_batteryCrit; suffix: "%"
            onPicked: v => page.cfg_batteryCrit = v
        }
        CfgSlider {
            Kirigami.FormData.label: "Temperature at full dial:"
            from: 50; to: 120; value: page.cfg_tempMax; suffix: " °C"
            onPicked: v => page.cfg_tempMax = v
        }
        CfgSlider {
            Kirigami.FormData.label: "Update every:"
            from: 250; to: 5000; stepSize: 250; value: page.cfg_updateInterval; suffix: " ms"
            onPicked: v => page.cfg_updateInterval = v
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Sensors (KSysGuard IDs)" }
        QQC2.TextField { Kirigami.FormData.label: "CPU usage:"; text: page.cfg_cpuSensor; onEditingFinished: page.cfg_cpuSensor = text }
        QQC2.TextField { Kirigami.FormData.label: "Memory used:"; text: page.cfg_ramUsedSensor; onEditingFinished: page.cfg_ramUsedSensor = text }
        QQC2.TextField { Kirigami.FormData.label: "Memory total:"; text: page.cfg_ramTotalSensor; onEditingFinished: page.cfg_ramTotalSensor = text }
        QQC2.TextField { Kirigami.FormData.label: "GPU usage:"; text: page.cfg_gpuSensor; onEditingFinished: page.cfg_gpuSensor = text }
        QQC2.TextField { Kirigami.FormData.label: "Temperature:"; text: page.cfg_tempSensor; onEditingFinished: page.cfg_tempSensor = text }
        QQC2.TextField { Kirigami.FormData.label: "Download:"; text: page.cfg_netDownSensor; onEditingFinished: page.cfg_netDownSensor = text }
        QQC2.TextField { Kirigami.FormData.label: "Upload:"; text: page.cfg_netUpSensor; onEditingFinished: page.cfg_netUpSensor = text }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: "Find the right ID for your hardware in System Monitor: right-click a sensor and choose Copy Sensor ID."
        }
    }
}
