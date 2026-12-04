import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import "Focus.js" as Focus
import org.kaleidoscope.audio

// Colour schemes with live previews, light/dark switching and accent colours.
// Everything is applied through Plasma's own plasma-apply-colorscheme, so the
// whole desktop restyles exactly as it would from System Settings.
TabPage {
    id: page

    property string filter: "all"      // all | dark | light
    property string status: ""
    property bool statusIsError: false
    property bool working: false

    // Plasma's own accent presets.
    readonly property var accents: [
        "#e93a9a", "#e93d58", "#e9643a", "#e8b849", "#3bb566",
        "#1abc9c", "#3daee9", "#926ee4", "#8f9aa5"
    ]

    SchemeSource { id: schemes }
    Cmd { id: cmd }

    readonly property var all: schemes.schemes
    readonly property var shown: all.filter(function (s) {
        return filter === "all" || (filter === "dark") === s.dark
    })

    function find(id) {
        for (var i = 0; i < all.length; i++) if (all[i].id === id) return all[i]
        return null
    }
    readonly property var currentScheme: find(schemes.current)

    // Remember the last dark and light scheme so the toggle can swap between them.
    function remember(s) {
        if (!s) return
        if (s.dark) { if (cfg.lastDarkScheme !== s.id) cfg.lastDarkScheme = s.id }
        else if (cfg.lastLightScheme !== s.id) cfg.lastLightScheme = s.id
    }
    Connections {
        target: schemes
        function onCurrentChanged() { page.remember(page.find(schemes.current)) }
    }
    Component.onCompleted: remember(currentScheme)

    function report(code, err, okText, failHint) {
        working = false
        statusIsError = code !== 0
        if (code === 0) status = okText
        else if (code === -2) status = failHint
        else status = (err || "").trim().split("\n")[0] || "That didn't work."
    }

    function apply(s) {
        if (!s || working) return
        working = true
        status = ""
        cmd.exec("plasma-apply-colorscheme", [s.id], function (code, out, err) {
            report(code, err || out, "Applied " + s.name, "plasma-apply-colorscheme isn't installed.")
            if (code === 0) remember(s)
        })
    }

    function oppositeOf(cur) {
        var wantDark = !(cur && cur.dark)
        var id = wantDark ? cfg.lastDarkScheme : cfg.lastLightScheme
        var s = find(id)
        if (s && s.dark === wantDark) return s
        for (var i = 0; i < all.length; i++) if (all[i].dark === wantDark) return all[i]
        return null
    }

    function setAccent(hex) {
        if (working) return
        working = true
        status = ""
        cmd.exec("plasma-apply-colorscheme", ["--accent-color", hex], function (code, out, err) {
            report(code, err || out, "Accent set", "plasma-apply-colorscheme isn't installed.")
        })
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.largeSpacing

        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            ColumnLayout {
                spacing: 0
                Text {
                    text: "Colour scheme"
                    color: engine.fg
                    font.pixelSize: Kirigami.Units.gridUnit * 1.1
                    font.weight: Font.DemiBold
                }
                Text {
                    text: page.currentScheme ? page.currentScheme.name : (schemes.current.length > 0 ? schemes.current : "Unknown")
                    color: engine.fgDim
                    font.pixelSize: Kirigami.Units.gridUnit * 0.75
                }
            }
            Item { Layout.fillWidth: true }

            Chip { engine: page.engine; text: "All"; checked: page.filter === "all"; onClicked: page.filter = "all" }
            Chip { engine: page.engine; text: "Dark"; checked: page.filter === "dark"; onClicked: page.filter = "dark" }
            Chip { engine: page.engine; text: "Light"; checked: page.filter === "light"; onClicked: page.filter = "light" }
            Chip {
                engine: page.engine
                text: page.currentScheme && page.currentScheme.dark ? "Switch to light" : "Switch to dark"
                available: !page.working && page.oppositeOf(page.currentScheme) !== null
                onClicked: page.apply(page.oppositeOf(page.currentScheme))
            }
        }

        // Accent colour
        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing
            Text {
                text: "Accent"
                color: engine.fgDim
                font.pixelSize: Kirigami.Units.gridUnit * 0.75
                Layout.rightMargin: Kirigami.Units.smallSpacing
            }
            Repeater {
                model: page.accents
                delegate: Rectangle {
                    id: sw
                    required property string modelData
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 1.5
                    Layout.preferredHeight: Layout.preferredWidth
                    radius: width / 2
                    color: modelData
                    border.width: swArea.containsMouse ? 2 : 0
                    border.color: engine.fg
                    opacity: page.working ? 0.5 : 1
                    activeFocusOnTab: true
                    Keys.onReturnPressed: page.setAccent(sw.modelData)
                    Keys.onEnterPressed: page.setAccent(sw.modelData)
                    Keys.onSpacePressed: page.setAccent(sw.modelData)
                    onActiveFocusChanged: if (activeFocus) Focus.ensureVisible(sw)
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: -3
                        radius: width / 2
                        color: "transparent"
                        border.width: 2
                        border.color: engine.fg
                        visible: sw.activeFocus
                    }
                    MouseArea {
                        id: swArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.setAccent(sw.modelData)
                    }
                    QQC2.ToolTip.visible: swArea.containsMouse
                    QQC2.ToolTip.delay: 500
                    QQC2.ToolTip.text: sw.modelData
                }
            }
            Item { Layout.fillWidth: true }
            Text {
                Layout.maximumWidth: Kirigami.Units.gridUnit * 16
                elide: Text.ElideRight
                text: page.status
                color: page.statusIsError ? engine.critCol : engine.fgDim
                font.pixelSize: Kirigami.Units.gridUnit * 0.75
            }
        }

        // The schemes
        GridView {
            id: grid
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: page.shown
            readonly property int columns: Math.max(2, Math.floor(width / (Kirigami.Units.gridUnit * 9.5)))
            cellWidth: Math.floor(width / columns)
            cellHeight: Kirigami.Units.gridUnit * 4.6
            boundsBehavior: Flickable.StopAtBounds
            QQC2.ScrollBar.vertical: QQC2.ScrollBar {}

            delegate: Item {
                id: cell
                required property var modelData
                readonly property bool selected: modelData.id === schemes.current
                width: grid.cellWidth
                height: grid.cellHeight

                activeFocusOnTab: true
                Keys.onReturnPressed: page.apply(modelData)
                Keys.onEnterPressed: page.apply(modelData)
                Keys.onSpacePressed: page.apply(modelData)
                onActiveFocusChanged: if (activeFocus) Focus.ensureVisible(cell)
                Rectangle {
                    z: 5
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.smallSpacing
                    radius: page.rad
                    color: "transparent"
                    border.width: 3
                    border.color: engine.fg
                    visible: cell.activeFocus
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.smallSpacing
                    radius: page.rad
                    color: cell.modelData.window
                    border.width: cell.selected ? 2 : 1
                    border.color: cell.selected ? engine.colA : engine.alpha(cell.modelData.text, 0.25)
                    scale: tileArea.containsMouse ? 1.02 : 1
                    Behavior on scale { NumberAnimation { duration: 100 } }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: Kirigami.Units.largeSpacing
                        spacing: Kirigami.Units.smallSpacing
                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                Layout.fillWidth: true
                                text: cell.modelData.name
                                color: cell.modelData.text
                                elide: Text.ElideRight
                                font.pixelSize: Kirigami.Units.gridUnit * 0.8
                                font.weight: Font.DemiBold
                            }
                            Kirigami.Icon {
                                visible: cell.selected
                                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                                Layout.preferredHeight: Layout.preferredWidth
                                source: "checkmark"
                                isMask: true
                                color: cell.modelData.accent
                            }
                        }
                        Item { Layout.fillHeight: true }
                        // Four swatches: content area, button, accent, text
                        RowLayout {
                            spacing: Kirigami.Units.smallSpacing
                            Repeater {
                                model: [cell.modelData.view, cell.modelData.button, cell.modelData.accent, cell.modelData.text]
                                delegate: Rectangle {
                                    required property string modelData
                                    Layout.preferredWidth: Kirigami.Units.gridUnit * 1.3
                                    Layout.preferredHeight: Kirigami.Units.gridUnit * 1.3
                                    radius: width * 0.3
                                    color: modelData
                                    border.width: 1
                                    border.color: Qt.rgba(0.5, 0.5, 0.5, 0.35)
                                }
                            }
                        }
                    }
                    MouseArea {
                        id: tileArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.apply(cell.modelData)
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: grid.count === 0
                width: parent.width * 0.8
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                color: engine.fgDim
                text: page.all.length === 0 ? "No colour schemes found in color-schemes folders." : "No " + page.filter + " schemes installed."
            }
        }
    }
}
