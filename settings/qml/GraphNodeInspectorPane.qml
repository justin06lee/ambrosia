import QtQuick
import Ambrosia

// Graph node inspector pane (macOS 27.3 GFNodeActorInspectorViews, 300x400).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleValue: ""
    property string notesValue: ""
    property string nodeName: root.matchNib ? "<Name>" : "Node Name"
    property string nodeDescription: root.matchNib ? "<Description>" : "Configure properties for the selected node."

    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color fieldBg: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#383636" : "#d9d9d9"
    readonly property color ruleColor: root.dark ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 23
        text: "Title:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
    }

    Rectangle {
        x: 53
        y: 19
        width: 205
        height: 22
        radius: 5
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.titleValue
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            onTextChanged: root.titleValue = text
        }
    }

    Text {
        x: 20
        y: 48
        text: "Notes:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
    }

    Rectangle {
        x: 61
        y: 47
        width: 220
        height: 102
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextEdit {
            anchors.fill: parent
            anchors.margins: 6
            wrapMode: TextEdit.Wrap
            text: root.notesValue
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            onTextChanged: root.notesValue = text
        }
    }

    Rectangle {
        x: 20
        y: 155.5
        width: 260
        height: 1
        color: root.ruleColor
    }

    Text {
        x: 20
        y: 165
        width: 260
        text: root.nodeName
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
    }

    Text {
        x: 20
        y: 193
        width: 260
        wrapMode: Text.WordWrap
        text: root.nodeDescription
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }
}
