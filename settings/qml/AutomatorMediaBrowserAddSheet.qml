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

    property bool dark: Theme.dark
    property bool dk: dark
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
            ? (root.dk ? "#454343" : "#dcdcdc")
            : (root.dk ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e0e0e0" : "#242424"
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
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
            ? (root.dk ? "#454343" : "#dcdcdc")
            : (root.dk ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Add"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e0e0e0" : "#242424"
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: addMa
            anchors.fill: parent
            onClicked: root.addRequested()
        }
    }
}
