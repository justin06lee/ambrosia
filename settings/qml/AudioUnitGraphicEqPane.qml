// AudioUnitGraphicEqPane.qml — macOS 27 CoreAudio AppleGraphicEQ equalizer pane
// Nib: CoreAudioAUUI.bundle/AppleGraphicEQ-view-705x366 (736x366)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 736
    implicitHeight: 366
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: root.dark ? "#242222" : "#ffffff"

    property string bandMode: "31 Bands"
    signal flattenEqClicked()
    signal bandModeClicked()

    readonly property color btnInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"

    Text {
        x: 290; y: 6; width: 156; height: 20
        text: "Graphic Equalizer"
        font.family: Theme.uiFont; font.pixelSize: 17
        color: "#ffffff"
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Equalizer canvas slot (20, 27, 696x281)
    Item {
        id: eqCanvasSlot
        x: 20; y: 27; width: 696; height: 281
    }

    Rectangle {
        x: 19; y: 324; width: 75; height: 20; radius: 5
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Flatten EQ"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.flattenEqClicked() }
    }

    Rectangle {
        x: 102; y: 325; width: 87.5; height: 20; radius: 5
        color: root.btnFill
        Text {
            x: 10; y: 0; height: 20
            text: root.bandMode
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.btnInk
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            id: eqChev
            x: parent.width - 16; y: 3; width: 10; height: 14
            property bool dk: root.dark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.btnInk
                ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 5.2); ctx.lineTo(5.0, 2.7); ctx.lineTo(7.5, 5.2)
                ctx.moveTo(2.5, 8.8); ctx.lineTo(5.0, 11.3); ctx.lineTo(7.5, 8.8)
                ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.bandModeClicked() }
    }

    Text {
        x: 196; y: 327; width: 344.5; height: 15
        text: "Hint: Use Control key or right mouse button to draw a curve."
        font.family: Theme.uiFont; font.pixelSize: 12
        color: "#cbcbcb"
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
}
