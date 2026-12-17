import QtQuick
import Ambrosia

// Terminal.app Insert Bookmark sheet (TTInsertBookmark, 430x96).
// Pixel-matched against macOS 26 Terminal.app (TTInsertBookmark.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 430
    implicitHeight: 96
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string bookmarkName: ""

    signal cancelled()
    signal insertClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Text {
        x: 20
        y: 24
        text: "Bookmark Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // TextField (outer bezel 130.5, 19, 280.5x26)
    Rectangle {
        x: 130.5
        y: 19
        width: 280.5
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.bookmarkName
            onTextEdited: root.bookmarkName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    // Cancel (266, 52, 66x24)
    Rectangle {
        x: 266
        y: 52
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Insert (344, 52, 66x24)
    Rectangle {
        x: 344
        y: 52
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Insert"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.insertClicked()
        }
    }
}
