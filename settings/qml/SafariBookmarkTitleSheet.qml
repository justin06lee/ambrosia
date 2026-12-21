import QtQuick
import Ambrosia

// Safari Rename Bookmark sheet (BookmarkTitleChange, 239x132).
// Pixel-matched against macOS 27.3 Safari.framework (BookmarkTitleChange.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 239
    implicitHeight: 132
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string bookmarkTitle: ""

    signal cancelled()
    signal accepted(string title)

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 18
        y: 20
        width: 203
        text: "Type a name for the bookmark."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // NSTextField bezel draws 1pt outside AppKit frame (20, 44, 199x24)
    Rectangle {
        x: 19
        y: 43
        width: 201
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
            text: root.bookmarkTitle
            onTextEdited: root.bookmarkTitle = text
            onAccepted: root.accepted(root.bookmarkTitle)
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Rectangle {
        x: 75
        y: 88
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
        x: 153
        y: 88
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
        MouseArea { anchors.fill: parent; onClicked: root.accepted(root.bookmarkTitle) }
    }
}
