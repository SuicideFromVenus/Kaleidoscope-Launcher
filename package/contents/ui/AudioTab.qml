import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Master volume, output device and a volume slider for every app that is
// playing sound. Everything goes through `pactl`, which PipeWire (via
// pipewire-pulse) and PulseAudio both provide.
TabPage {
    id: page

    Cmd { id: cmd }

    property bool known: false          // pactl answered
    property string defaultSink: ""
    property var sinks: []              // [{ name, description }]
    property bool masterKnown: false
    property real masterVol: 0
    property bool masterMuted: false
    property int draggingSid: -1
    property var pendingApps: ({})      // sid -> 0..1 waiting to be sent
    property real pendingMaster: -1

    // One row per playback stream, updated in place so a slider being
    // dragged is never rebuilt under the user's finger.
    ListModel { id: apps }

    function avg(v) {
        var sum = 0, n = 0
        for (var k in v) { sum += Number(v[k].value) || 0; n++ }
        return n > 0 ? sum / n / 65536 : 0
    }
    function rowOf(sid) {
        for (var i = 0; i < apps.count; i++) if (apps.get(i).sid === sid) return i
        return -1
    }
    function iconFor(p) {
        return p["application.icon_name"] || p["media.icon_name"] || p["application.process.binary"] || "applications-multimedia"
    }
    function nameFor(it, p) {
        return p["application.name"] || p["application.process.binary"] || p["media.name"] || ("Stream " + it.index)
    }

    function refresh() {
        cmd.exec("pactl", ["get-default-sink"], function (c, o) {
            known = c === 0
            if (!known) return
            defaultSink = o.trim()
            cmd.exec("pactl", ["-f", "json", "list", "sinks"], readSinks)
            cmd.exec("pactl", ["-f", "json", "list", "sink-inputs"], readInputs)
        })
    }

    function readSinks(c, o) {
        var list
        try { list = JSON.parse(o) } catch (e) { return }
        var out = [], found = false
        for (var i = 0; i < list.length; i++) {
            var s = list[i]
            out.push({ name: s.name, description: s.description || s.name })
            if (s.name === page.defaultSink) {
                found = true
                if (masterRow.dragging === false && page.pendingMaster < 0) page.masterVol = Math.min(1, page.avg(s.volume || {}))
                page.masterMuted = !!s.mute
            }
        }
        page.masterKnown = found
        page.sinks = out
    }

    function readInputs(c, o) {
        var list
        try { list = JSON.parse(o) } catch (e) { return }
        var seen = {}
        for (var i = 0; i < list.length; i++) {
            var it = list[i], p = it.properties || {}
            var sid = it.index
            seen[sid] = true
            var vol = Math.min(1, avg(it.volume || {}))
            var r = rowOf(sid)
            if (r < 0) {
                apps.append({ sid: sid, appName: nameFor(it, p), media: p["media.name"] || "",
                              iconName: iconFor(p), vol: vol, muted: !!it.mute })
            } else {
                apps.setProperty(r, "appName", nameFor(it, p))
                apps.setProperty(r, "muted", !!it.mute)
                if (draggingSid !== sid && pendingApps[sid] === undefined) apps.setProperty(r, "vol", vol)
            }
        }
        for (var j = apps.count - 1; j >= 0; j--)
            if (!seen[apps.get(j).sid]) apps.remove(j)
    }

    onActiveChanged: if (active) refresh()
    Timer {
        interval: 1500
        repeat: true
        running: page.active
        onTriggered: page.refresh()
    }

    // ---- actions ---------------------------------------------------------
    function pct(v) { return Math.round(Math.max(0, Math.min(1, v)) * 100) + "%" }

    // Sliders send at most one command per 70 ms per target while dragging.
    Timer {
        id: sendTimer
        interval: 70
        onTriggered: {
            if (page.pendingMaster >= 0) {
                cmd.exec("pactl", ["set-sink-volume", "@DEFAULT_SINK@", page.pct(page.pendingMaster)])
                page.pendingMaster = -1
            }
            var p = page.pendingApps
            page.pendingApps = ({})
            for (var sid in p)
                cmd.exec("pactl", ["set-sink-input-volume", String(sid), page.pct(p[sid])])
        }
    }
    function setApp(sid, v) {
        var r = rowOf(sid)
        if (r >= 0) apps.setProperty(r, "vol", v)
        var p = pendingApps
        p[sid] = v
        pendingApps = p
        sendTimer.restart()
    }
    function toggleAppMute(sid) {
        var r = rowOf(sid)
        if (r >= 0) apps.setProperty(r, "muted", !apps.get(r).muted)
        cmd.exec("pactl", ["set-sink-input-mute", String(sid), "toggle"], function () { refresh() })
    }
    function toggleMasterMute() {
        masterMuted = !masterMuted
        cmd.exec("pactl", ["set-sink-mute", "@DEFAULT_SINK@", "toggle"], function () { refresh() })
    }
    function setOutput(name) {
        defaultSink = name
        cmd.exec("pactl", ["set-default-sink", name], function () { refresh() })
    }
    function shorten(t) { return t.length > 30 ? t.slice(0, 29) + "…" : t }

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
                text: "Audio"
                color: engine.fg
                font.pixelSize: Kirigami.Units.gridUnit * 1.1
                font.weight: Font.DemiBold
            }

            Rectangle {
                Layout.fillWidth: true
                visible: !page.known
                implicitHeight: msg.implicitHeight + Kirigami.Units.largeSpacing * 2
                radius: page.rad
                color: engine.alpha(engine.critCol, 0.18)
                Text {
                    id: msg
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing
                    wrapMode: Text.WordWrap
                    color: engine.fg
                    font.pixelSize: Kirigami.Units.gridUnit * 0.8
                    text: "Needs pactl and a running PipeWire or PulseAudio server (pulseaudio-utils / pipewire-pulse)."
                }
            }

            SliderRow {
                id: masterRow
                Layout.fillWidth: true
                engine: page.engine; rad: page.rad
                icon: page.masterMuted || page.masterVol === 0 ? "audio-volume-muted" : "audio-volume-high"
                label: page.masterMuted ? "Master volume (muted)" : "Master volume"
                available: page.known && page.masterKnown
                iconClickable: true
                value: page.masterVol
                onMoved: v => { page.masterVol = v; page.pendingMaster = v; sendTimer.restart() }
                onIconClicked: page.toggleMasterMute()
            }

            // Output device (only worth showing with more than one)
            ColumnLayout {
                Layout.fillWidth: true
                visible: page.sinks.length > 1
                spacing: Kirigami.Units.smallSpacing
                Text {
                    text: "Output"
                    color: engine.fgDim
                    font.pixelSize: Kirigami.Units.gridUnit * 0.75
                }
                Flow {
                    Layout.fillWidth: true
                    Layout.preferredHeight: childrenRect.height
                    spacing: Kirigami.Units.smallSpacing
                    Repeater {
                        model: page.sinks
                        delegate: Chip {
                            required property var modelData
                            engine: page.engine
                            text: page.shorten(modelData.description)
                            checked: modelData.name === page.defaultSink
                            onClicked: page.setOutput(modelData.name)
                        }
                    }
                }
            }

            Text {
                text: "Apps"
                color: engine.fgDim
                font.pixelSize: Kirigami.Units.gridUnit * 0.75
            }

            Repeater {
                model: apps
                delegate: SliderRow {
                    id: appRow
                    required property int sid
                    required property string appName
                    required property string iconName
                    required property real vol
                    required property bool muted
                    Layout.fillWidth: true
                    engine: page.engine; rad: page.rad
                    icon: iconName
                    label: muted ? appName + " (muted)" : appName
                    iconClickable: true
                    value: vol
                    onMoved: v => page.setApp(sid, v)
                    onIconClicked: page.toggleAppMute(sid)
                    onDraggingChanged: {
                        if (dragging) page.draggingSid = sid
                        else if (page.draggingSid === sid) page.draggingSid = -1
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                visible: page.known && apps.count === 0
                horizontalAlignment: Text.AlignHCenter
                color: engine.fgDim
                font.pixelSize: Kirigami.Units.gridUnit * 0.8
                text: "No app is playing sound right now. Start something and it will appear here."
            }
        }
    }
}
