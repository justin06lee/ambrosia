// macOS 27.3 Golden Gate Internet Accounts Setup sheet (IASetupManager-win-438x225).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 438
    implicitHeight: 225
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    default property alias content: bodySlot.data
    signal helpClicked()
    signal cancelClicked()

    Item {
        id: bodySlot
        x: 20
        y: 20
        width: 398
        height: 150
    }

    // Circular ? help button: x=20..44 (24x24), y=181..205, r=12
    Rectangle {
        id: helpBtn
        x: 20
        y: 181
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed
            ? (root.dark ? "#3e3e3e" : "#d4d4d4")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.variableAxes: ({ opsz: 14 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }

    // Cancel push button: x=249..327.5 (w=78.5), y=181..205 (h=24), r=6
    Rectangle {
        id: cancelBtn
        x: 249
        y: 181
        width: 78.5
        height: 24
        radius: 6
        color: cancelMa.pressed
            ? (root.dark ? "#3e3e3e" : "#d4d4d4")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }
}
