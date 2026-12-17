import QtQuick
import QtQuick.Effects
import Ambrosia

// Sampling progress sheet, pixel-matched to macOS 26 Activity Monitor's
// Sample.nib progress sheet (350×116 pt).
Item {
    id: sheet

    property bool activeControls: true
    property alias cardItem: card
    property string message: "Please wait while the sample is taken."
    property real progress: 0

    signal cancelled()

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color trackFill: Theme.dark ? "#303030" : "#f0f0f0"
    readonly property color trackRim: Theme.dark ? "#383838" : "#dfdfdf"
    readonly property color barFill: activeControls ? "#017aff" : "#aaaaaa"
    readonly property color titleInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#242424"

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
        height: 116
        radius: 16
        color: sheet.ground
        border.width: 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Heading ("Please wait while the sample is taken.", 20, 20, 310×16 pt, 13pt Bold).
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
            verticalAlignment: Text.AlignVCenter
        }

        // Capsule progress bar (20, 49, 300×8 pt).
        Rectangle {
            x: 20
            y: 49
            width: 300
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

        // Cancel button (263, 77, 66×24 pt, radius 6).
        Rectangle {
            x: 263
            y: 77
            width: 66
            height: 24
            radius: 6
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.btnInk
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
