import QtQuick
import QtQuick.Effects
import Ambrosia

// Sampling progress sheet, pixel-matched to macOS 27.3 Activity Monitor's
// Sample.nib progress sheet (350×120 pt, true sRGB).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool activeControls: true
    property real cardRadius: 16
    property alias cardItem: card
    property string message: qsTr("Please wait while the sample is taken.")
    property real progress: 0

    signal cancelled()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color trackFill: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackRim: dark ? "#454444" : "#e5e5e5"
    readonly property color barFill: (activeControls && progress > 0) ? "#017aff" : "#aaaaaa"
    readonly property color titleInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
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
        border.color: sheet.dark ? "#3e3e3e" : "#e0e0e0"
        layer.enabled: sheet.cardRadius > 0
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Heading ("Please wait while the sample is taken.", 20, 20, 310×16 pt).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20.5
            width: 310
            height: 16
            text: sheet.message
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ "opsz": 13 })
            color: sheet.titleInk
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        // Capsule progress bar (20, 50, 310×8 pt).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 50
            width: 310
            height: 8
            radius: 4
            color: sheet.trackRim

            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 3.5
                color: sheet.trackFill
                clip: true

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: Math.max(4, Math.min(parent.width, Math.round(parent.width * sheet.progress)))
                    radius: 3.5
                    color: sheet.barFill
                }
            }
        }

        // Cancel button (266, 76, 66×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 266
            y: 76
            width: 66
            height: 24
            radius: 7
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ "opsz": 13 })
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

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.cancelled(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible
        onActivated: sheet.cancelled()
    }


    FocusTrap {
        active: sheet.visible
        target: card
    }
}
