import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property string cfg_logoSource
    property int cfg_logoScale
    property bool cfg_logoTint
    property bool cfg_logoPulse
    property bool cfg_showHalo
    property string cfg_titleText
    property bool cfg_showTitle
    property string cfg_backgroundStyle
    property int cfg_backgroundOpacity
    property int cfg_glassTint
    property int cfg_glassBorder
    property int cfg_glassBorderWidth
    property int cfg_glassSheen
    property int cfg_cornerRadius
    property string cfg_baseColor
    property bool cfg_accentTint
    property int cfg_glowIntensity
    property string cfg_colorMode
    property string cfg_colorA
    property string cfg_colorB
    property string cfg_colorC
    property int cfg_rainbowSpeed
    property bool cfg_panelEffects
    property bool cfg_panelTile
    property bool cfg_glowCustom
    property string cfg_glowColor
    property bool cfg_compactViz
    property int cfg_logoOpacity
    property string cfg_overlaySource
    property int cfg_wallpaperOpacity
    property bool cfg_baseCustom
    property bool cfg_textCustom
    property string cfg_textColor
    property bool cfg_dimTextCustom
    property string cfg_dimTextColor
    property bool cfg_trackCustom
    property string cfg_trackColor
    property bool cfg_warnCustom
    property string cfg_warnColor
    property bool cfg_critCustom
    property string cfg_critColor
    property bool cfg_chargeCustom
    property string cfg_chargeColor
    property bool cfg_logoCustom
    property string cfg_logoColor
    property bool cfg_netDownCustom
    property string cfg_netDownColor
    property bool cfg_netUpCustom
    property string cfg_netUpColor
    property bool cfg_weatherCustom
    property string cfg_weatherColor

    // Live view of the active scheme, used for the "Follows Plasma" swatches
    SchemeColors { id: scheme }
    function dim(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }

    // Everything back to "follow the active Plasma colour scheme"
    function matchPlasma() {
        cfg_backgroundStyle = "plasma"
        cfg_colorMode = "theme"
        cfg_accentTint = false
        cfg_glowIntensity = 35
        cfg_compactViz = true
        cfg_panelEffects = false
        cfg_glowCustom = false
        cfg_baseCustom = false
        cfg_textCustom = false
        cfg_dimTextCustom = false
        cfg_trackCustom = false
        cfg_warnCustom = false
        cfg_critCustom = false
        cfg_chargeCustom = false
        cfg_logoCustom = false
        cfg_netDownCustom = false
        cfg_netUpCustom = false
        cfg_weatherCustom = false
    }

    Kirigami.FormLayout {
        QQC2.Button {
            Kirigami.FormData.label: "Preset:"
            icon.name: "preferences-desktop-theme-global"
            text: "Reset all colours to Plasma"
            onClicked: page.matchPlasma()
            QQC2.ToolTip.text: "Native frame; every colour follows the active colour scheme"
            QQC2.ToolTip.visible: hovered
            QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Logo" }

        RowLayout {
            Kirigami.FormData.label: "Image or icon name:"
            Kirigami.Icon {
                source: page.cfg_logoSource.charAt(0) === "/" ? "file://" + page.cfg_logoSource : page.cfg_logoSource
                implicitWidth: Kirigami.Units.iconSizes.medium
                implicitHeight: Kirigami.Units.iconSizes.medium
            }
            QQC2.TextField {
                text: page.cfg_logoSource
                Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                onEditingFinished: page.cfg_logoSource = text
            }
            QQC2.Button {
                icon.name: "document-open"
                text: "Browse"
                onClicked: logoDialog.open()
            }
        }
        FileDialog {
            id: logoDialog
            nameFilters: ["Images (*.svg *.svgz *.png *.jpg *.jpeg *.webp)"]
            onAccepted: page.cfg_logoSource = selectedFile.toString().replace("file://", "")
        }
        CfgSlider {
            Kirigami.FormData.label: "Logo size:"
            from: 40; to: 160; value: page.cfg_logoScale; suffix: "%"
            onPicked: v => page.cfg_logoScale = v
        }
        CfgCombo {
            Kirigami.FormData.label: "Behind the bars:"
            model: [
                { text: "Active wallpaper", value: "wallpaper" },
                { text: "Logo", value: "logo" }
            ]
            value: page.cfg_overlaySource
            onPicked: v => page.cfg_overlaySource = v
        }
        CfgSlider {
            Kirigami.FormData.label: "Wallpaper opacity:"
            enabled: page.cfg_overlaySource === "wallpaper"
            from: 5; to: 100; value: page.cfg_wallpaperOpacity; suffix: "%"
            onPicked: v => page.cfg_wallpaperOpacity = v
        }
        CfgSlider {
            Kirigami.FormData.label: "Logo opacity behind bars:"
            enabled: page.cfg_overlaySource === "logo"
            from: 5; to: 100; value: page.cfg_logoOpacity; suffix: "%"
            onPicked: v => page.cfg_logoOpacity = v
        }
        QQC2.CheckBox { text: "Tint with accent colour (monochrome logos)"; checked: page.cfg_logoTint; onToggled: page.cfg_logoTint = checked }
        QQC2.CheckBox { text: "Pulse with the bass"; checked: page.cfg_logoPulse; onToggled: page.cfg_logoPulse = checked }
        QQC2.CheckBox { text: "Glow behind logo"; checked: page.cfg_showHalo; onToggled: page.cfg_showHalo = checked }
        QQC2.CheckBox {
            Kirigami.FormData.label: "Panel icon:"
            text: "Live effects (visualizer bars, backdrop tile, pulse)"
            checked: page.cfg_panelEffects
            onToggled: page.cfg_panelEffects = checked
        }
        QQC2.CheckBox { text: "Backdrop tile behind the icon"; enabled: page.cfg_panelEffects; checked: page.cfg_panelTile; onToggled: page.cfg_panelTile = checked }
        QQC2.CheckBox { text: "Show visualizer bars over the wallpaper / logo"; enabled: page.cfg_panelEffects; checked: page.cfg_compactViz; onToggled: page.cfg_compactViz = checked }
        QQC2.Label {
            visible: !page.cfg_panelEffects
            text: "Effects off: the panel icon is a plain launcher-style logo and uses no CPU while collapsed."
            wrapMode: Text.WordWrap
            opacity: 0.7
            Layout.maximumWidth: Kirigami.Units.gridUnit * 20
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Panel" }

        CfgCombo {
            Kirigami.FormData.label: "Background:"
            model: [
                { text: "Glass", value: "glass" },
                { text: "Solid", value: "solid" },
                { text: "Transparent", value: "transparent" },
                { text: "Plasma theme", value: "plasma" }
            ]
            value: page.cfg_backgroundStyle
            onPicked: v => page.cfg_backgroundStyle = v
        }
        QQC2.Label {
            Kirigami.FormData.label: "Colours:"
            text: "Everything follows your Plasma colour scheme and accent, and updates when you change them. Tick Custom on any colour to set it by hand."
            wrapMode: Text.WordWrap
            opacity: 0.7
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }
        ColorRole {
            Kirigami.FormData.label: "Base colour:"
            autoColor: scheme.window
            custom: page.cfg_baseCustom
            value: page.cfg_baseColor
            onCustomToggled: on => page.cfg_baseCustom = on
            onPicked: c => page.cfg_baseColor = c
        }
        CfgSlider {
            Kirigami.FormData.label: "Background opacity:"
            enabled: page.cfg_backgroundStyle === "glass"
            from: 0; to: 100; value: page.cfg_backgroundOpacity; suffix: "%"
            onPicked: v => page.cfg_backgroundOpacity = v
        }
        QQC2.CheckBox {
            Kirigami.FormData.label: "Glass tint:"
            text: "Tint the glass with the accent palette"
            enabled: page.cfg_backgroundStyle === "glass"
            checked: page.cfg_accentTint
            onToggled: page.cfg_accentTint = checked
        }
        CfgSlider {
            Kirigami.FormData.label: "Tint strength:"
            enabled: page.cfg_backgroundStyle === "glass" && page.cfg_accentTint
            from: 0; to: 100; value: page.cfg_glassTint; suffix: "%"
            onPicked: v => page.cfg_glassTint = v
        }
        CfgSlider {
            Kirigami.FormData.label: "Edge highlight:"
            enabled: page.cfg_backgroundStyle === "glass"
            from: 0; to: 100; value: page.cfg_glassBorder; suffix: "%"
            onPicked: v => page.cfg_glassBorder = v
        }
        CfgSlider {
            Kirigami.FormData.label: "Edge width:"
            enabled: page.cfg_backgroundStyle === "glass" && page.cfg_glassBorder > 0
            from: 1; to: 4; value: page.cfg_glassBorderWidth; suffix: " px"
            onPicked: v => page.cfg_glassBorderWidth = v
        }
        CfgSlider {
            Kirigami.FormData.label: "Sheen:"
            enabled: page.cfg_backgroundStyle === "glass"
            from: 0; to: 100; value: page.cfg_glassSheen; suffix: "%"
            onPicked: v => page.cfg_glassSheen = v
        }
        CfgSlider {
            Kirigami.FormData.label: "Corner radius:"
            from: 0; to: 48; value: page.cfg_cornerRadius; suffix: " px"
            onPicked: v => page.cfg_cornerRadius = v
        }
        QQC2.CheckBox { Kirigami.FormData.label: "Title:"; text: "Show title"; checked: page.cfg_showTitle; onToggled: page.cfg_showTitle = checked }
        QQC2.TextField {
            Kirigami.FormData.label: "Title text:"
            text: page.cfg_titleText
            enabled: page.cfg_showTitle
            onEditingFinished: page.cfg_titleText = text
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Colour and glow" }

        CfgCombo {
            Kirigami.FormData.label: "Palette:"
            model: [
                { text: "Plasma accent (shades)", value: "theme" },
                { text: "Plasma scheme colours", value: "scheme" },
                { text: "Custom gradient", value: "custom" },
                { text: "Rainbow cycle", value: "rainbow" }
            ]
            value: page.cfg_colorMode
            onPicked: v => page.cfg_colorMode = v
        }
        ColorField { Kirigami.FormData.label: "Start:"; enabled: page.cfg_colorMode === "custom"; value: page.cfg_colorA; onPicked: c => page.cfg_colorA = c }
        ColorField { Kirigami.FormData.label: "Middle:"; enabled: page.cfg_colorMode === "custom"; value: page.cfg_colorB; onPicked: c => page.cfg_colorB = c }
        ColorField { Kirigami.FormData.label: "End:"; enabled: page.cfg_colorMode === "custom"; value: page.cfg_colorC; onPicked: c => page.cfg_colorC = c }
        CfgSlider {
            Kirigami.FormData.label: "Rainbow speed:"
            enabled: page.cfg_colorMode === "rainbow"
            from: 1; to: 100; value: page.cfg_rainbowSpeed
            onPicked: v => page.cfg_rainbowSpeed = v
        }
        CfgSlider {
            Kirigami.FormData.label: "Glow:"
            from: 0; to: 100; value: page.cfg_glowIntensity; suffix: "%"
            onPicked: v => page.cfg_glowIntensity = v
        }
        ColorRole {
            Kirigami.FormData.label: "Glow shade:"
            autoColor: scheme.accent
            custom: page.cfg_glowCustom
            value: page.cfg_glowColor
            onCustomToggled: on => page.cfg_glowCustom = on
            onPicked: c => page.cfg_glowColor = c
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Individual shades" }

        ColorRole {
            Kirigami.FormData.label: "Text:"
            autoColor: scheme.text
            custom: page.cfg_textCustom
            value: page.cfg_textColor
            onCustomToggled: on => page.cfg_textCustom = on
            onPicked: c => page.cfg_textColor = c
        }
        ColorRole {
            Kirigami.FormData.label: "Secondary text:"
            autoColor: page.dim(scheme.text, 0.62)
            custom: page.cfg_dimTextCustom
            value: page.cfg_dimTextColor
            onCustomToggled: on => page.cfg_dimTextCustom = on
            onPicked: c => page.cfg_dimTextColor = c
        }
        ColorRole {
            Kirigami.FormData.label: "Gauge track:"
            autoColor: page.dim(scheme.text, 0.12)
            custom: page.cfg_trackCustom
            value: page.cfg_trackColor
            onCustomToggled: on => page.cfg_trackCustom = on
            onPicked: c => page.cfg_trackColor = c
        }
        ColorRole {
            Kirigami.FormData.label: "Warning:"
            autoColor: scheme.neutral
            custom: page.cfg_warnCustom
            value: page.cfg_warnColor
            onCustomToggled: on => page.cfg_warnCustom = on
            onPicked: c => page.cfg_warnColor = c
        }
        ColorRole {
            Kirigami.FormData.label: "Critical:"
            autoColor: scheme.negative
            custom: page.cfg_critCustom
            value: page.cfg_critColor
            onCustomToggled: on => page.cfg_critCustom = on
            onPicked: c => page.cfg_critColor = c
        }
        ColorRole {
            Kirigami.FormData.label: "Battery charging:"
            autoColor: scheme.positive
            custom: page.cfg_chargeCustom
            value: page.cfg_chargeColor
            onCustomToggled: on => page.cfg_chargeCustom = on
            onPicked: c => page.cfg_chargeColor = c
        }
        ColorRole {
            Kirigami.FormData.label: "Logo tint:"
            autoColor: scheme.accent
            custom: page.cfg_logoCustom
            value: page.cfg_logoColor
            onCustomToggled: on => page.cfg_logoCustom = on
            onPicked: c => page.cfg_logoColor = c
        }
        ColorRole {
            Kirigami.FormData.label: "Download graph:"
            autoColor: scheme.accent
            custom: page.cfg_netDownCustom
            value: page.cfg_netDownColor
            onCustomToggled: on => page.cfg_netDownCustom = on
            onPicked: c => page.cfg_netDownColor = c
        }
        ColorRole {
            Kirigami.FormData.label: "Upload graph:"
            autoColor: scheme.accent
            custom: page.cfg_netUpCustom
            value: page.cfg_netUpColor
            onCustomToggled: on => page.cfg_netUpCustom = on
            onPicked: c => page.cfg_netUpColor = c
        }
        ColorRole {
            Kirigami.FormData.label: "Weather effects:"
            autoColor: scheme.link
            custom: page.cfg_weatherCustom
            value: page.cfg_weatherColor
            onCustomToggled: on => page.cfg_weatherCustom = on
            onPicked: c => page.cfg_weatherColor = c
        }
    }
}
