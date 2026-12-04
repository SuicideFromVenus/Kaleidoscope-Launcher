import QtQuick
import org.kde.ksysguard.sensors as Sensors
import org.kde.ksysguard.formatter as Formatter

// Everything the widget draws from lives here: smoothed audio spectrum,
// sensor readings, history buffers and the colour palette.
Item {
    id: eng

    property var cfg
    property bool running: true

    // ---- audio -----------------------------------------------------------
    property var spectrum: []
    property var peaks: []
    property real bass: 0
    property real mid: 0
    property real treble: 0
    property real level: 0
    property bool audioActive: false
    property real hueShift: 0
    property double lastAudio: 0

    readonly property bool backendMissing: backend.status === Loader.Error
    readonly property bool backendFailed: backend.item !== null && !backend.item.available && backend.item.error !== ""
    readonly property string statusText: {
        if (!cfg.vizEnabled) return "Monitor only"
        if (backendMissing) return "Demo (audio plugin missing)"
        if (backendFailed) return "Demo (cava not found)"
        return audioActive ? "Live" : "Idle"
    }

    // ---- palette ---------------------------------------------------------
    // Every colour below is "Auto" (read live from the active Plasma colour
    // scheme) unless its own override switch is on in Configure > Appearance.
    SchemeColors { id: scheme }
    property alias schemeColors: scheme

    function pick(custom, value, fallback) { return custom ? Qt.color(value) : fallback }
    function lum(c) { return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b }
    function mix(a, b, f) {
        return Qt.rgba(a.r + (b.r - a.r) * f, a.g + (b.g - a.g) * f, a.b + (b.b - a.b) * f, 1)
    }
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }

    // Accent shades: the scheme accent itself, then lighter / lighter still
    // (darker on light schemes) towards the scheme's text colour, so the
    // gradient stays in the accent's own hue like Plasma's own widgets.
    readonly property color accentBase: scheme.accent
    readonly property color themeA: accentBase
    readonly property color themeB: mix(accentBase, scheme.text, 0.22)
    readonly property color themeC: mix(accentBase, scheme.text, 0.42)

    readonly property color colA: cfg.colorMode === "theme" ? themeA : cfg.colorMode === "scheme" ? scheme.accent : cfg.colorA
    readonly property color colB: cfg.colorMode === "theme" ? themeB : cfg.colorMode === "scheme" ? scheme.link : cfg.colorB
    readonly property color colC: cfg.colorMode === "theme" ? themeC : cfg.colorMode === "scheme" ? scheme.visited : cfg.colorC

    readonly property bool usesSystemBackground: cfg.backgroundStyle === "plasma"

    // Panel fill, text and tracks
    readonly property color baseCol: pick(cfg.baseCustom, cfg.baseColor, scheme.window)
    // Text must stay readable on a custom glass/solid base even if the scheme's
    // text colour would not be.
    readonly property bool customBaseDrawn: cfg.baseCustom && (cfg.backgroundStyle === "glass" || cfg.backgroundStyle === "solid")
    readonly property color autoFg: customBaseDrawn
        ? (Math.abs(lum(scheme.text) - lum(baseCol)) > 0.35 ? scheme.text : (lum(baseCol) < 0.5 ? "#f2f4ff" : "#1b1e20"))
        : scheme.text
    readonly property color fg: pick(cfg.textCustom, cfg.textColor, autoFg)
    readonly property color fgDim: cfg.dimTextCustom ? Qt.color(cfg.dimTextColor) : Qt.rgba(fg.r, fg.g, fg.b, 0.62)
    readonly property color track: cfg.trackCustom ? Qt.color(cfg.trackColor) : Qt.rgba(fg.r, fg.g, fg.b, 0.12)

    // Status colours
    readonly property color warnCol: pick(cfg.warnCustom, cfg.warnColor, scheme.neutral)
    readonly property color critCol: pick(cfg.critCustom, cfg.critColor, scheme.negative)
    readonly property color chargeCol: pick(cfg.chargeCustom, cfg.chargeColor, scheme.positive)

    function gradientColor(t) {
        t = Math.max(0, Math.min(1, t))
        if (cfg.colorMode === "rainbow")
            return Qt.hsla((t * 0.85 + hueShift) % 1, 0.85, 0.62, 1)
        return t < 0.5 ? mix(colA, colB, t * 2) : mix(colB, colC, (t - 0.5) * 2)
    }

    // Other pieces
    readonly property color glowCol: cfg.glowCustom ? Qt.color(cfg.glowColor) : gradientColor(0.5)
    readonly property color logoCol: pick(cfg.logoCustom, cfg.logoColor, gradientColor(0.5))
    readonly property color netDownCol: pick(cfg.netDownCustom, cfg.netDownColor, gradientColor(0.2))
    readonly property color netUpCol: pick(cfg.netUpCustom, cfg.netUpColor, gradientColor(0.85))
    readonly property color weatherCol: pick(cfg.weatherCustom, cfg.weatherColor, colB)

    function batteryColor(v, charging) {
        var p = v * 100
        if (charging) return chargeCol
        if (p <= cfg.batteryCrit) return critCol
        if (p <= cfg.batteryWarn) return warnCol
        return gradientColor(0.1 + v * 0.55)
    }

    function levelColor(v) {
        var p = v * 100
        if (p >= cfg.critLevel) return critCol
        if (p >= cfg.warnLevel) return warnCol
        return gradientColor(0.1 + v * 0.55)
    }

    // ---- sensors ---------------------------------------------------------
    function num(v) { var n = Number(v); return isFinite(n) ? n : 0 }
    function clamp01(v) { return Math.max(0, Math.min(1, v)) }

    Sensors.Sensor { id: sCpu; sensorId: eng.cfg.cpuSensor; enabled: eng.running && eng.cfg.showCpu; updateRateLimit: eng.cfg.updateInterval }
    Sensors.Sensor { id: sRamU; sensorId: eng.cfg.ramUsedSensor; enabled: eng.running && eng.cfg.showRam; updateRateLimit: eng.cfg.updateInterval }
    Sensors.Sensor { id: sRamT; sensorId: eng.cfg.ramTotalSensor; enabled: eng.running && eng.cfg.showRam; updateRateLimit: eng.cfg.updateInterval }
    Sensors.Sensor { id: sGpu; sensorId: eng.cfg.gpuSensor; enabled: eng.running && eng.cfg.showGpu; updateRateLimit: eng.cfg.updateInterval }
    Sensors.Sensor { id: sTemp; sensorId: eng.cfg.tempSensor; enabled: eng.running && eng.cfg.showTemp; updateRateLimit: eng.cfg.updateInterval }
    Sensors.Sensor { id: sDown; sensorId: eng.cfg.netDownSensor; enabled: eng.running && eng.cfg.showNet; updateRateLimit: eng.cfg.updateInterval }
    Sensors.Sensor { id: sUp; sensorId: eng.cfg.netUpSensor; enabled: eng.running && eng.cfg.showNet; updateRateLimit: eng.cfg.updateInterval }

    readonly property real cpu: clamp01(num(sCpu.value) / 100)
    readonly property real ram: num(sRamT.value) > 0 ? clamp01(num(sRamU.value) / num(sRamT.value)) : 0
    readonly property bool hasGpu: sGpu.value !== undefined
    readonly property real gpu: clamp01(num(sGpu.value) / 100)
    readonly property bool hasTemp: sTemp.value !== undefined
    readonly property real tempC: num(sTemp.value)
    readonly property real temp: clamp01(tempC / Math.max(30, cfg.tempMax))

    function fmtRate(s) {
        if (s.value === undefined) return "–"
        return Formatter.Formatter.formatValue(s.value, s.unit)
    }
    readonly property string downText: fmtRate(sDown)
    readonly property string upText: fmtRate(sUp)

    property var cpuHist: []
    property var downHist: []
    property var upHist: []
    function push(arr, v) {
        var a = arr.slice(-59)
        a.push(v)
        return a
    }
    Timer {
        interval: Math.max(250, eng.cfg.updateInterval)
        repeat: true
        running: eng.running
        onTriggered: {
            eng.cpuHist = eng.push(eng.cpuHist, eng.cpu)
            eng.downHist = eng.push(eng.downHist, eng.num(sDown.value))
            eng.upHist = eng.push(eng.upHist, eng.num(sUp.value))
        }
    }

    // ---- weather (Open-Meteo; see Weather.qml) ----------------------------
    // Polls on its own schedule, independent of whether the popup is open, so
    // the tooltip stays current and the popup opens with fresh data.
    Weather { id: wx; cfg: eng.cfg }
    property alias weather: wx

    // ---- battery (reads /sys/class/power_supply through the plugin) ------
    Loader {
        id: battLoader
        active: eng.cfg.showBattery && eng.running
        source: "BatteryBackend.qml"
    }
    readonly property bool hasBattery: battLoader.item !== null && battLoader.item.hasBattery
    readonly property real battery: hasBattery ? battLoader.item.percent : 0
    readonly property bool batteryCharging: hasBattery && battLoader.item.charging

    // ---- audio backend (optional C++ plugin, falls back to demo motion) ---
    Loader {
        id: backend
        active: eng.cfg.vizEnabled && eng.running
        source: "CavaBackend.qml"
        onLoaded: item.cfg = eng.cfg
    }

    function step(dt) {
        var n = Math.max(8, cfg.barCount)
        var raw = (backend.item && backend.item.values) ? backend.item.values : []
        var m = raw.length
        var now = Date.now()
        var mx = 0
        for (var k = 0; k < m; k++) if (raw[k] > mx) mx = raw[k]
        if (mx > 0.02) lastAudio = now
        var live = m > 0 && (now - lastAudio) < 1500
        if (live !== audioActive) audioActive = live

        var sens = cfg.sensitivity / 100
        var dec = 0.75 + 0.24 * (cfg.smoothing / 100)
        var t = now / 1000
        var prev = spectrum, pprev = peaks
        var out = new Array(n), pk = new Array(n)
        var sb = 0, sm = 0, st = 0, sa = 0
        for (var i = 0; i < n; i++) {
            var tgt = 0
            if (live) {
                tgt = Math.min(1, raw[Math.min(m - 1, Math.floor(i * m / n))] * sens)
            } else if (cfg.demoWhenIdle || backendMissing || backendFailed) {
                var base = 0.12 + 0.06 * Math.sin(t * 0.8)
                tgt = base * (0.6 + 0.4 * Math.sin(t * 1.7 + i * 0.5)) * (1 - 0.45 * i / n) + 0.02
            }
            var p = i < prev.length ? prev[i] : 0
            var v = tgt > p ? p + (tgt - p) * 0.65 : p * dec + tgt * (1 - dec)
            out[i] = v
            var q = i < pprev.length ? pprev[i] : 0
            pk[i] = v >= q ? v : Math.max(v, q - dt * 0.6)
            sa += v
            var f = i / n
            if (f < 0.12) sb += v; else if (f < 0.5) sm += v; else st += v
        }
        spectrum = out
        peaks = pk
        var nb = Math.max(1, Math.floor(n * 0.12)), nm = Math.max(1, Math.floor(n * 0.38)), nt = Math.max(1, n - nb - nm)
        bass = bass * 0.5 + Math.min(1, sb / nb) * 0.5
        mid = mid * 0.5 + Math.min(1, sm / nm) * 0.5
        treble = treble * 0.5 + Math.min(1, st / nt) * 0.5
        level = sa / n
        if (cfg.colorMode === "rainbow")
            hueShift = (hueShift + dt * cfg.rainbowSpeed / 200) % 1
    }

    Timer {
        id: tick
        interval: Math.max(8, Math.round(1000 / Math.max(15, eng.cfg.fps)))
        repeat: true
        running: eng.running
        onTriggered: eng.step(interval / 1000)
    }
}
