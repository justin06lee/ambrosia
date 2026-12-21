// QuartzSphereSubdivisionsPane.qml — macOS 27.3 Quartz Sphere Subdivisions inspector pane
// Nib: QuartzComposer.framework/QCSphereUI-view-300x400 (300x400)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: root.dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string slices: ""
    property string stacks: ""

    readonly property color labelInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color boxFill: root.dark ? "#2b2929" : "#f7f7f7"
    readonly property color fieldFill: root.dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#383636" : "#d9d9d9"

    Text {
        x: 17; y: 23; width: 104; height: 14
        text: "Number of Slices:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 127; y: 19; width: 32; height: 21; radius: 5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            x: 5; y: 0; width: parent.width - 10; height: parent.height
            text: root.slices
            onTextChanged: root.slices = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    Text {
        x: 17; y: 48; width: 104; height: 14
        text: "Number of Stacks:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 127; y: 44; width: 32; height: 21; radius: 5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            x: 5; y: 0; width: parent.width - 10; height: parent.height
            text: root.stacks
            onTextChanged: root.stacks = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    Rectangle {
        x: 17; y: 80; width: 266; height: 66; radius: 10
        color: root.boxFill

        Text {
            x: 31 - 17; y: 97 - 80; width: 232; height: 34
            text: "High values for sphere subdivisions might affect performances."
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelInk
            wrapMode: Text.WordWrap
            verticalAlignment: Text.AlignTop
        }
    }
}
