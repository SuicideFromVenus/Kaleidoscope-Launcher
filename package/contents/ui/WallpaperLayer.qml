import QtQuick
import QtQuick.Effects

// The active desktop wallpaper, cropped to fill and rounded, sitting behind
// the visualizer bars. Loaded through a Loader by its users so a missing
// plugin just means "no wallpaper" and the logo is shown instead.
Item {
    id: layer

    property var engine
    property var cfg
    property real radius: 12
    readonly property bool available: backend.item !== null && backend.item.available
    readonly property string source: available ? backend.item.source : ""
    readonly property bool ready: img.status === Image.Ready

    Loader {
        id: backend
        source: "WallpaperBackend.qml"
    }

    Image {
        id: img
        anchors.fill: parent
        visible: false
        source: layer.source
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        // decoded small: this is only ever a backdrop for a panel icon or popup strip
        sourceSize.width: 512
        sourceSize.height: 512
    }

    Rectangle {
        id: mask
        anchors.fill: parent
        radius: layer.radius
        visible: false
        layer.enabled: true
    }

    MultiEffect {
        anchors.fill: parent
        source: img
        visible: layer.ready
        maskEnabled: true
        maskSource: mask
        opacity: layer.cfg.wallpaperOpacity / 100
    }
}
