import QtQuick
import org.kaleidoscope.audio

Item {
    readonly property bool available: src.available
    readonly property string source: src.source

    WallpaperSource {
        id: src
        running: true
    }
}
