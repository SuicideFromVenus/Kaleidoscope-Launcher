import QtQuick

Item {
    id: sp
    property var history: []
    property color color: "white"
    property real floorMax: 1

    onHistoryChanged: c.requestPaint()
    onColorChanged: c.requestPaint()
    onWidthChanged: c.requestPaint()
    onHeightChanged: c.requestPaint()

    Canvas {
        id: c
        anchors.fill: parent
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var h = sp.history
            if (!h || h.length < 2) return
            var mx = sp.floorMax
            for (var i = 0; i < h.length; i++) if (h[i] > mx) mx = h[i]
            var pts = []
            for (var j = 0; j < h.length; j++)
                pts.push({ x: j / (h.length - 1) * width, y: height - 1.5 - (h[j] / mx) * (height - 3) })
            var fill = ctx.createLinearGradient(0, 0, 0, height)
            fill.addColorStop(0, Qt.rgba(sp.color.r, sp.color.g, sp.color.b, 0.35))
            fill.addColorStop(1, Qt.rgba(sp.color.r, sp.color.g, sp.color.b, 0))
            ctx.beginPath()
            ctx.moveTo(0, height); ctx.lineTo(pts[0].x, pts[0].y)
            for (var k = 1; k < pts.length - 1; k++)
                ctx.quadraticCurveTo(pts[k].x, pts[k].y, (pts[k].x + pts[k + 1].x) / 2, (pts[k].y + pts[k + 1].y) / 2)
            ctx.lineTo(pts[pts.length - 1].x, pts[pts.length - 1].y)
            ctx.lineTo(width, height); ctx.closePath()
            ctx.fillStyle = fill; ctx.fill()
            ctx.lineWidth = 1.5; ctx.lineJoin = "round"; ctx.strokeStyle = sp.color
            ctx.beginPath(); ctx.moveTo(pts[0].x, pts[0].y)
            for (var m = 1; m < pts.length - 1; m++)
                ctx.quadraticCurveTo(pts[m].x, pts[m].y, (pts[m].x + pts[m + 1].x) / 2, (pts[m].y + pts[m + 1].y) / 2)
            ctx.lineTo(pts[pts.length - 1].x, pts[pts.length - 1].y)
            ctx.stroke()
        }
    }
}
