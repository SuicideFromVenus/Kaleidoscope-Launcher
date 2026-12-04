import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    readonly property var cfg: Plasmoid.configuration

    Plasmoid.backgroundHints: cfg.backgroundStyle === "plasma"
        ? PlasmaCore.Types.DefaultBackground
        : PlasmaCore.Types.NoBackground

    toolTipMainText: "Kaleidoscope"
    // Panel icon needs the engine only when a live effect is switched on.
    readonly property bool panelNeedsEngine: cfg.panelEffects && (cfg.compactViz || cfg.logoPulse)

    toolTipSubText: {
        var lines = []
        if (hud.running)
            lines.push("CPU " + Math.round(hud.cpu * 100) + "%   RAM " + Math.round(hud.ram * 100) + "%"
                + (hud.hasBattery ? "   BAT " + Math.round(hud.battery * 100) + "%" + (hud.batteryCharging ? " ⚡" : "") : ""))
        if (hud.weather.active && hud.weather.hasData)
            lines.push(hud.weather.summaryText)
        return lines.length > 0 ? lines.join("\n") : "Click to open"
    }

    Engine {
        id: hud
        cfg: root.cfg
        running: Plasmoid.formFactor === PlasmaCore.Types.Planar || root.expanded || root.panelNeedsEngine
    }

    compactRepresentation: CompactRepresentation {
        engine: hud
        cfg: root.cfg
        onClicked: root.expanded = !root.expanded
    }

    fullRepresentation: FullRepresentation {
        engine: hud
        cfg: root.cfg
        expanded: root.expanded
        onCloseRequested: root.expanded = false
        onConfigureRequested: {
            var a = Plasmoid.internalAction ? Plasmoid.internalAction("configure") : null
            if (a) a.trigger()
        }
    }
}
