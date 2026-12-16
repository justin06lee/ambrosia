import QtQuick
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import Photos

// Photos' Settings, from the Photos menu or ⌘,: the kit's window with its
// one page, General, laid out as a Mac's Photos' General page begins
// (read from its file: the label ending 187.5 across in a page 580 wide,
// the path from 193.5, the line under it 11, the buttons 24 tall under
// that). Only what our Photos does is here: the folder whose pictures are
// the library.
PreferencesWindow {
    id: settings

    dark: App.dark
    forceActive: App.active
    wide: 580
    strip: dark ? "#2d2d2c" : "#ffffff"
    ground: dark ? "#242323" : "#ffffff"
    hairline: dark ? "#383737" : "#e8e8e8"
    title: "Photos Settings"
    tabs: [{ title: "General", glyph: "gear", page: general }]

    Platform.FolderDialog {
        id: chooser
        title: "Choose Library"
        acceptLabel: "Choose"
        onAccepted: {
            const path = decodeURIComponent(String(folder).replace(/^file:\/\//, ""));
            Prefs.library = path;
            Library.setRoot(path);
        }
    }

    Component {
        id: general
        Item {
            implicitHeight: 132
            Text {
                x: 187.5 - implicitWidth
                y: 42 - height / 2
                text: "Library Location:"
                color: settings.colors.label.primary
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            Text {
                x: 193.5
                y: 42 - height / 2
                width: 360
                elide: Text.ElideMiddle
                text: Library.root
                color: settings.colors.label.primary
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            Text {
                x: 193.5
                y: 56
                width: 360
                text: "The pictures in this folder, and in the folders inside it."
                color: settings.colors.label.secondary
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
            }
            Row {
                x: 193.5
                y: 80
                spacing: 8
                PushButton { text: "Show in Files"; onClicked: App.reveal(Library.root) }
                PushButton { text: "Choose…"; onClicked: chooser.open() }
            }
        }
    }
}
