import QtQuick
import org.kaleidoscope.audio

Item {
    property var cfg: null
    readonly property var values: src.values
    readonly property bool available: src.available
    readonly property string error: src.error

    CavaSource {
        id: src
        bars: cfg ? Math.max(8, cfg.barCount) : 48
        framerate: cfg ? Math.min(60, Math.max(20, cfg.fps)) : 60
        cavaPath: cfg ? cfg.cavaPath : "cava"
        inputMethod: cfg ? cfg.inputMethod : "pulse"
        running: true
    }
}
