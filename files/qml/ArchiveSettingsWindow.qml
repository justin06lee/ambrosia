import QtQuick
import Ambrosia
import Files

// Archive Utility Settings: manages the three real archive expansion
// preferences stored in ~/.config/ambrosia/files.conf (archiveExpandInto,
// archiveAfterExpand, archiveRevealExpanded). Unbacked macOS-only options
// are intentionally omitted.
PreferencesWindow {
    id: archiveSettings

    title: qsTr("Archive Utility Settings")
    width: 377
    tabs: [
        { title: qsTr("Archive Utility Settings"), page: archivePage },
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

            Line { anchors.left: parent.left; anchors.leftMargin: 28; mid: 26; text: qsTr("Save expanded archives:") }
            Pop {
                anchors.left: parent.left
                anchors.leftMargin: 50
                y: 41
                width: 237.5
                items: [
                    { text: qsTr("Into Same Directory as Archive"), value: "same" },
                    { text: qsTr("Into Downloads"), value: "downloads" },
                    { text: qsTr("Into Desktop"), value: "desktop" },
                ]
                current: Prefs.archiveExpandInto
                onChosen: (value) => Prefs.archiveExpandInto = value
            }

            Line { anchors.left: parent.left; anchors.leftMargin: 28; mid: 84; text: qsTr("After expanding an archive:") }
            Pop {
                anchors.left: parent.left
                anchors.leftMargin: 50
                y: 99
                width: 237.5
                items: [
                    { text: qsTr("Leave Archive Alone"), value: "leave" },
                    { text: qsTr("Move Archive to Trash"), value: "trash" },
                    { text: qsTr("Delete Archive"), value: "delete" },
                ]
                current: Prefs.archiveAfterExpand
                onChosen: (value) => Prefs.archiveAfterExpand = value
            }

            PrefCheck {
                anchors.left: parent.left
                anchors.leftMargin: 28
                y: 138
                box: 16
                gap: 6
                dark: archiveSettings.dark
                front: archiveSettings.looksActive
                text: qsTr("Reveal expanded items in Files")
                checked: Prefs.archiveRevealExpanded
                onToggled: Prefs.archiveRevealExpanded = !checked
            }
        }
    }
}
