import QtQuick
import Ambrosia

// Music playlist collaboration management & collaborator list sheet, pixel-matched
// to macOS 27.3 Music's CollaborationManagementSheet.nib & CollaboratorListSheet.nib (423×715 pt).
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
    property alias headerContent: headerArea.data

    signal doneClicked()

    readonly property color listBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color sepTop: dark ? "#393939" : "#e5e5e5"
    readonly property color sepBot: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color doneBg: activeControls ? "#017aff" : (dark ? "#3b3a3a" : "#efefef")
    readonly property color doneInk: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")

    // Header area (y=20..466, h=446)
    Item {
        id: headerArea
        x: 0; y: 20; width: root.width; height: 446
    }

    // Collaborators table viewport (y=466..665.5, h=199.5)
    Rectangle {
        x: 0; y: 466; width: root.width; height: 199.5
        color: root.listBg
        clip: true

        ListView {
            anchors.fill: parent
            model: root.collaborators
            delegate: Rectangle {
                required property var modelData
                width: ListView.view.width
                height: 40
                color: "transparent"

                Text {
                    x: 16; anchors.verticalCenter: parent.verticalCenter
                    text: modelData.name || ""
                    color: root.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    renderType: Text.NativeRendering
                }
            }
        }
    }

    // Horizontal separator at y=665.5 (1 pt, exact Light 0.5pt blend at list seam)
    Rectangle { x: 0; y: 665.5; width: root.width; height: 0.5; color: root.sepTop }
    Rectangle { x: 0; y: 666.0; width: root.width; height: 0.5; color: root.sepBot }

    // Primary pill "Done" button (x=353, y=677, w=60, h=28, r=14)
    Rectangle {
        x: root.width - 70; y: root.height - 38; width: 60; height: 28; radius: 14
        color: root.doneBg

        Text {
            anchors.centerIn: parent
            text: root.doneLabel
            color: root.doneInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.activeControls ? Font.Medium : Font.Normal
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.doneClicked()
        }
    }
}
