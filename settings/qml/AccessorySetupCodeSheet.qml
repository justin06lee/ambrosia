import QtQuick
import Ambrosia

// Accessory Setup Code entry sheet (SetupCodeWindowController, 413x189).
// Pixel-matched against macOS 27.3 AirPort Utility.app (SetupCodeWindowController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 413
    implicitHeight: 189
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string part1: ""
    property string part2: ""
    property string part3: ""

    signal cancelled()
    signal accepted(string code)

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 18
        y: 20
        width: 377
        text: "Enter the accessory setup code."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }

    // 3 large setup code fields (1pt outer bezel around 73/178.5/268, y=64, h=41)
    Rectangle {
        x: 72
        y: 63
        width: 74
        height: 43
        radius: 7.5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            maximumLength: 3
            text: root.part1
            onTextEdited: root.part1 = text
            font.family: Theme.uiFont
            font.pixelSize: 28
            font.variableAxes: ({ "opsz": 28 })
            renderType: Text.NativeRendering
            color: root.labelText
            clip: true
        }
    }

    Text {
        x: 151
        y: 68
        width: 21.5
        height: 33
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: "-"
        font.family: Theme.uiFont
        font.pixelSize: 28
        font.variableAxes: ({ "opsz": 28 })
        renderType: Text.NativeRendering
        color: root.labelText
    }

    Rectangle {
        x: 177.5
        y: 63
        width: 58
        height: 43
        radius: 7.5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            maximumLength: 2
            text: root.part2
            onTextEdited: root.part2 = text
            font.family: Theme.uiFont
            font.pixelSize: 28
            font.variableAxes: ({ "opsz": 28 })
            renderType: Text.NativeRendering
            color: root.labelText
            clip: true
        }
    }

    Text {
        x: 240.5
        y: 68
        width: 21.5
        height: 33
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: "-"
        font.family: Theme.uiFont
        font.pixelSize: 28
        font.variableAxes: ({ "opsz": 28 })
        renderType: Text.NativeRendering
        color: root.labelText
    }

    Rectangle {
        x: 267
        y: 63
        width: 74
        height: 43
        radius: 7.5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            maximumLength: 3
            text: root.part3
            onTextEdited: root.part3 = text
            font.family: Theme.uiFont
            font.pixelSize: 28
            font.variableAxes: ({ "opsz": 28 })
            renderType: Text.NativeRendering
            color: root.labelText
            clip: true
        }
    }

    Rectangle {
        x: 249
        y: 145
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 327
        y: 145
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.accepted(root.part1 + "-" + root.part2 + "-" + root.part3) }
    }
}
