import QtQuick
import Ambrosia

// macOS 26 Notes Add Hashtag Sheet — pixel-matched to ICMHashtagDebugViewController-win-484x112 (484x112pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string tagText: ""
    signal addHashtag(string tag)

    width: 484
    height: 112
    implicitWidth: 484
    implicitHeight: 112
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Rectangle {
        x: 41
        y: 19
        width: 404
        height: 26
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: root.tagText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
            selectByMouse: true
            clip: true
            onTextEdited: root.tagText = text
            onAccepted: root.addHashtag(root.tagText)
        }
    }

    Rectangle {
        x: 192
        y: 68
        width: 103
        height: 24
        radius: 6
        color: addMa.pressed
            ? (root.dark ? "#444444" : "#d0d0d0")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Add Hashtag"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e1e1e1" : "#202020"
        }

        MouseArea {
            id: addMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addHashtag(root.tagText)
        }
    }
}
