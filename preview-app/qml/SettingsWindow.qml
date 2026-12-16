import QtQuick
import QtQuick.Window
import Ambrosia
import Preview

// Preview's Settings, from the Preview menu or ⌘,: the kit's window at
// macOS 27 Preview Settings' 500, its three tabs laid out as the Mac's by
// measure (Dark, 2026-11-28; a page's y is the Mac's less its 88 of bar
// and tabs): each row's name ends at 194 (General) or 152 and its control
// begins 9.5 after. Only what our Preview does is here, so the pages are
// shorter: no annotations' name, no scale for pictures, no page layouts,
// no logical page numbers, no 3D. Each control sets Prefs, which every
// window reads live.
PreferencesWindow {
    id: settings

    readonly property Appearance appearance: Appearance {}
    dark: App.dark
    forceActive: App.active
    wide: 500
    tabPill: false
    strip: dark ? "#2d2c2b" : "#ffffff"
    ground: dark ? "#242322" : "#ffffff"
    hairline: dark ? "#383735" : "#e8e8e8"
    title: tabs[current].title
    tabs: [
        { title: "General", glyph: "gear", page: general },
        { title: "Images", glyph: "pictures", page: images },
        { title: "PDF", glyph: "page", page: pdf },
    ]

    // A row's name, ending where the Mac's does, its middle at `mid`.
    component Name: Text {
        property real mid
        property real edge: 152
        x: edge - implicitWidth
        y: mid - height / 2
        color: settings.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    Component {
        id: general
        Item {
            implicitHeight: 66
            Name { text: "Window background:"; edge: 194; mid: 33 }
            // The color behind a picture or a PDF's pages: a click picks one.
            Rectangle {
                id: well
                x: 203
                y: 20
                width: 46
                height: 26
                radius: 13
                color: settings.dark ? "#3f3e3c" : "#e9e9e9"
                Accessible.role: Accessible.Button
                Accessible.name: "Window background"
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 3
                    radius: height / 2
                    color: Prefs.ground !== "" ? Prefs.ground : Look.ground
                    border.width: 1
                    border.color: settings.dark ? "#444444" : "#e3e3e3"
                }
                MouseArea {
                    anchors.fill: parent
                    // The Colors panel (the kit's): each color chosen
                    // there is the ground at once.
                    onClicked: Colors.show(Prefs.ground !== "" ? Prefs.ground : Look.ground, (color) => Prefs.ground = color.toString(), settings)
                }
            }
            Rectangle {
                x: 269
                y: 21
                width: 58
                height: 24
                radius: 6
                color: reset.pressed ? (settings.dark ? "#484746" : "#d8d8d8") : settings.dark ? "#383737" : "#efefef"
                Accessible.role: Accessible.Button
                Accessible.name: "Reset"
                Text {
                    anchors.centerIn: parent
                    text: "Reset"
                    color: settings.colors.label.primary
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: reset
                    anchors.fill: parent
                    onClicked: Prefs.ground = ""
                }
            }
        }
    }
    Component {
        id: images
        Item {
            implicitHeight: 74
            Name { text: "When opening files:"; mid: 28 }
            PrefRadio {
                x: 161.5
                y: 20
                dark: settings.dark
                front: settings.looksActive
                text: "Open groups of files in the same window"
                chosen: !Prefs.separate
                onPicked: Prefs.separate = false
            }
            PrefRadio {
                x: 161.5
                y: 38
                dark: settings.dark
                front: settings.looksActive
                text: "Open each file in its own window"
                chosen: Prefs.separate
                onPicked: Prefs.separate = true
            }
        }
    }
    Component {
        id: pdf
        Item {
            implicitHeight: 113
            Name { text: "Define 100% scale as:"; mid: 28 }
            PrefRadio {
                x: 161.5
                y: 20
                dark: settings.dark
                front: settings.looksActive
                text: "1 point equals 1 screen pixel"
                chosen: !Prefs.printout
                onPicked: Prefs.printout = false
            }
            PrefRadio {
                x: 161.5
                y: 38
                dark: settings.dark
                front: settings.looksActive
                text: "Size on screen equals size on printout"
                chosen: Prefs.printout
                onPicked: Prefs.printout = true
            }
            Name { text: "When opening PDFs:"; mid: 85 }
            PrefCheck {
                x: 161.5
                y: 77
                dark: settings.dark
                front: settings.looksActive
                text: "Start on the last viewed page"
                checked: Prefs.lastPage
                onToggled: Prefs.lastPage = !Prefs.lastPage
            }
        }
    }
}
