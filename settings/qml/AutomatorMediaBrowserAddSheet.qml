// macOS 27.3 Golden Gate Automator Media Browser Add sheet — pixel-matched to
// GetSpecifiediPhotoItems MediaBrowserPanel.nib (458x343) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 458
    implicitHeight: 343
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    default property alias content: browserSlot.data

    signal cancelRequested()
    signal addRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Item {
        id: browserSlot
        x: 0
        y: 0
        width: parent.width
        height: 290
    }

    Rectangle {
        x: 290
        y: 300
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed
            ? (root.dk ? "#474646" : "#e2e2e2")
            : (root.dk ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e5e5e5" : "#303030"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelRequested()
        }
    }

    Rectangle {
        x: 368
        y: 300
        width: 70
        height: 24
        radius: 6
        color: addMa.pressed
            ? (root.dk ? "#474646" : "#e2e2e2")
            : (root.dk ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Add"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e5e5e5" : "#303030"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: addMa
            anchors.fill: parent
            onClicked: root.addRequested()
        }
    }
}
