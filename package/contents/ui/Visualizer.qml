import QtQuick
import QtQuick.Effects

// Mirrored bars, symmetric about the horizontal centre line.
Item {
    id: viz

    property var engine
    property var cfg
    property real glow: cfg.glowIntensity / 100
    property real minBarPx: 3          // never draw bars thinner than this; fewer, wider bars in small spaces

    Connections {
        target: viz.engine
        function onSpectrumChanged() { cv.requestPaint() }
    }
    onWidthChanged: cv.requestPaint()
    onHeightChanged: cv.requestPaint()

    MultiEffect {
        anchors.fill: cv
        source: cv
        visible: viz.glow > 0.01
        blurEnabled: true
        blurMax: 40
        blur: 1.0
        brightness: 0.25
        saturation: 0.4
        colorization: cfg.glowCustom ? 0.9 : 0
        colorizationColor: engine.glowCol
        opacity: Math.min(1, viz.glow * 1.2)
        autoPaddingEnabled: false
    }

    Canvas {
        id: cv
        anchors.fill: parent
        renderTarget: Canvas.FramebufferObject
        onPaint: viz.draw(cv)
    }

    function gradCol(t) { return engine.gradientColor(t) }
    function ac(c, a) { return engine.alpha(c, a) }

    // average neighbouring bins down to m bars
    function resample(a, m) {
        var n = a.length
        if (m >= n) return a
        var out = new Array(m)
        for (var i = 0; i < m; i++) {
            var a0 = Math.floor(i * n / m)
            var a1 = Math.max(a0 + 1, Math.floor((i + 1) * n / m))
            var sum = 0
            for (var k = a0; k < a1; k++) sum += a[k]
            out[i] = sum / (a1 - a0)
        }
        return out
    }

    function draw(canvas) {
        var ctx = canvas.getContext("2d")
        ctx.reset()
        var W = canvas.width, H = canvas.height
        var spec = engine.spectrum
        if (!spec || spec.length < 2 || W < 8 || H < 8) return

        // leave room inside the canvas so the glow blur is not cut off at the edges
        var pad = glow > 0.01 ? Math.min(W, H) * 0.06 : 0
        var w = W - pad * 2, h = H - pad * 2
        ctx.translate(pad, pad)

        var maxBars = Math.max(4, Math.floor(w / minBarPx))
        var s = resample(spec, maxBars)
        var pk = resample(engine.peaks, maxBars)
        var n = s.length
        var slot = w / n, bw = Math.max(1.5, slot * cfg.barWidth / 100)
        var maxH = h * 0.96
        for (var i = 0; i < n; i++) {
            var bh = Math.max(bw, s[i] * maxH)
            var x = i * slot + (slot - bw) / 2
            var y = (h - bh) / 2
            var t = i / Math.max(1, n - 1)
            ctx.fillStyle = gradCol(t)
            ctx.beginPath(); ctx.roundedRect(x, y, bw, bh, bw / 2, bw / 2); ctx.fill()
            if (cfg.peaks) {
                var ph = Math.max(bw, pk[i] * maxH)
                var cap = Math.max(1.5, bw * 0.45)
                ctx.fillStyle = ac(gradCol(t), 0.85)
                ctx.fillRect(x, (h - ph) / 2 - cap * 1.6, bw, cap)
                ctx.fillRect(x, (h + ph) / 2 + cap * 0.6, bw, cap)
            }
        }
    }
}
