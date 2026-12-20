import QtQuick
import Ambrosia

// macOS 27.3 Notes Add Hashtag Sheet — pixel-matched to ICMHashtagDebugViewController-win-484x112 (484x112pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string tagText: ""
    signal addHashtag(string tag)

    width: 484
    height: 112
    implicitWidth: 484
    implicitHeight: 112
    color: dark ? "#242222" : "#ffffff"

    Rectangle {
        x: 41
        y: 19
        width: 404
        height: 26
        radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: root.tagText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#242424"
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
            ? (root.dark ? "#474646" : "#e2e2e2")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Add Hashtag"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#242424"
        }

        MouseArea {
            id: addMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addHashtag(root.tagText)
        }
    }
}
