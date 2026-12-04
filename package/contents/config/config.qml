import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: "Shell"
        icon: "view-list-icons"
        source: "configShell.qml"
    }
    ConfigCategory {
        name: "Appearance"
        icon: "preferences-desktop-theme-global"
        source: "configAppearance.qml"
    }
    ConfigCategory {
        name: "Visualizer"
        icon: "multimedia-volume-control"
        source: "configVisualizer.qml"
    }
    ConfigCategory {
        name: "System monitor"
        icon: "utilities-system-monitor"
        source: "configMonitor.qml"
    }
    ConfigCategory {
        name: "Weather"
        icon: "weather-few-clouds"
        source: "configWeather.qml"
    }
}
