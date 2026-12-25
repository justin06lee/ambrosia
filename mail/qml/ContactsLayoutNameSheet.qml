import QtQuick
import Ambrosia

// Contacts.app Save Layout Name sheet (ABLayoutName, 370x112).
// Pixel-matched against macOS 27.3 Contacts.app (ABLayoutName.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 370
    implicitHeight: 112
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string layoutName: ""

    signal cancelled()
    signal accepted(string name)

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"
    readonly property color disBtnFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disBtnText: dark ? "#6d6d6d" : "#c3c3c3"

    Text {
        x: 18.5
        y: 21.5
        width: 85.5
        horizontalAlignment: Text.AlignRight
        text: "Layout Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }

    // NSTextField bezel draws 1pt outside AppKit frame (111, 17, 239x24)
    Rectangle {
        x: 110
        y: 16
        width: 241
        height: 26
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.layoutName
            onTextEdited: root.layoutName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.labelText
            clip: true
        }
    }

    Rectangle {
        x: 198
        y: 69
        width: 70
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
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
        x: 280
        y: 69
        width: 70
        height: 24
        radius: 7
        color: root.layoutName.length > 0 ? root.btnFill : root.disBtnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.layoutName.length > 0 ? root.btnText : root.disBtnText
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.layoutName.length > 0
            onClicked: root.accepted(root.layoutName)
        }
    }
}
