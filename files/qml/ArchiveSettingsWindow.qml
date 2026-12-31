import QtQuick
import Ambrosia
import Files

// Archive Utility Settings: manages the three real archive expansion
// preferences stored in ~/.config/ambrosia/files.conf (archiveExpandInto,
// archiveAfterExpand, archiveRevealExpanded). Unbacked macOS-only options
// are intentionally omitted.
PreferencesWindow {
    id: archiveSettings

    title: "Archive Utility Settings"
    width: 377
    tabs: [
        { title: "Archive Utility Settings", page: archivePage },
    ]

    component Line: Text {
        property real mid: 0
        property QtObject style: Theme.text.body
        y: mid - height / 2
        font.family: Theme.uiFont
        font.pixelSize: style.size
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(style.size, text)
        font.variableAxes: Theme.axesFor(style.size, archiveSettings.dark)
        color: archiveSettings.colors.label.primary
        textFormat: Text.PlainText
        renderType: Text.NativeRendering
    }

    component Pop: PrefPopup {
        dark: archiveSettings.dark
        color: archiveSettings.dark ? "#3b3937" : "#efefef"
    }

    Component {
        id: archivePage

        Item {
            implicitHeight: 176

            Line { x: 28; mid: 26; text: "Save expanded archives:" }
            Pop {
                x: 50
                y: 41
                width: 237.5
                items: [
                    { text: "Into Same Directory as Archive", value: "same" },
                    { text: "Into Downloads", value: "downloads" },
                    { text: "Into Desktop", value: "desktop" },
                ]
                current: Prefs.archiveExpandInto
                onChosen: (value) => Prefs.archiveExpandInto = value
            }

            Line { x: 28; mid: 84; text: "After expanding an archive:" }
            Pop {
                x: 50
                y: 99
                width: 237.5
                items: [
                    { text: "Leave Archive Alone", value: "leave" },
                    { text: "Move Archive to Trash", value: "trash" },
                    { text: "Delete Archive", value: "delete" },
                ]
                current: Prefs.archiveAfterExpand
                onChosen: (value) => Prefs.archiveAfterExpand = value
            }

            PrefCheck {
                x: 28
                y: 138
                box: 16
                gap: 6
                dark: archiveSettings.dark
                front: archiveSettings.looksActive
                text: "Reveal expanded items in Files"
                checked: Prefs.archiveRevealExpanded
                onToggled: Prefs.archiveRevealExpanded = !checked
            }
        }
    }
}
