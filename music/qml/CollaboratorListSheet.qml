import QtQuick
import Ambrosia

// Music Playlist Collaborator List sheet, pixel-matched to macOS 26 Music's
// CollaboratorListSheet.nib (423×715 pt).
Rectangle {
    id: root

    implicitWidth: 423
    implicitHeight: 715
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property var collaborators: []
    property string doneLabel: "Done"

    signal doneClicked()

    readonly property color listFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color divCol: Theme.dark ? "#424242" : "#e2e2e2"
    readonly property color bodyInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: Theme.dark ? "#363636" : "#e8e8e8"
    readonly property color btnInk: Theme.dark ? "#e4e4e4" : "#2f2f2f"

    // Collaborator list area (y=466..665.5)
    Rectangle {
        x: 0; y: 466; width: root.width; height: 199.5
        color: root.listFill

        ListView {
            anchors.fill: parent
            clip: true
            model: root.collaborators
            delegate: Item {
                width: root.width; height: 40
                Text {
                    x: 16; y: 11; width: root.width - 32; height: 18
                    text: modelData.name || ""
                    color: root.bodyInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
            }
        }
    }

    // Bottom full-width divider (y=665.5)
    Rectangle {
        x: 0; y: 665.5; width: root.width; height: 1
        color: root.divCol
    }

    // Pill Done button (x=353, y=677, w=60, h=28, r=14)
    Rectangle {
        x: 353; y: 677; width: 60; height: 28; radius: 14
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.doneLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.doneClicked()
        }
    }
}
