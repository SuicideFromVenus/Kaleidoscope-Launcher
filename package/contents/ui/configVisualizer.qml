import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property bool cfg_vizEnabled
    property int cfg_barCount
    property int cfg_sensitivity
    property int cfg_smoothing
    property int cfg_barWidth
    property bool cfg_peaks
    property int cfg_fps
    property bool cfg_fadeWhenIdle
    property bool cfg_demoWhenIdle
    property string cfg_inputMethod
    property string cfg_cavaPath

    Kirigami.FormLayout {
        QQC2.CheckBox { text: "Enable the audio visualizer"; checked: page.cfg_vizEnabled; onToggled: page.cfg_vizEnabled = checked }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Look" }

        CfgSlider {
            Kirigami.FormData.label: "Bars:"
            from: 16; to: 128; value: page.cfg_barCount
            onPicked: v => page.cfg_barCount = v
        }
        CfgSlider {
            Kirigami.FormData.label: "Bar thickness:"
            from: 15; to: 100; value: page.cfg_barWidth; suffix: "%"
            onPicked: v => page.cfg_barWidth = v
        }
        QQC2.CheckBox { text: "Peak caps"; checked: page.cfg_peaks; onToggled: page.cfg_peaks = checked }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Response" }

        CfgSlider {
            Kirigami.FormData.label: "Sensitivity:"
            from: 50; to: 400; value: page.cfg_sensitivity; suffix: "%"
            onPicked: v => page.cfg_sensitivity = v
        }
        CfgSlider {
            Kirigami.FormData.label: "Smoothing:"
            from: 0; to: 100; value: page.cfg_smoothing; suffix: "%"
            onPicked: v => page.cfg_smoothing = v
        }
        CfgSlider {
            Kirigami.FormData.label: "Frame rate:"
            from: 20; to: 144; value: page.cfg_fps; suffix: " fps"
            onPicked: v => page.cfg_fps = v
        }
        QQC2.CheckBox { text: "Gentle idle animation when nothing is playing"; checked: page.cfg_demoWhenIdle; onToggled: page.cfg_demoWhenIdle = checked }
        QQC2.CheckBox { text: "Dim the visualizer when nothing is playing"; checked: page.cfg_fadeWhenIdle; onToggled: page.cfg_fadeWhenIdle = checked }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Audio source" }

        CfgCombo {
            Kirigami.FormData.label: "cava input:"
            model: [
                { text: "PulseAudio / PipeWire-Pulse", value: "pulse" },
                { text: "PipeWire (cava 0.10+)", value: "pipewire" },
                { text: "ALSA", value: "alsa" }
            ]
            value: page.cfg_inputMethod
            onPicked: v => page.cfg_inputMethod = v
        }
        QQC2.TextField {
            Kirigami.FormData.label: "cava command:"
            text: page.cfg_cavaPath
            onEditingFinished: page.cfg_cavaPath = text
        }
    }
}
