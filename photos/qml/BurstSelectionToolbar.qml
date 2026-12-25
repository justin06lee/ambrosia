import QtQuick
import Ambrosia

// Photos Burst Selection secondary toolbar, pixel-matched to macOS 27.3 Photos'
// IPXBurstSecondaryToolbarViewController.nib (907×32 pt).
Rectangle {
    id: root

    implicitWidth: 907
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property int photoCount: 0
    property string burstTitle: "Burst (" + photoCount + " Photos)"
    property string promptText: "Make a Selection"
    property string cancelLabel: "Cancel"
    property string doneLabel: "Done"

    signal cancelled()
    signal doneClicked()

    readonly property color titleInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color primaryFill: activeControls ? "#017aff" : btnFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk

    Text {
        x: 8; y: 8; width: 142; height: 17
        text: root.burstTitle
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 144; y: 8; width: Math.max(120, root.width - 288); height: 16
        text: root.promptText
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Cancel button (x=769, y=4, w=66, h=24, r=7)
    Rectangle {
        x: root.width - 138; y: 4; width: 66; height: 24; radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: root.cancelLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    // Done button (x=843, y=4, w=56, h=24, r=7)
    Rectangle {
        x: root.width - 64; y: 4; width: 56; height: 24; radius: 7
        color: root.primaryFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: root.doneLabel
            color: root.primaryInk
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
