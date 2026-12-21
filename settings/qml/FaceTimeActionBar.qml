// macOS 27.3 FaceTime Create/Invite action button bar — pixel-matched to
// CreateButtonsViewController-view-384x42 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 384
    implicitHeight: 42
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark

    signal cancelled()
    signal facetimeClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Cancel push button (20,-2 66x24, clipped at top y=0)
    Rectangle {
        x: 20
        y: -2
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // FaceTime segmented action button (282.5,-2 81.5x24, clipped at top y=0)
    Rectangle {
        x: 282.5
        y: -2
        width: 81.5
        height: 24
        radius: 6
        color: ftMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "FaceTime"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: ftMa
            anchors.fill: parent
            onClicked: root.facetimeClicked()
        }
    }
}
