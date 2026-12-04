import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

// The panel icon. By default it behaves like the application launcher's icon:
// the (symbolic) logo fills the panel thickness and highlights on hover. With
// "live effects" on, mirrored visualizer bars are drawn over the active desktop
// wallpaper (or over the translucent logo, if chosen or if no wallpaper image
// can be found), optionally on a small backdrop tile.
Item {
    id: compact

    property var engine
    property var cfg
    signal clicked()

    readonly property bool horizontal: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

    readonly property bool live: cfg.panelEffects
    readonly property bool tile: live && cfg.panelTile
    readonly property bool bars: live && cfg.compactViz
    readonly property real side: Math.min(width, height)

    // wallpaper replaces the logo behind the bars once it has actually loaded
    readonly property bool wantWallpaper: live && cfg.overlaySource === "wallpaper"
    readonly property bool wallpaperShown: wantWallpaper && wpLoader.item !== null && wpLoader.item.ready

    readonly property string logoUrl: {
        var s = cfg.logoSource
        return s.length > 0 && s.charAt(0) === "/" ? "file://" + s : s
    }

    // Square in a panel, like the launcher icon
    Layout.minimumWidth: horizontal ? height : Kirigami.Units.iconSizes.small
    Layout.minimumHeight: vertical ? width : Kirigami.Units.iconSizes.small

    HudBackground {
        anchors.centerIn: parent
        width: compact.side
        height: compact.side
        visible: compact.tile
        engine: compact.engine
        cfg: compact.cfg
        styleOverride: "glass"
        radiusOverride: Math.round(compact.side * 0.28)
    }

    Loader {
        id: wpLoader
        anchors.centerIn: parent
        width: compact.side * (compact.tile ? 0.86 : 1.0)
        height: width
        active: compact.wantWallpaper
        visible: compact.wallpaperShown
        sourceComponent: WallpaperLayer {
            engine: compact.engine
            cfg: compact.cfg
            radius: Math.round(compact.side * (compact.tile ? 0.22 : 0.28))
        }
    }

    Kirigami.Icon {
        visible: !compact.wallpaperShown
        anchors.centerIn: parent
        width: compact.side * (compact.tile ? 0.8 : 1.0) * cfg.logoScale / 100
        height: width
        source: compact.logoUrl
        fallback: "start-here-kde-symbolic"
        active: mouse.containsMouse
        isMask: cfg.logoTint
        color: engine.logoCol
        // translucent only while the bars are drawn over it
        opacity: compact.bars ? cfg.logoOpacity / 100 : 1
        scale: compact.live && cfg.logoPulse ? 1 + engine.bass * 0.06 : 1
    }

    Visualizer {
        anchors.fill: parent
        anchors.margins: compact.side * (compact.tile ? 0.14 : 0.06)
        visible: compact.bars
        engine: compact.engine
        cfg: compact.cfg
        glow: cfg.glowIntensity / 100 * 0.6
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: compact.clicked()
    }
}
