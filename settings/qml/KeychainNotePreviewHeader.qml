// macOS 27.3 Golden Gate Keychain Access secure note preview header (NotePreview-view-829x140).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 829
    implicitHeight: 140

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string noteName: ""
    property string noteKind: ""
    property string modifiedDate: ""

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 90
        y: 10
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.dark ? "#e5e5e5" : "#242424"
        renderType: Text.QtRendering
    }

    Text {
        x: 136
        y: 10
        text: root.noteName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.dark ? "#e5e5e5" : "#242424"
        renderType: Text.QtRendering
    }

    Text {
        x: 90
        y: 28.5
        text: "Kind:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dark ? "#d5d5d5" : "#424242"
        renderType: Text.QtRendering
    }

    Text {
        x: 124
        y: 28.5
        text: root.noteKind
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        color: root.dark ? "#d5d5d5" : "#424242"
        renderType: Text.QtRendering
    }

    Text {
        x: 89.5
        y: 44.5
        text: "Modified:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dark ? "#d5d5d5" : "#424242"
        renderType: Text.QtRendering
    }

    Text {
        x: 146
        y: 44.5
        text: root.modifiedDate
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        color: root.dark ? "#d5d5d5" : "#424242"
        renderType: Text.QtRendering
    }
}
