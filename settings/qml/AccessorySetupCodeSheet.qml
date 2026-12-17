import QtQuick
import Ambrosia

// Accessory Setup Code entry sheet (SetupCodeWindowController, 413x189).
// Pixel-matched against macOS 26 AirPort Utility.app (SetupCodeWindowController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 413
    implicitHeight: 189
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string part1: ""
    property string part2: ""
    property string part3: ""

    signal cancelled()
    signal accepted(string code)

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Text {
        x: 18
        y: 20
        width: 377
        text: "Enter the accessory setup code."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // 3 large setup code fields (1pt outer bezel around 73/178.5/268, y=64, h=41)
    Rectangle {
        x: 72
        y: 63
        width: 74
        height: 43
        radius: 6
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
        color: root.labelText
    }

    Rectangle {
        x: 177.5
        y: 63
        width: 58
        height: 43
        radius: 6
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
        color: root.labelText
    }

    Rectangle {
        x: 267
        y: 63
        width: 74
        height: 43
        radius: 6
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
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.accepted(root.part1 + "-" + root.part2 + "-" + root.part3) }
    }
}
