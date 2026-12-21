// macOS 27.3 Game Center Turn-Based Matches footer bar — pixel-matched to
// GKTurnBasedMatchesFooterView.nib (460×49) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 460
    implicitHeight: 49
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark

    signal newGameClicked()
    signal doneClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 20
        y: 12.5
        width: 90
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "New Game"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.newGameClicked()
        }
    }

    Rectangle {
        x: 384
        y: 12.5
        width: 56
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}
