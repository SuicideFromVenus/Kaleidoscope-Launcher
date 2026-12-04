import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kaleidoscope.audio

// Quick controls. Each one talks to the system's own tool and is greyed out,
// with the reason, when that tool or hardware isn't there:
//   Wi-Fi nmcli · Bluetooth rfkill · Night Light kwriteconfig6 + KWin
//   Volume wpctl · Brightness PowerDevil (D-Bus) · Power profile powerprofilesctl
TabPage {
    id: page

    Cmd { id: cmd }
    InhibitSource { id: keepAwake }

    // ---- state ---------------------------------------------------------
    property bool wifiKnown: false
    property bool wifi: false
    property bool btKnown: false
    property bool bt: false
    property bool nightKnown: false
    property bool night: false
    property bool volKnown: false
    property real volume: 0
    property bool muted: false
    property bool briKnown: false
    property real brightness: 0
    property int briMax: 1
    property bool profKnown: false
    property string profile: ""        // power-saver | balanced | performance
    property string profBackend: ""    // powerprofilesctl | dbus | tuned
    property int profDbus: 0           // which D-Bus name answered
    property string tunedName: ""      // raw tuned profile, tuned backend only
    property string profError: ""

    // power-profiles-daemon and tuned-ppd both own one of these names.
    readonly property var dbusTargets: [
        { svc: "net.hadess.PowerProfiles", path: "/net/hadess/PowerProfiles" },
        { svc: "org.freedesktop.UPower.PowerProfiles", path: "/org/freedesktop/UPower/PowerProfiles" }
    ]

    readonly property string sink: "@DEFAULT_AUDIO_SINK@"
    readonly property string briPath: "/org/kde/Solid/PowerManagement/Actions/BrightnessControl"
    readonly property string briIface: "org.kde.Solid.PowerManagement.Actions.BrightnessControl"
    readonly property string briService: "org.kde.Solid.PowerManagement"

    function refresh() {
        cmd.exec("nmcli", ["radio", "wifi"], function (c, o) {
            wifiKnown = c === 0
            if (c === 0) wifi = o.trim() === "enabled"
        })
        cmd.exec("rfkill", ["--json", "list", "bluetooth"], function (c, o) {
            var devs = []
            if (c === 0) {
                try {
                    var j = JSON.parse(o)
                    var k = Object.keys(j)
                    if (k.length > 0) devs = j[k[0]] || []
                } catch (e) {}
            }
            btKnown = devs.length > 0
            if (btKnown) bt = devs.some(function (d) { return d.soft === "unblocked" && d.hard === "unblocked" })
        })
        cmd.exec("kreadconfig6", ["--file", "kwinrc", "--group", "NightColor", "--key", "Active"], function (c, o) {
            nightKnown = c === 0
            if (c === 0) night = o.trim() === "true"
        })
        cmd.exec("wpctl", ["get-volume", sink], function (c, o) {
            volKnown = c === 0 && o.indexOf("Volume:") === 0
            if (!volKnown) return
            var m = o.match(/Volume:\s*([0-9.]+)/)
            if (m && !volRow.dragging) volume = Math.min(1, parseFloat(m[1]))
            muted = o.indexOf("[MUTED]") >= 0
        })
        cmd.exec("busctl", ["--user", "call", briService, briPath, briIface, "brightnessMax"], function (c, o) {
            var mx = c === 0 ? parseInt(o.trim().split(/\s+/)[1]) : NaN
            if (!(mx > 0)) { briKnown = false; return }
            briMax = mx
            cmd.exec("busctl", ["--user", "call", briService, briPath, briIface, "brightness"], function (c2, o2) {
                var v = c2 === 0 ? parseInt(o2.trim().split(/\s+/)[1]) : NaN
                briKnown = !isNaN(v)
                if (briKnown && !briRow.dragging) brightness = Math.min(1, v / briMax)
            })
        })
        readProfile()
    }

    // ---- power profiles: power-profiles-daemon, tuned-ppd or plain tuned ----
    // Tried in order: powerprofilesctl, the PowerProfiles D-Bus API (this is
    // what tuned-ppd provides, even where powerprofilesctl isn't installed),
    // then tuned-adm. The one that answers is remembered.
    function quoted(o) { var m = o.match(/"([^"]*)"/); return m ? m[1] : "" }
    function tunedToPpd(t) {
        if (t === "powersave" || t === "balanced-battery") return "power-saver"
        if (t === "balanced") return "balanced"
        if (/performance|latency/.test(t)) return "performance"
        return ""     // a custom tuned profile: none of the three is lit
    }
    function ppdToTuned(p) {
        return p === "power-saver" ? "powersave" : (p === "performance" ? "throughput-performance" : "balanced")
    }
    function profOk(backend, p, raw) {
        profKnown = true
        profBackend = backend
        profile = p
        tunedName = raw || ""
    }
    function readProfile() {
        if (profBackend === "dbus") readDbus(profDbus, true)
        else if (profBackend === "tuned") readTuned(true)
        else readCtl()
    }
    function readCtl() {
        cmd.exec("powerprofilesctl", ["get"], function (c, o) {
            if (c === 0 && o.trim().length > 0) profOk("powerprofilesctl", o.trim())
            else readDbus(0, false)
        })
    }
    function readDbus(i, single) {
        if (i >= dbusTargets.length) { readTuned(false); return }
        var t = dbusTargets[i]
        cmd.exec("busctl", ["--system", "get-property", t.svc, t.path, t.svc, "ActiveProfile"], function (c, o) {
            var p = c === 0 ? quoted(o) : ""
            if (p) { profDbus = i; profOk("dbus", p) }
            else if (single) { profBackend = ""; readCtl() }
            else readDbus(i + 1, false)
        })
    }
    function readTuned(memo) {
        cmd.exec("tuned-adm", ["active"], function (c, o) {
            var m = c === 0 ? o.match(/Current active profile:\s*(\S+)/) : null
            if (m) profOk("tuned", tunedToPpd(m[1]), m[1])
            else if (memo) { profBackend = ""; readCtl() }
            else { profKnown = false; profBackend = "" }
        })
    }

    onActiveChanged: if (active) refresh()
    Timer {
        interval: 2500
        repeat: true
        running: page.active
        onTriggered: page.refresh()
    }

    // ---- actions ---------------------------------------------------------
    function toggleWifi() {
        wifi = !wifi
        cmd.exec("nmcli", ["radio", "wifi", wifi ? "on" : "off"], function () { refresh() })
    }
    function toggleBt() {
        bt = !bt
        cmd.exec("rfkill", [bt ? "unblock" : "block", "bluetooth"], function () { refresh() })
    }
    function toggleNight() {
        night = !night
        cmd.exec("kwriteconfig6", ["--file", "kwinrc", "--group", "NightColor", "--key", "Active", night ? "true" : "false"], function (c) {
            if (c === 0) cmd.exec("busctl", ["--user", "call", "org.kde.KWin", "/KWin", "org.kde.KWin", "reconfigure"], function () { refresh() })
            else refresh()
        })
    }
    function toggleMute() {
        muted = !muted
        cmd.exec("wpctl", ["set-mute", sink, "toggle"], function () { refresh() })
    }
    function profileSet(p) {
        profile = p
        profError = ""
        if (profBackend === "powerprofilesctl") {
            cmd.exec("powerprofilesctl", ["set", p], function () { refresh() })
        } else if (profBackend === "dbus") {
            var t = dbusTargets[profDbus]
            cmd.exec("busctl", ["--system", "set-property", t.svc, t.path, t.svc, "ActiveProfile", "s", p], function (c) {
                if (c !== 0) profError = "Couldn't switch profile"
                refresh()
            })
        } else if (profBackend === "tuned") {
            cmd.exec("tuned-adm", ["profile", ppdToTuned(p)], function (c) {
                if (c !== 0) profError = "tuned-adm refused (needs permission or profile missing)"
                refresh()
            }, 20000)
        }
    }

    // Sliders send at most one command per 70 ms while dragging.
    property real pendingVolume: -1
    property real pendingBrightness: -1
    Timer {
        id: sendTimer
        interval: 70
        onTriggered: {
            if (page.pendingVolume >= 0) {
                cmd.exec("wpctl", ["set-volume", page.sink, page.pendingVolume.toFixed(2)])
                page.pendingVolume = -1
            }
            if (page.pendingBrightness >= 0) {
                cmd.exec("busctl", ["--user", "call", page.briService, page.briPath, page.briIface,
                                    "setBrightness", "i", String(Math.max(1, Math.round(page.pendingBrightness * page.briMax)))])
                page.pendingBrightness = -1
            }
        }
    }

    function missing(tool) { return "Needs " + tool }

    // ---- layout ----------------------------------------------------------
    Flickable {
        anchors.fill: parent
        contentHeight: col.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: col
            width: parent.width
            spacing: Kirigami.Units.largeSpacing

            Text {
                text: "Quick controls"
                color: engine.fg
                font.pixelSize: Kirigami.Units.gridUnit * 1.1
                font.weight: Font.DemiBold
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: Kirigami.Units.largeSpacing
                rowSpacing: Kirigami.Units.largeSpacing

                Tile {
                    Layout.fillWidth: true; Layout.preferredWidth: 1
                    engine: page.engine; rad: page.rad
                    icon: "network-wireless"; label: "Wi-Fi"
                    available: page.wifiKnown
                    checked: page.wifi
                    subtitle: !page.wifiKnown ? page.missing("NetworkManager") : (page.wifi ? "On" : "Off")
                    onClicked: page.toggleWifi()
                }
                Tile {
                    Layout.fillWidth: true; Layout.preferredWidth: 1
                    engine: page.engine; rad: page.rad
                    icon: "bluetooth"; label: "Bluetooth"
                    available: page.btKnown
                    checked: page.bt
                    subtitle: !page.btKnown ? "No Bluetooth adapter" : (page.bt ? "On" : "Off")
                    onClicked: page.toggleBt()
                }
                Tile {
                    Layout.fillWidth: true; Layout.preferredWidth: 1
                    engine: page.engine; rad: page.rad
                    icon: "weather-clear-night"; label: "Night light"
                    available: page.nightKnown
                    checked: page.night
                    subtitle: !page.nightKnown ? page.missing("kreadconfig6") : (page.night ? "On" : "Off")
                    onClicked: page.toggleNight()
                }
                Tile {
                    Layout.fillWidth: true; Layout.preferredWidth: 1
                    engine: page.engine; rad: page.rad
                    icon: "weather-clear"; label: "Keep awake"
                    checked: keepAwake.active
                    subtitle: keepAwake.active ? "Screen won't sleep" : "Off"
                    onClicked: keepAwake.active = !keepAwake.active
                }
            }

            // Power profile
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: Kirigami.Units.gridUnit * 3.4
                radius: page.rad
                color: page.surface
                opacity: page.profKnown ? 1 : 0.45

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.smallSpacing
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        Text { text: "Power profile"; color: engine.fg; font.pixelSize: Kirigami.Units.gridUnit * 0.85; font.weight: Font.DemiBold }
                        Text {
                            text: page.profError.length > 0 ? page.profError
                                : (page.profKnown ? (page.profBackend === "tuned" ? "tuned: " + page.tunedName : "Trades speed for battery life")
                                                  : page.missing("power-profiles-daemon, tuned-ppd or tuned"))
                            color: engine.fgDim
                            font.pixelSize: Kirigami.Units.gridUnit * 0.7
                        }
                    }
                    Chip { engine: page.engine; text: "Saver"; available: page.profKnown; checked: page.profile === "power-saver"; onClicked: page.profileSet("power-saver") }
                    Chip { engine: page.engine; text: "Balanced"; available: page.profKnown; checked: page.profile === "balanced"; onClicked: page.profileSet("balanced") }
                    Chip { engine: page.engine; text: "Performance"; available: page.profKnown; checked: page.profile === "performance"; onClicked: page.profileSet("performance") }
                }
            }

            SliderRow {
                id: volRow
                Layout.fillWidth: true
                engine: page.engine; rad: page.rad
                icon: page.muted || page.volume === 0 ? "audio-volume-muted" : "audio-volume-high"
                label: page.muted ? "Volume (muted)" : "Volume"
                available: page.volKnown
                iconClickable: true
                value: page.volume
                onMoved: v => { page.volume = v; page.pendingVolume = v; sendTimer.restart() }
                onIconClicked: page.toggleMute()
            }

            SliderRow {
                id: briRow
                Layout.fillWidth: true
                engine: page.engine; rad: page.rad
                icon: "display-brightness"
                label: page.briKnown ? "Brightness" : "Brightness (not available on this display)"
                available: page.briKnown
                from: 0.05
                value: page.brightness
                onMoved: v => { page.brightness = v; page.pendingBrightness = v; sendTimer.restart() }
            }
        }
    }
}
