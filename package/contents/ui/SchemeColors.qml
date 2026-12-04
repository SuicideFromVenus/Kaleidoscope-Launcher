import QtQuick
import org.kde.kirigami as Kirigami

// The active Plasma colour scheme, read directly and live.
//
// This item pins itself to the "Window" colour set and refuses to inherit, so
// the values are the same wherever the widget happens to be drawn (panel,
// popup, desktop). Without this, a colour read inside a panel can differ from
// one read inside the popup, because panels may use a different colour set.
// Every property re-evaluates by itself when the scheme or accent changes.
Item {
    width: 0
    height: 0

    Kirigami.Theme.colorSet: Kirigami.Theme.Window
    Kirigami.Theme.inherit: false

    readonly property color window: Kirigami.Theme.backgroundColor
    readonly property color text: Kirigami.Theme.textColor
    readonly property color accent: Kirigami.Theme.highlightColor
    readonly property color accentText: Kirigami.Theme.highlightedTextColor
    readonly property color link: Kirigami.Theme.linkColor
    readonly property color visited: Kirigami.Theme.visitedLinkColor
    readonly property color positive: Kirigami.Theme.positiveTextColor
    readonly property color neutral: Kirigami.Theme.neutralTextColor
    readonly property color negative: Kirigami.Theme.negativeTextColor
    readonly property color disabled: Kirigami.Theme.disabledTextColor
}
