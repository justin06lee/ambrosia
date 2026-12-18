// macOS 26 Keychain Access secure note preview header (NotePreview-view-829x140).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 829
    implicitHeight: 140

    property bool isDark: Theme.dark
    property string noteName: ""
    property string noteKind: ""
    property string modifiedDate: ""

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 90
        y: 10
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 136
        y: 10
        text: root.noteName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 90
        y: 28.5
        text: "Kind:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        renderType: Text.QtRendering
    }

    Text {
        x: 124
        y: 28.5
        text: root.noteKind
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        renderType: Text.QtRendering
    }

    Text {
        x: 89.5
        y: 44.5
        text: "Modified:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        renderType: Text.QtRendering
    }

    Text {
        x: 146
        y: 44.5
        text: root.modifiedDate
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        renderType: Text.QtRendering
    }
}
