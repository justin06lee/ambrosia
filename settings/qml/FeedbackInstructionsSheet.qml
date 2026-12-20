import QtQuick
import Ambrosia

// macOS 27.3 Feedback Instructions Sheet — pixel-matched to FBAFollowupInstructionsViewController-view-586x542 (586x542pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string title: "Instructions"
    property string bodyText: ""
    signal doneClicked()

    width: 586
    height: 542
    implicitWidth: 586
    implicitHeight: 542
    color: dark ? "#1e1e1e" : "#ffffff"

    Text {
        x: 20.5
        y: 38.5
        text: root.title
        font.family: Theme.uiFont
        font.pixelSize: 19
        font.weight: Font.Bold
        color: root.dark ? "#ffffff" : "#000000"
    }

    Text {
        visible: root.bodyText.length > 0
        x: 20.5
        y: 72
        width: root.width - 41
        text: root.bodyText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#e1e1e1" : "#202020"
        wrapMode: Text.Wrap
    }

    Rectangle {
        x: 0
        y: 496.5
        width: 16
        height: 1
        color: root.dark ? "#404040" : "#e9e9e9"
    }

    Rectangle {
        x: 16
        y: 497
        width: root.width - 16
        height: 0.5
        color: root.dark ? "#404040" : "#e9e9e9"
    }

    Rectangle {
        x: 506
        y: 508
        width: 60
        height: 24
        radius: 6
        color: doneMa.pressed
            ? (root.dark ? "#444444" : "#d8d8d8")
            : (root.dark ? "#343434" : "#ededed")

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e1e1e1" : "#202020"
        }

        MouseArea {
            id: doneMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.doneClicked()
        }
    }
}
