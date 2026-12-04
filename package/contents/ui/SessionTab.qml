import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Lock, sleep, log out, restart, shut down. The last three use Plasma's own
// confirmation dialog, so nothing ends your session by accident.
TabPage {
    id: page

    Cmd { id: cmd }

    readonly property string pService: "org.kde.LogoutPrompt"
    readonly property var actions: [
        { label: "Lock", hint: "Lock the screen", icon: "system-lock-screen", prog: "loginctl", args: ["lock-session"] },
        { label: "Sleep", hint: "Suspend to RAM", icon: "system-suspend", prog: "systemctl", args: ["suspend"] },
        { label: "Log out", hint: "Asks first", icon: "system-log-out", prog: "busctl",
          args: ["--user", "call", "org.kde.LogoutPrompt", "/LogoutPrompt", "org.kde.LogoutPrompt", "promptLogout"] },
        { label: "Restart", hint: "Asks first", icon: "system-reboot", prog: "busctl",
          args: ["--user", "call", "org.kde.LogoutPrompt", "/LogoutPrompt", "org.kde.LogoutPrompt", "promptReboot"] },
        { label: "Shut down", hint: "Asks first", icon: "system-shutdown", prog: "busctl",
          args: ["--user", "call", "org.kde.LogoutPrompt", "/LogoutPrompt", "org.kde.LogoutPrompt", "promptShutDown"] }
    ]

    property string status: ""

    function run(a) {
        status = ""
        cmd.exec(a.prog, a.args, function (code, out, err) {
            if (code !== 0) status = a.label + " failed" + (code === -2 ? ": " + a.prog + " isn't installed." : ".")
        })
        // The lock screen and the confirmation dialog take over the screen.
        page.closeRequested()
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.largeSpacing

        Text {
            text: "Session"
            color: engine.fg
            font.pixelSize: Kirigami.Units.gridUnit * 1.1
            font.weight: Font.DemiBold
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 3
            columnSpacing: Kirigami.Units.largeSpacing
            rowSpacing: Kirigami.Units.largeSpacing
            Repeater {
                model: page.actions
                delegate: Tile {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    implicitHeight: Kirigami.Units.gridUnit * 4.2
                    engine: page.engine; rad: page.rad
                    icon: modelData.icon
                    label: modelData.label
                    subtitle: modelData.hint
                    onClicked: page.run(modelData)
                }
            }
        }

        Text {
            visible: page.status.length > 0
            text: page.status
            color: engine.critCol
            font.pixelSize: Kirigami.Units.gridUnit * 0.8
        }
        Item { Layout.fillHeight: true }
    }
}
