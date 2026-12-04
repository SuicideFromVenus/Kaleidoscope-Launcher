import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Search results grouped by category (Applications, System Settings, Files...).
// The shell fills `model` and handles activation; the keyboard stays in the
// search field, which calls move(); the mouse hovers and clicks here.
Rectangle {
    id: list

    property var engine
    property real rad: 12
    property alias model: view.model
    property alias count: view.count
    property alias currentIndex: view.currentIndex
    property string emptyText: ""
    signal activated(int index)

    // Opaque on purpose: the results must fully cover the panel underneath,
    // including when the popup background is the translucent Plasma theme.
    radius: rad
    color: Qt.rgba(engine.baseCol.r, engine.baseCol.g, engine.baseCol.b, 1)
    border.width: 1
    border.color: engine.alpha(engine.fg, 0.08)

    function move(delta) {
        if (view.count === 0) return
        view.currentIndex = Math.max(0, Math.min(view.count - 1, view.currentIndex + delta))
    }

    ListView {
        id: view
        anchors.fill: parent
        clip: true
        currentIndex: 0
        keyNavigationEnabled: false
        highlightMoveDuration: 0
        boundsBehavior: Flickable.StopAtBounds
        QQC2.ScrollBar.vertical: QQC2.ScrollBar {}

        section.property: "category"
        section.criteria: ViewSection.FullString
        section.delegate: Item {
            required property string section
            width: view.width
            height: Kirigami.Units.gridUnit * 1.8
            Text {
                anchors.left: parent.left
                anchors.leftMargin: Kirigami.Units.largeSpacing
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Kirigami.Units.smallSpacing
                text: parent.section
                color: engine.fgDim
                font.pixelSize: Kirigami.Units.gridUnit * 0.75
                font.weight: Font.DemiBold
            }
        }

        delegate: Item {
            id: row
            required property int index
            required property string text
            required property string subtext
            required property string icon
            readonly property bool current: ListView.isCurrentItem
            width: view.width
            height: Kirigami.Units.gridUnit * 2.7

            Rectangle {
                anchors.fill: parent
                anchors.leftMargin: Kirigami.Units.smallSpacing
                anchors.rightMargin: Kirigami.Units.smallSpacing
                radius: list.rad * 0.7
                color: row.current ? engine.alpha(engine.colA, 0.24) : "transparent"
                border.width: row.current ? 1 : 0
                border.color: engine.alpha(engine.colA, 0.6)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Kirigami.Units.largeSpacing
                    anchors.rightMargin: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.largeSpacing
                    Kirigami.Icon {
                        Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                        Layout.preferredHeight: Layout.preferredWidth
                        source: row.icon
                        fallback: "system-run"
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        Text {
                            Layout.fillWidth: true
                            text: row.text
                            color: engine.fg
                            elide: Text.ElideRight
                            font.pixelSize: Kirigami.Units.gridUnit * 0.9
                        }
                        Text {
                            Layout.fillWidth: true
                            visible: text.length > 0
                            text: row.subtext
                            color: engine.fgDim
                            elide: Text.ElideRight
                            font.pixelSize: Kirigami.Units.gridUnit * 0.72
                        }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: view.currentIndex = row.index
                    onClicked: list.activated(row.index)
                }
            }
        }
    }

    Text {
        anchors.centerIn: parent
        visible: view.count === 0 && list.emptyText.length > 0
        text: list.emptyText
        color: engine.fgDim
        font.pixelSize: Kirigami.Units.gridUnit * 0.9
    }
}
