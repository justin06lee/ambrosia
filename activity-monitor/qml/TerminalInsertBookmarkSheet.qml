import QtQuick
import Ambrosia

// Terminal.app Insert Bookmark sheet (TTInsertBookmark, 430x96).
// Pixel-matched against macOS 27.3 Terminal.app (TTInsertBookmark.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 430
    implicitHeight: 96
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string bookmarkName: ""

    signal cancelled()
    signal insertClicked()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 20
        y: 24.5
        text: "Bookmark Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        color: root.labelText
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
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
            font.weight: 400
            color: root.labelText
            clip: true
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    // Cancel (266, 52, 66x24)
    Rectangle {
        x: 266
        y: 52
        width: 66
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: root.btnText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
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
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Insert"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: root.btnText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.insertClicked()
        }
    }
}
