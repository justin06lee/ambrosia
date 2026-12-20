// macOS 27.3 Safari Bookmark Address Editing popover (BookmarkAddressEditingPopoverView-view-358x36).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 358
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string addressText: ""
    signal doneClicked(string address)

    // Address NSTextField: x=7..287 (w=280), y=5..31 (h=26), r=6
    Rectangle {
        x: 7
        y: 5
        width: 280
        height: 26
        radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            text: root.addressText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#262626"
            onTextEdited: root.addressText = text
            onAccepted: root.doneClicked(root.addressText)
        }
    }

    // Done button: x=294..350 (w=56), y=6..30 (h=24), r=6
    Rectangle {
        id: doneBtn
        x: 294
        y: 6
        width: 56
        height: 24
        radius: 6
        color: doneMa.pressed
            ? (root.dark ? "#4a4949" : "#dcdcdc")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: doneMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.doneClicked(root.addressText)
        }
    }
}
