import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property string cfg_startTab
    property string cfg_wallpaperFolder
    property bool cfg_wallpaperSubfolders
    property string cfg_lastDarkScheme
    property string cfg_lastLightScheme

    FolderDialog {
        id: picker
        title: "Choose your wallpaper folder"
        onAccepted: {
            var p = selectedFolder.toString().replace(/^file:\/\//, "")
            try { p = decodeURIComponent(p) } catch (e) {}
            page.cfg_wallpaperFolder = p
        }
    }

    Kirigami.FormLayout {
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Popup" }
        CfgCombo {
            Kirigami.FormData.label: "Open on:"
            model: [
                { text: "Home", value: "home" },
                { text: "Themes", value: "themes" },
                { text: "Wallpaper", value: "wallpaper" },
                { text: "Controls", value: "controls" },
                { text: "Audio", value: "audio" },
                { text: "Media", value: "media" },
                { text: "Settings", value: "settings" },
                { text: "Session", value: "session" }
            ]
            value: page.cfg_startTab
            onPicked: v => page.cfg_startTab = v
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Wallpaper" }
        RowLayout {
            Kirigami.FormData.label: "Folder:"
            QQC2.TextField {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 18
                placeholderText: "~/Pictures/Wallpapers"
                text: page.cfg_wallpaperFolder
                onEditingFinished: page.cfg_wallpaperFolder = text
            }
            QQC2.Button { text: "Browse…"; icon.name: "document-open-folder"; onClicked: picker.open() }
        }
        QQC2.CheckBox {
            text: "Include sub-folders (two levels deep)"
            checked: page.cfg_wallpaperSubfolders
            onToggled: page.cfg_wallpaperSubfolders = checked
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: "Only images directly in this folder appear in the Wallpaper tab, unless sub-folders are included. Leave empty to use ~/Pictures/Wallpapers, or ~/Pictures if that doesn't exist."
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Light / dark switch" }
        QQC2.TextField {
            Kirigami.FormData.label: "Dark scheme:"
            text: page.cfg_lastDarkScheme
            onEditingFinished: page.cfg_lastDarkScheme = text
        }
        QQC2.TextField {
            Kirigami.FormData.label: "Light scheme:"
            text: page.cfg_lastLightScheme
            onEditingFinished: page.cfg_lastLightScheme = text
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: "The Themes tab's “Switch to light / dark” button swaps between these two. They update automatically whenever you pick a scheme, so you rarely need to edit them. Use the scheme's file name, such as BreezeDark."
        }
    }
}
