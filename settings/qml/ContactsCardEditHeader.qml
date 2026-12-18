import QtQuick
import Ambrosia

// macOS 26 Contacts Card Edit Header — pixel-matched to ABCardWindow-win-337x203 (337x203pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property bool editing: false
    property string buttonText: editing ? "Done" : "Edit"
    signal toggleEditing()

    width: 337
    height: 203
    implicitWidth: 337
    implicitHeight: 203
    color: dark ? "#1e1e1e" : "#ffffff"

    Rectangle {
        id: editBtn
        x: 281.5
        y: 3.5
        width: 47.5
        height: 24
        radius: 6
        color: editMa.pressed
            ? (root.dark ? "#444444" : "#d8d8d8")
            : (root.dark ? "#303030" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e1e1e1" : "#202020"
        }

        MouseArea {
            id: editMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.editing = !root.editing
                root.toggleEditing()
            }
        }
    }
}
