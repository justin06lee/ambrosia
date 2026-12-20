import QtQuick
import QtQuick.Effects
import Ambrosia

// Sampling progress sheet, pixel-matched to macOS 27.3 Activity Monitor's
// Sample.nib progress sheet (350×120 pt, true sRGB).
Item {
    id: sheet

    property bool activeControls: true
    property real cardRadius: 16
    property alias cardItem: card
    property string message: "Please wait while the sample is taken."
    property real progress: 0

    signal cancelled()

    readonly property color ground: Theme.dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: Theme.dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: Theme.dark ? "#4a4949" : "#dcdcdc"
    readonly property color trackFill: Theme.dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackRim: Theme.dark ? "#454444" : "#e5e5e5"
    readonly property color barFill: activeControls ? "#007aff" : "#aaaaaa"
    readonly property color titleInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color btnInk: Theme.dark ? "#e6e6e5" : "#262626"

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 350
        height: 120
        radius: sheet.cardRadius
        color: sheet.ground
        border.width: sheet.cardRadius > 0 ? 1 : 0
        border.color: Theme.dark ? "#3e3e3e" : "#e0e0e0"
        layer.enabled: sheet.cardRadius > 0
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Heading ("Please wait while the sample is taken.", 20, 20, 310×16 pt).
        Text {
            x: 20
            y: 20
            width: 310
            height: 16
            text: sheet.message
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: sheet.titleInk
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        // Capsule progress bar (20, 50, 310×8 pt).
        Rectangle {
            x: 20
            y: 50
            width: 310
            height: 8
            radius: 4
            color: sheet.trackFill
            border.width: 0.5
            border.color: sheet.trackRim
            clip: true

            Item {
                x: 0
                y: 0
                width: Math.max(4, Math.min(parent.width, Math.round(parent.width * sheet.progress)))
                height: parent.height
                clip: true

                Rectangle {
                    x: 0
                    y: 0
                    width: Math.max(parent.height, parent.width)
                    height: parent.height
                    radius: 4
                    color: sheet.barFill
                }
            }
        }

        // Cancel button (266, 76, 66×24 pt, radius 7).
        Rectangle {
            x: 266
            y: 76
            width: 66
            height: 24
            radius: 7
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.cancelled()
            }
        }
    }

    Keys.onEscapePressed: sheet.cancelled()
}
