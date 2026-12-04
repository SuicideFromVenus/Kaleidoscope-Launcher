import QtQuick

// Current conditions from Open-Meteo (https://open-meteo.com, no API key).
//
// Location comes from one of three places, chosen in Configure -> Weather:
//   auto   approximate position from the public IP (ipwho.is), re-checked hourly
//   city   a place name resolved once through Open-Meteo's geocoder
//   manual latitude / longitude typed in
//
// Reliability: requests time out after 15 s, failures back off (30 s doubling up
// to the refresh interval), stale responses from superseded requests are
// dropped, and the last good reading is cached in the applet's config so a
// restart or login shows data immediately instead of an empty widget.
//
// Everything the UI needs is exposed as plain properties (tempText, label,
// iconName, kind, level, drift ...); no other file touches the network.
Item {
    id: wx
    visible: false

    property var cfg
    property bool running: true

    readonly property bool active: cfg.weatherEnabled
    readonly property real refreshMs: Math.max(5, cfg.weatherRefresh) * 60000
    readonly property bool fahrenheit: cfg.weatherUnits === "imperial"
        || (cfg.weatherUnits === "auto" && Qt.locale().measurementSystem === Locale.ImperialUSSystem)

    // Anything that changes where we are asking about invalidates the data.
    readonly property string locKey: cfg.weatherLocMode + "|" + cfg.weatherCity.trim().toLowerCase()
        + "|" + cfg.weatherLat.trim() + "|" + cfg.weatherLon.trim()

    // ---- location --------------------------------------------------------
    property bool hasLoc: false
    property real lat: 0
    property real lon: 0
    property double locTs: 0
    property string place: ""

    // ---- latest reading --------------------------------------------------
    property bool hasData: false
    property double dataTs: 0
    property int code: -1
    property bool isDay: true
    property real tempC: 0
    property real feelsC: 0
    property real hiC: 0
    property real loC: 0
    property bool hasRange: false
    property real windKmh: 0
    property real windDir: 0

    // ---- bookkeeping -----------------------------------------------------
    // "", "locating", "loading", "offline", "nolocation", "notfound"
    property string status: ""
    property bool busy: false
    property int failures: 0
    property double retryAt: 0
    property int seq: 0
    property double now: Date.now()
    property var abortFn: null

    // ---- derived: what the UI binds to ----------------------------------
    readonly property var info: describe(code, isDay)
    readonly property string label: info.label
    readonly property string iconName: info.icon
    readonly property bool stale: hasData && (now - dataTs) > refreshMs * 2.5
    readonly property bool fresh: hasData && (now - dataTs) < 3 * 3600000

    function deg(c) { return Math.round(fahrenheit ? c * 9 / 5 + 32 : c) }
    readonly property string tempText: hasData ? deg(tempC) + "°" + (fahrenheit ? "F" : "C") : "–"
    readonly property string feelsText: hasData ? "Feels " + deg(feelsC) + "°" : ""
    readonly property string rangeText: hasData && hasRange ? "H " + deg(hiC) + "°  L " + deg(loC) + "°" : ""
    readonly property string updatedText: hasData ? Qt.formatTime(new Date(dataTs), Locale.ShortFormat) : ""

    readonly property string detailText: {
        if (!hasData) return ""
        var p = []
        if (cfg.weatherShowFeels) p.push(feelsText)
        if (cfg.weatherShowRange && hasRange) p.push(rangeText)
        if (cfg.weatherShowPlace && place.length > 0) p.push(place)
        return p.join("  ·  ")
    }
    readonly property string summaryText: !hasData ? "" : label + ", " + tempText
        + (place.length > 0 ? "  ·  " + place : "")
        + (stale ? "  (updated " + updatedText + ")" : "")
    readonly property string statusText: {
        switch (status) {
        case "locating": return "Locating…"
        case "loading": return "Loading weather…"
        case "nolocation": return "Set a location in Configure → Weather"
        case "notfound": return "Location not found"
        case "offline": return "Weather unavailable"
        default: return hasData ? "" : "Waiting for weather…"
        }
    }

    // ---- derived: what the overlay binds to ------------------------------
    readonly property bool previewing: active && cfg.weatherPreview !== "off"
    readonly property string kind: {
        if (!active || !cfg.weatherOverlay) return "none"
        if (previewing) return cfg.weatherPreview
        return fresh ? info.kind : "none"
    }
    readonly property real level: previewing ? 0.75 : (fresh ? info.level : 0)
    // Wind pushes rain and snow sideways. Meteorological direction is where the
    // wind comes FROM, so the travel direction is +180 deg; east is positive x.
    readonly property real drift: previewing ? 0.12
        : Math.sin((windDir + 180) * Math.PI / 180) * Math.min(0.45, windKmh / 70)

    // WMO weather interpretation codes -> label, Breeze icon, overlay effect.
    function describe(c, day) {
        function r(label, icon, kind, level) { return { label: label, icon: icon, kind: kind || "none", level: level || 0 } }
        switch (c) {
        case 0:  return r("Clear", day ? "weather-clear" : "weather-clear-night")
        case 1:  return r("Mostly clear", day ? "weather-few-clouds" : "weather-few-clouds-night")
        case 2:  return r("Partly cloudy", day ? "weather-clouds" : "weather-clouds-night")
        case 3:  return r("Overcast", "weather-overcast")
        case 45: return r("Fog", "weather-fog", "fog", 0.7)
        case 48: return r("Freezing fog", "weather-fog", "fog", 0.9)
        case 51: return r("Light drizzle", "weather-showers-scattered", "rain", 0.2)
        case 53: return r("Drizzle", "weather-showers-scattered", "rain", 0.3)
        case 55: return r("Heavy drizzle", "weather-showers-scattered", "rain", 0.45)
        case 56: return r("Freezing drizzle", "weather-freezing-rain", "rain", 0.35)
        case 57: return r("Heavy freezing drizzle", "weather-freezing-rain", "rain", 0.5)
        case 61: return r("Light rain", "weather-showers-scattered", "rain", 0.4)
        case 63: return r("Rain", "weather-showers", "rain", 0.7)
        case 65: return r("Heavy rain", "weather-showers", "rain", 1.0)
        case 66: return r("Freezing rain", "weather-freezing-rain", "rain", 0.7)
        case 67: return r("Heavy freezing rain", "weather-freezing-rain", "rain", 1.0)
        case 71: return r("Light snow", "weather-snow-scattered", "snow", 0.35)
        case 73: return r("Snow", "weather-snow", "snow", 0.65)
        case 75: return r("Heavy snow", "weather-snow", "snow", 1.0)
        case 77: return r("Snow grains", "weather-snow-scattered", "snow", 0.4)
        case 80: return r("Light showers", "weather-showers-scattered", "rain", 0.45)
        case 81: return r("Rain showers", "weather-showers", "rain", 0.75)
        case 82: return r("Violent showers", "weather-showers", "rain", 1.0)
        case 85: return r("Light snow showers", "weather-snow-scattered", "snow", 0.5)
        case 86: return r("Heavy snow showers", "weather-snow", "snow", 1.0)
        case 95: return r("Thunderstorm", "weather-storm", "storm", 0.7)
        case 96: return r("Thunderstorm with hail", "weather-storm", "storm", 0.9)
        case 99: return r("Severe thunderstorm with hail", "weather-storm", "storm", 1.0)
        default: return r("No data", "weather-none-available")
        }
    }

    // ---- network ---------------------------------------------------------
    function num(v, d) { return (v === null || v === undefined || !isFinite(Number(v))) ? d : Number(v) }

    // One GET returning parsed JSON. `token` ties the reply to the request
    // generation: if settings changed meanwhile, the reply is silently dropped.
    function http(url, token, ok, bad) {
        var xhr = new XMLHttpRequest()
        var settled = false
        function settle(err, json) {
            if (settled) return
            settled = true
            watchdog.stop()
            wx.abortFn = null
            if (token !== wx.seq) return
            if (err) bad(err); else ok(json)
        }
        wx.abortFn = function() { try { xhr.abort() } catch (e) {} settle("timeout") }
        watchdog.restart()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== 4) return
            if (xhr.status !== 200) { settle(xhr.status === 0 ? "network" : "HTTP " + xhr.status); return }
            var j
            try { j = JSON.parse(xhr.responseText) } catch (e) { settle("bad response"); return }
            settle(null, j)
        }
        xhr.open("GET", url)
        xhr.send()
    }

    function fail(kind, wait) {
        busy = false
        failures++
        var back = wait ? refreshMs : Math.min(refreshMs, 30000 * Math.pow(2, Math.min(failures - 1, 6)))
        retryAt = Date.now() + back
        status = hasData ? "" : (kind || "offline")
    }

    function setLocation(la, lo, name) {
        lat = la; lon = lo; place = name; hasLoc = true; locTs = Date.now()
    }

    function locate(token) {
        var mode = cfg.weatherLocMode
        var hadLoc = hasLoc

        // A failed re-check of an already known place is not fatal.
        function locFail(kind, wait) {
            if (hadLoc) fetchWeather(token); else fail(kind, wait)
        }

        if (mode === "manual") {
            var la = parseFloat(cfg.weatherLat.replace(",", "."))
            var lo = parseFloat(cfg.weatherLon.replace(",", "."))
            if (!isFinite(la) || !isFinite(lo) || la < -90 || la > 90 || lo < -180 || lo > 180) {
                busy = false
                status = "nolocation"
                return
            }
            setLocation(la, lo, la.toFixed(2) + ", " + lo.toFixed(2))
            fetchWeather(token)
        } else if (mode === "city") {
            var name = cfg.weatherCity.trim()
            if (name.length < 2) { busy = false; status = "nolocation"; return }
            http("https://geocoding-api.open-meteo.com/v1/search?name=" + encodeURIComponent(name)
                 + "&count=1&language=en&format=json", token, function(j) {
                var r = j.results && j.results.length > 0 ? j.results[0] : null
                if (!r || !isFinite(Number(r.latitude)) || !isFinite(Number(r.longitude))) { locFail("notfound", true); return }
                setLocation(Number(r.latitude), Number(r.longitude), r.name + (r.admin1 ? ", " + r.admin1 : ""))
                fetchWeather(token)
            }, function(e) { locFail("offline") })
        } else {
            http("https://ipwho.is/", token, function(j) {
                if (!j || j.success === false || !isFinite(Number(j.latitude)) || !isFinite(Number(j.longitude))) { locFail("offline"); return }
                var nm = j.city ? j.city + (j.region_code ? ", " + j.region_code : "") : (j.region || j.country || "")
                setLocation(Number(j.latitude), Number(j.longitude), nm)
                fetchWeather(token)
            }, function(e) { locFail("offline") })
        }
    }

    function fetchWeather(token) {
        if (!hasData) status = "loading"
        var url = "https://api.open-meteo.com/v1/forecast?latitude=" + lat.toFixed(4) + "&longitude=" + lon.toFixed(4)
            + "&current=temperature_2m,apparent_temperature,is_day,weather_code,wind_speed_10m,wind_direction_10m"
            + "&daily=temperature_2m_max,temperature_2m_min&forecast_days=1&timezone=auto"
        http(url, token, function(j) {
            var c = j.current
            if (!c || typeof c.temperature_2m !== "number" || typeof c.weather_code !== "number") { fail("offline"); return }
            tempC = c.temperature_2m
            feelsC = num(c.apparent_temperature, c.temperature_2m)
            code = c.weather_code
            isDay = num(c.is_day, 1) !== 0
            windKmh = num(c.wind_speed_10m, 0)
            windDir = num(c.wind_direction_10m, 0)
            var d = j.daily
            hasRange = !!d && !!d.temperature_2m_max && !!d.temperature_2m_min
                && typeof d.temperature_2m_max[0] === "number" && typeof d.temperature_2m_min[0] === "number"
            hiC = hasRange ? d.temperature_2m_max[0] : 0
            loC = hasRange ? d.temperature_2m_min[0] : 0
            dataTs = Date.now()
            now = dataTs
            hasData = true
            status = ""
            failures = 0
            retryAt = 0
            busy = false
            saveCache()
        }, function(e) { fail("offline") })
    }

    function needLocate() {
        return !hasLoc || (cfg.weatherLocMode === "auto" && Date.now() - locTs > 3600000)
    }

    function refresh() {
        busy = true
        var token = ++seq
        if (needLocate()) {
            if (!hasLoc) status = "locating"
            locate(token)
        } else {
            fetchWeather(token)
        }
    }

    function maybeRefresh() {
        if (!active || busy) return
        var t = Date.now()
        if (t < retryAt) return
        if (hasData && hasLoc && t - dataTs < refreshMs) return
        refresh()
    }

    // ---- cache (survives restarts; keyed by the location settings) -------
    function saveCache() {
        try {
            cfg.weatherCache = JSON.stringify({
                key: locKey, lat: lat, lon: lon, locTs: locTs, place: place,
                ts: dataTs, code: code, day: isDay, t: tempC, f: feelsC,
                hi: hiC, lo: loC, range: hasRange, ws: windKmh, wd: windDir
            })
        } catch (e) {}
    }
    function loadCache() {
        try {
            var c = JSON.parse(cfg.weatherCache)
            if (!c || c.key !== locKey || typeof c.t !== "number") return
            lat = c.lat; lon = c.lon; locTs = c.locTs; place = c.place || ""
            hasLoc = isFinite(lat) && isFinite(lon)
            dataTs = c.ts; code = c.code; isDay = c.day; tempC = c.t; feelsC = c.f
            hiC = c.hi; loC = c.lo; hasRange = c.range; windKmh = c.ws; windDir = c.wd
            hasData = hasLoc
        } catch (e) {}
    }

    function reset() {
        seq++
        busy = false
        hasLoc = false
        hasData = false
        place = ""
        status = ""
        failures = 0
        retryAt = 0
        if (active) Qt.callLater(maybeRefresh)
    }

    onLocKeyChanged: reset()
    Component.onCompleted: loadCache()

    Timer {
        interval: 30000
        repeat: true
        running: wx.active && wx.running
        triggeredOnStart: true
        onTriggered: { wx.now = Date.now(); wx.maybeRefresh() }
    }
    Timer {
        id: watchdog
        interval: 15000
        onTriggered: if (wx.abortFn) wx.abortFn()
    }
}
