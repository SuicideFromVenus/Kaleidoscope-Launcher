import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.kirigami as Kirigami
import org.kaleidoscope.audio

// Now playing, from whichever MPRIS player is active. Hidden when nothing is.
Rectangle {
    id: card

    property var engine
    property real rad: 12
    property bool active: false

    readonly property bool shown: media.available
    visible: shown
    implicitHeight: shown ? Kirigami.Units.gridUnit * 5.2 : 0
    radius: rad
    color: engine.alpha(engine.fg, 0.06)

    MediaSource {
        id: media
        running: card.active
    }

    function fmt(s) {
        s = Math.max(0, Math.floor(s))
        var m = Math.floor(s / 60), r = s % 60
        return m + ":" + (r < 10 ? "0" : "") + r
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.largeSpacing

        // Album art, rounded; a note icon when the player gives none.
        Item {
            Layout.preferredWidth: Kirigami.Units.gridUnit * 3.6
            Layout.preferredHeight: Layout.preferredWidth
            Rectangle {
                id: artMask
                anchors.fill: parent
                radius: Math.max(6, card.rad * 0.6)
                layer.enabled: true
                visible: false
            }
            Image {
                id: art
                anchors.fill: parent
                visible: false
                source: media.artUrl
                sourceSize.width: 160
                sourceSize.height: 160
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                layer.enabled: true
            }
            MultiEffect {
                anchors.fill: parent
                visible: art.status === Image.Ready
                source: art
                maskEnabled: true
                maskSource: artMask
            }
            Rectangle {
                anchors.fill: parent
                visible: art.status !== Image.Ready
                radius: artMask.radius
                color: engine.alpha(engine.colA, 0.2)
                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: Kirigami.Units.iconSizes.medium
                    height: width
                    source: "folder-music"
                    fallback: "audio-x-generic"
                    isMask: true
                    color: engine.fg
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            Text {
                Layout.fillWidth: true
                text: media.title.length > 0 ? media.title : media.player
                color: engine.fg
                elide: Text.ElideRight
                font.pixelSize: Kirigami.Units.gridUnit * 0.9
                font.weight: Font.DemiBold
            }
            Text {
                Layout.fillWidth: true
                visible: text.length > 0
                text: media.artist.length > 0 ? media.artist : media.album
                color: engine.fgDim
                elide: Text.ElideRight
                font.pixelSize: Kirigami.Units.gridUnit * 0.75
            }
            RowLayout {
                spacing: Kirigami.Units.smallSpacing
                Repeater {
                    model: [
                        { icon: "media-skip-backward", act: 0, ok: media.canPrevious },
                        { icon: media.playing ? "media-playback-pause" : "media-playback-start", act: 1, ok: true },
                        { icon: "media-skip-forward", act: 2, ok: media.canNext }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 1.9
                        Layout.preferredHeight: Layout.preferredWidth
                        radius: width / 2
                        opacity: modelData.ok ? 1 : 0.35
                        color: btnArea.containsMouse && modelData.ok ? engine.alpha(engine.fg, 0.16) : engine.alpha(engine.fg, 0.08)
                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: Kirigami.Units.iconSizes.small
                            height: width
                            source: modelData.icon
                            isMask: true
                            color: engine.fg
                        }
                        MouseArea {
                            id: btnArea
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: modelData.ok
                            cursorShape: Qt.PointingHandCursor
                            onClicked: modelData.act === 0 ? media.previous() : (modelData.act === 1 ? media.playPause() : media.next())
                        }
                    }
                }
                Item { Layout.fillWidth: true }
                Text {
                    visible: media.length > 0
                    text: card.fmt(media.position) + " / " + card.fmt(media.length)
                    color: engine.fgDim
                    font.pixelSize: Kirigami.Units.gridUnit * 0.65
                }
            }
            // Thin progress line
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 3
                radius: 2
                visible: media.length > 0
                color: engine.track
                Rectangle {
                    width: parent.width * Math.min(1, media.position / Math.max(1, media.length))
                    height: parent.height
                    radius: 2
                    color: engine.colA
                }
            }
        }
    }
}
