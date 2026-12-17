import QtQuick
import Ambrosia

// Contacts.app Save Layout Name sheet (ABLayoutName, 370x112).
// Pixel-matched against macOS 26 Contacts.app (ABLayoutName.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 370
    implicitHeight: 112
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string layoutName: ""

    signal cancelled()
    signal accepted(string name)

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"
    readonly property color disBtnFill: dark ? "#262626" : "#ececec"
    readonly property color disBtnText: dark ? "#5c5c5c" : "#afafaf"

    Text {
        x: 18.5
        y: 21
        width: 87.5
        horizontalAlignment: Text.AlignRight
        text: "Layout Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // NSTextField bezel draws 1pt outside AppKit frame (111, 17, 239x24)
    Rectangle {
        x: 110
        y: 16
        width: 241
        height: 26
        radius: 6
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
            color: root.labelText
            clip: true
        }
    }

    Rectangle {
        x: 198
        y: 69
        width: 70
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
        x: 280
        y: 69
        width: 70
        height: 24
        radius: 6
        color: root.layoutName.length > 0 ? root.btnFill : root.disBtnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.layoutName.length > 0 ? root.btnText : root.disBtnText
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.layoutName.length > 0
            onClicked: root.accepted(root.layoutName)
        }
    }
}
