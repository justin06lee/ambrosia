import QtQuick
import Ambrosia

// Preview Inspector Annotations with Note Editor pane, pixel-matched to macOS 27.3
// Preview's PVInspectorAnnotationsWithNoteEditor.nib (320×410 pt).
Rectangle {
    id: root

    implicitWidth: 320
    implicitHeight: 410
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var annotations: []
    property string noteText: ""
    onNoteTextChanged: if (noteEdit.text !== noteText) noteEdit.text = noteText
    property string placeholderText: "Click to add note"

    readonly property color borderColor: dark ? "#414040" : "#eaeaea"
    readonly property color hdrRule: dark ? "#3e3d3d" : "#e5e5e5"
    readonly property color colDiv: dark ? "#414040" : "#eaeaea"
    readonly property color hdrInk: dark ? "#e5e5e5" : "#262626"
    readonly property color bodyInk: dark ? "#fbfbfb" : "#050505"
    readonly property color mutedInk: dark ? "#8e8d8d" : "#8b8b8b"

    // Top annotations table
    Rectangle {
        x: 0; y: 0; width: root.width; height: 301
        color: root.color
        border.width: 1
        border.color: root.borderColor

        Item {
            x: 1; y: 1; width: parent.width - 2; height: 27

            Text { x: 20; y: 0.5; width: 36; height: 27; text: "Page"; color: root.hdrInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 57; y: 6; width: 1; height: 16; color: root.colDiv }

            Text { x: 63; y: 0.5; width: 78; height: 27; text: "Type"; color: root.hdrInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 142; y: 6; width: 1; height: 16; color: root.colDiv }

            Text { x: 148; y: 0.5; width: 74; height: 27; text: "Author"; color: root.hdrInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 223; y: 6; width: 1; height: 16; color: root.colDiv }

            Text { x: 229; y: 0.5; width: 78; height: 27; text: "Date"; color: root.hdrInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 308; y: 6; width: 1; height: 16; color: root.colDiv }
        }

        Rectangle { x: 1; y: 28; width: parent.width - 2; height: 1; color: root.hdrRule }

        ListView {
            x: 1; y: 29; width: parent.width - 2; height: parent.height - 30
            clip: true
            model: root.annotations
            delegate: Item {
                width: ListView.view.width; height: 20
                Text { x: 20; width: 36; height: 20; text: modelData.page || ""; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
                Text { x: 63; width: 78; height: 20; text: modelData.type || ""; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }
                Text { x: 148; width: 74; height: 20; text: modelData.author || ""; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }
                Text { x: 229; width: 78; height: 20; text: modelData.date || ""; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }
            }
        }
    }

    // Bottom note editor box
    Rectangle {
        x: 0; y: 309; width: root.width; height: 81
        color: root.color
        border.width: 1
        border.color: root.borderColor

        Text {
            visible: root.noteText.length === 0
            x: 0; y: 33; width: parent.width; height: 16
            text: root.placeholderText
            color: root.mutedInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        TextEdit {
            id: noteEdit
            anchors.fill: parent
            anchors.margins: 8
            text: root.noteText
            onTextChanged: root.noteText = text
            color: root.bodyInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.variableAxes: ({ opsz: 12 })
            renderType: Text.NativeRendering
            wrapMode: TextEdit.Wrap
        }
    }
}
