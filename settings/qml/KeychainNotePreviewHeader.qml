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
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 90
        y: 10
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 136
        y: 10
        text: root.noteName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 90
        y: 28.5
        text: "Kind:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#d5d5d5" : "#424242"
        renderType: Text.NativeRendering
    }

    Text {
        x: 124
        y: 28.5
        text: root.noteKind
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#d5d5d5" : "#424242"
        renderType: Text.NativeRendering
    }

    Text {
        x: 89.5
        y: 44.5
        text: "Modified:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#d5d5d5" : "#424242"
        renderType: Text.NativeRendering
    }

    Text {
        x: 146
        y: 44.5
        text: root.modifiedDate
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#d5d5d5" : "#424242"
        renderType: Text.NativeRendering
    }
}
