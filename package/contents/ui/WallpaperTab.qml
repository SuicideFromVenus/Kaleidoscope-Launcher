import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import "Focus.js" as Focus
import org.kaleidoscope.audio

// A grid of the images in your wallpaper folder. Click one to set it as the
// desktop wallpaper (through Plasma's plasma-apply-wallpaperimage).
TabPage {
    id: page

    property string status: ""
    property bool statusIsError: false

    FolderSource {
        id: folder
        folder: page.cfg.wallpaperFolder
        recursive: page.cfg.wallpaperSubfolders
    }
    WallpaperSource {
        id: current
        running: page.active
    }
    Cmd { id: cmd }

    function samePath(a, b) {
        try { return decodeURIComponent(a) === decodeURIComponent(b) } catch (e) { return a === b }
    }

    function apply(img) {
        status = ""
        cmd.exec("plasma-apply-wallpaperimage", [img.path], function (code, out, err) {
            statusIsError = code !== 0
            if (code === 0) status = "Wallpaper set"
            else if (code === -2) status = "plasma-apply-wallpaperimage isn't installed."
            else status = (err || out || "").trim().split("\n")[0] || "That didn't work."
        })
    }

    // Reload whenever the tab is opened, so new files show up.
    onActiveChanged: if (active) folder.refresh()

    ColumnLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.largeSpacing

        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                Text {
                    text: "Wallpaper"
                    color: engine.fg
                    font.pixelSize: Kirigami.Units.gridUnit * 1.1
                    font.weight: Font.DemiBold
                }
                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideMiddle
                    text: folder.effectiveFolder + "  ·  " + folder.images.length + (folder.images.length === 1 ? " image" : " images")
                    color: engine.fgDim
                    font.pixelSize: Kirigami.Units.gridUnit * 0.75
                }
            }
            Text {
                Layout.maximumWidth: Kirigami.Units.gridUnit * 12
                elide: Text.ElideRight
                text: page.status
                color: page.statusIsError ? engine.critCol : engine.fgDim
                font.pixelSize: Kirigami.Units.gridUnit * 0.75
            }
            Chip { engine: page.engine; text: "Reload"; onClicked: folder.refresh() }
            Chip { engine: page.engine; text: "Change folder"; onClicked: page.configureRequested() }
        }

        GridView {
            id: grid
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            // Thumbnails load only while the tab is open.
            model: page.active ? folder.images : []
            readonly property int columns: Math.max(2, Math.floor(width / (Kirigami.Units.gridUnit * 11)))
            cellWidth: Math.floor(width / columns)
            cellHeight: Math.round(cellWidth * 0.62)
            boundsBehavior: Flickable.StopAtBounds
            cacheBuffer: 0
            QQC2.ScrollBar.vertical: QQC2.ScrollBar {}

            delegate: Item {
                id: cell
                required property var modelData
                readonly property bool isCurrent: current.available && page.samePath(modelData.url, current.source)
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

                Item {
                    id: thumb
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.smallSpacing
                    scale: area.containsMouse ? 1.025 : 1
                    Behavior on scale { NumberAnimation { duration: 100 } }

                    Rectangle {
                        id: mask
                        anchors.fill: parent
                        radius: page.rad
                        visible: false
                        layer.enabled: true
                    }
                    Image {
                        id: img
                        anchors.fill: parent
                        visible: false
                        source: cell.modelData.url
                        sourceSize.width: 360
                        sourceSize.height: 240
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: false
                        layer.enabled: true
                    }
                    Rectangle {
                        anchors.fill: parent
                        radius: page.rad
                        color: engine.alpha(engine.fg, 0.08)
                        visible: img.status !== Image.Ready
                    }
                    MultiEffect {
                        anchors.fill: parent
                        source: img
                        visible: img.status === Image.Ready
                        maskEnabled: true
                        maskSource: mask
                    }
                    // Selection ring
                    Rectangle {
                        anchors.fill: parent
                        radius: page.rad
                        color: "transparent"
                        border.width: cell.isCurrent ? 3 : 0
                        border.color: engine.colA
                    }
                    // Name on hover
                    Rectangle {
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                        height: Kirigami.Units.gridUnit * 1.6
                        visible: area.containsMouse
                        radius: page.rad
                        color: Qt.rgba(0, 0, 0, 0.55)
                        Text {
                            anchors.fill: parent
                            anchors.leftMargin: Kirigami.Units.largeSpacing
                            anchors.rightMargin: Kirigami.Units.largeSpacing
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                            text: cell.modelData.name
                            color: "#ffffff"
                            font.pixelSize: Kirigami.Units.gridUnit * 0.7
                        }
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.apply(cell.modelData)
                    }
                }
            }

            ColumnLayout {
                anchors.centerIn: parent
                width: parent.width * 0.7
                visible: folder.images.length === 0
                spacing: Kirigami.Units.largeSpacing
                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    color: engine.fgDim
                    text: "No images in " + folder.effectiveFolder + ". Pick the folder where you keep wallpapers."
                }
                Chip {
                    Layout.alignment: Qt.AlignHCenter
                    engine: page.engine
                    text: "Choose folder"
                    checked: true
                    onClicked: page.configureRequested()
                }
            }
        }
    }
}
