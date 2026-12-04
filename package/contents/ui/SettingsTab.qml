import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Shortcuts into System Settings pages. For anything not listed here, type it
// into the search bar: KRunner finds every System Settings page by name.
TabPage {
    id: page

    property string status: ""

    Cmd { id: cmd }

    readonly property var sections: [
        { title: "Appearance", items: [
            { label: "Global theme", icon: "preferences-desktop-theme-global", kcm: "kcm_lookandfeel" },
            { label: "Colours", icon: "preferences-desktop-color", kcm: "kcm_colors" },
            { label: "Wallpaper", icon: "preferences-desktop-wallpaper", kcm: "kcm_wallpaper" },
            { label: "Fonts", icon: "preferences-desktop-font", kcm: "kcm_fonts" },
            { label: "Icons", icon: "preferences-desktop-icons", kcm: "kcm_icons" },
            { label: "Cursors", icon: "input-mouse", kcm: "kcm_cursortheme" }
        ] },
        { title: "Hardware", items: [
            { label: "Display", icon: "preferences-desktop-display", kcm: "kcm_kscreen" },
            { label: "Audio", icon: "audio-card", kcm: "kcm_pulseaudio" },
            { label: "Bluetooth", icon: "preferences-system-bluetooth", kcm: "kcm_bluetooth" },
            { label: "Wi-Fi & internet", icon: "preferences-system-network", kcm: "kcm_networkmanagement" },
            { label: "Power", icon: "preferences-system-power-management", kcm: "kcm_powerdevil" },
            { label: "Keyboard", icon: "input-keyboard", kcm: "kcm_keyboard" },
            { label: "Mouse", icon: "input-mouse", kcm: "kcm_mouse" }
        ] },
        { title: "System", items: [
            { label: "Notifications", icon: "preferences-desktop-notification", kcm: "kcm_notifications" },
            { label: "Shortcuts", icon: "preferences-desktop-keyboard-shortcut", kcm: "kcm_keys" },
            { label: "Default apps", icon: "preferences-desktop-default-applications", kcm: "kcm_componentchooser" },
            { label: "Autostart", icon: "system-run", kcm: "kcm_autostart" },
            { label: "Users", icon: "system-users", kcm: "kcm_users" },
            { label: "About this system", icon: "help-about", kcm: "kcm_about-distro" }
        ] }
    ]

    function open(kcm) {
        status = ""
        var ok = cmd.detach("systemsettings", kcm.length > 0 ? [kcm] : [])
        if (ok) page.closeRequested()
        else status = "systemsettings isn't installed."
    }

    Flickable {
        anchors.fill: parent
        contentHeight: col.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: col
            width: parent.width
            spacing: Kirigami.Units.largeSpacing

            RowLayout {
                Layout.fillWidth: true
                Text {
                    Layout.fillWidth: true
                    text: "System Settings"
                    color: engine.fg
                    font.pixelSize: Kirigami.Units.gridUnit * 1.1
                    font.weight: Font.DemiBold
                }
                Text {
                    text: page.status
                    color: engine.critCol
                    font.pixelSize: Kirigami.Units.gridUnit * 0.75
                }
                Chip { engine: page.engine; text: "Open all settings"; checked: true; onClicked: page.open("") }
            }

            Repeater {
                model: page.sections
                delegate: ColumnLayout {
                    id: sec
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: Kirigami.Units.smallSpacing

                    Text {
                        text: sec.modelData.title
                        color: engine.fgDim
                        font.pixelSize: Kirigami.Units.gridUnit * 0.75
                    }
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 3
                        columnSpacing: Kirigami.Units.smallSpacing
                        rowSpacing: Kirigami.Units.smallSpacing
                        Repeater {
                            model: sec.modelData.items
                            delegate: Tile {
                                required property var modelData
                                Layout.fillWidth: true
                                Layout.preferredWidth: 1
                                implicitHeight: Kirigami.Units.gridUnit * 3.1
                                engine: page.engine; rad: page.rad
                                icon: modelData.icon
                                label: modelData.label
                                onClicked: page.open(modelData.kcm)
                            }
                        }
                    }
                }
            }
        }
    }
}
