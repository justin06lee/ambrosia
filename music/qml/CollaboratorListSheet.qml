import QtQuick
import Ambrosia

// Music Playlist Collaborator List sheet, pixel-matched to macOS 27.3 Music's
// CollaboratorListSheet.nib (423×715 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: true
    implicitWidth: 423
    implicitHeight: 715
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property var collaborators: []
    property string doneLabel: "Done"

    signal doneClicked()

    readonly property color listFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color sepTop: dark ? "#393939" : "#e5e5e5"
    readonly property color sepBot: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color bodyInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: activeControls ? "#017aff" : (dark ? "#3b3a3a" : "#efefef")
    readonly property color btnInk: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")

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
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
            }
        }
    }

    // Bottom full-width divider (y=665.5, 1 pt seam)
    Rectangle { x: 0; y: 665.5; width: root.width; height: 0.5; color: root.sepTop }
    Rectangle { x: 0; y: 666.0; width: root.width; height: 0.5; color: root.sepBot }

    // Pill Done button (x=353, y=677, w=60, h=28, r=14)
    Rectangle {
        x: 353; y: 677; width: 60; height: 28; radius: 14
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: root.doneLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.doneClicked()
        }
    }
}
