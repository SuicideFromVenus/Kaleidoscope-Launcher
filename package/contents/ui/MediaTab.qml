import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.kirigami as Kirigami
import org.kaleidoscope.audio

// Full now-playing view for whichever MPRIS player is active (Spotify,
// Firefox, VLC, mpv, Elisa...): large artwork, title, artist, album,
// progress and transport controls.
TabPage {
    id: page

    MediaSource {
        id: media
        running: page.active
    }

    function fmt(s) {
        s = Math.max(0, Math.floor(s))
        var m = Math.floor(s / 60), r = s % 60
        return m + ":" + (r < 10 ? "0" : "") + r
    }

    // Nothing playing
    ColumnLayout {
        anchors.centerIn: parent
        width: parent.width * 0.7
        visible: !media.available
        spacing: Kirigami.Units.largeSpacing
        Kirigami.Icon {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: Kirigami.Units.iconSizes.huge
            Layout.preferredHeight: Layout.preferredWidth
            source: "folder-music"
            fallback: "audio-x-generic"
            isMask: true
            color: engine.fgDim
        }
        Text {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            color: engine.fgDim
            font.pixelSize: Kirigami.Units.gridUnit * 0.9
            text: "Nothing is playing. Start a player (Spotify, Firefox, VLC, mpv…) and it will show up here."
        }
    }

    // Player
    RowLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.largeSpacing * 2
        visible: media.available

        // Artwork
        Item {
            id: artBox
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: Math.min(page.height * 0.8, page.width * 0.42)
            Layout.preferredHeight: Layout.preferredWidth

            Rectangle {
                id: artMask
                anchors.fill: parent
                radius: page.rad
                layer.enabled: true
                visible: false
            }
            Image {
                id: art
                anchors.fill: parent
                visible: false
                source: media.artUrl
                sourceSize.width: 640
                sourceSize.height: 640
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
                radius: page.rad
                color: engine.alpha(engine.colA, 0.2)
                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: parent.width * 0.35
                    height: width
                    source: "folder-music"
                    fallback: "audio-x-generic"
                    isMask: true
                    color: engine.fg
                }
            }
        }

        // Details and controls
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: Kirigami.Units.smallSpacing

            Text {
                Layout.fillWidth: true
                text: media.player
                color: engine.fgDim
                elide: Text.ElideRight
                font.pixelSize: Kirigami.Units.gridUnit * 0.75
            }
            Text {
                Layout.fillWidth: true
                text: media.title.length > 0 ? media.title : media.player
                color: engine.fg
                wrapMode: Text.WordWrap
                maximumLineCount: 3
                elide: Text.ElideRight
                font.pixelSize: Kirigami.Units.gridUnit * 1.5
                font.weight: Font.DemiBold
            }
            Text {
                Layout.fillWidth: true
                visible: text.length > 0
                text: media.artist
                color: engine.fg
                elide: Text.ElideRight
                font.pixelSize: Kirigami.Units.gridUnit * 1.0
            }
            Text {
                Layout.fillWidth: true
                visible: text.length > 0
                text: media.album
                color: engine.fgDim
                elide: Text.ElideRight
                font.pixelSize: Kirigami.Units.gridUnit * 0.8
            }

            Item { Layout.preferredHeight: Kirigami.Units.largeSpacing }

            // Progress (read-only)
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 5
                radius: 3
                visible: media.length > 0
                color: engine.track
                Rectangle {
                    width: parent.width * Math.min(1, media.position / Math.max(1, media.length))
                    height: parent.height
                    radius: 3
                    color: engine.colA
                }
            }
            RowLayout {
                Layout.fillWidth: true
                visible: media.length > 0
                Text {
                    text: page.fmt(media.position)
                    color: engine.fgDim
                    font.pixelSize: Kirigami.Units.gridUnit * 0.7
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: page.fmt(media.length)
                    color: engine.fgDim
                    font.pixelSize: Kirigami.Units.gridUnit * 0.7
                }
            }

            // Transport
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: Kirigami.Units.largeSpacing
                spacing: Kirigami.Units.largeSpacing

                Repeater {
                    model: [
                        { icon: "media-skip-backward", act: 0, ok: media.canPrevious, big: false },
                        { icon: media.playing ? "media-playback-pause" : "media-playback-start", act: 1, ok: true, big: true },
                        { icon: "media-skip-forward", act: 2, ok: media.canNext, big: false }
                    ]
                    delegate: Rectangle {
                        id: btn
                        required property var modelData
                        function fire() {
                            if (!modelData.ok) return
                            if (modelData.act === 0) media.previous()
                            else if (modelData.act === 1) media.playPause()
                            else media.next()
                        }
                        Layout.preferredWidth: Kirigami.Units.gridUnit * (modelData.big ? 3.6 : 2.8)
                        Layout.preferredHeight: Layout.preferredWidth
                        radius: width / 2
                        opacity: modelData.ok ? 1 : 0.35
                        color: modelData.big ? engine.colA
                             : (btnArea.containsMouse && modelData.ok ? engine.alpha(engine.fg, 0.18) : engine.alpha(engine.fg, 0.09))

                        activeFocusOnTab: modelData.ok
                        Keys.onReturnPressed: fire()
                        Keys.onEnterPressed: fire()
                        Keys.onSpacePressed: fire()

                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: Kirigami.Units.iconSizes.smallMedium * (modelData.big ? 1.2 : 1)
                            height: width
                            source: modelData.icon
                            isMask: true
                            color: modelData.big ? page.onAccent : engine.fg
                        }
                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: "transparent"
                            border.width: 2
                            border.color: engine.fg
                            visible: btn.activeFocus
                        }
                        MouseArea {
                            id: btnArea
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: modelData.ok
                            cursorShape: Qt.PointingHandCursor
                            onClicked: btn.fire()
                        }
                    }
                }
            }
        }
    }
}
