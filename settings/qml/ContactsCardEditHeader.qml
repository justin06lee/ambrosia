import QtQuick
import Ambrosia

// macOS 27.3 Contacts Card Edit Header — pixel-matched to ABCardWindow.nib (337×203 pt)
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
            ? (root.dark ? "#424242" : "#dfdfdf")
            : (root.dark ? "#363636" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e4e4e4" : "#303030"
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
