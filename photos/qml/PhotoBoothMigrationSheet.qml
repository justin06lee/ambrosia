import QtQuick
import QtQuick.Effects
import Ambrosia

// Photo Booth library migration progress sheet, pixel-matched to macOS 27.3
// Photo Booth.app's Migration.nib (480×104 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: false
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 480
    implicitHeight: 104

    property string headingText: "Photo Booth needs to update your existing files"
    property real progress: 0.0

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color headingInk: dark ? "#fbfbfb" : "#242424"
    readonly property color progRim: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color progTrack: dark ? "#353333" : "#f0f0f0"
    readonly property color progFill: activeControls ? (dark ? "#0d7eff" : "#0078fb") : "#aaaaaa"

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: {} }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: sheet.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 480
        height: 104
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Bold 13pt heading (91, 20, 372×17)
        Text {
            x: 91; y: 20; width: 372; height: 17
            text: sheet.headingText
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        // Progress bar (92, 59, 368×8, r=4, nested 0.5pt rim)
        Rectangle {
            x: 92; y: 59; width: 368; height: 8; radius: 4
            color: sheet.progRim
            Rectangle {
                anchors.fill: parent; anchors.margins: 0.5; radius: 3.5
                color: sheet.progTrack
            }
            Rectangle {
                x: 0; y: 0
                width: Math.max(4, Math.round(368 * Math.max(0, Math.min(1, sheet.progress))))
                height: 8; radius: 4
                color: sheet.progFill
            }
        }
    }
}
