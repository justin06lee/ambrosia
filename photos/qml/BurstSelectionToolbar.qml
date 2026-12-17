import QtQuick
import Ambrosia

// Photos Burst Selection secondary toolbar, pixel-matched to macOS 26 Photos'
// IPXBurstSecondaryToolbarViewController.nib (907×32 pt).
Rectangle {
    id: root

    implicitWidth: 907
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property int photoCount: 0
    property string burstTitle: "Burst (" + photoCount + " Photos)"
    property string promptText: "Make a Selection"
    property string cancelLabel: "Cancel"
    property string doneLabel: "Done"

    signal cancelled()
    signal doneClicked()

    readonly property color titleInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color btnFill: Theme.dark ? "#363636" : "#e8e8e8"
    readonly property color btnInk: Theme.dark ? "#e4e4e4" : "#2f2f2f"

    Text {
        x: 8; y: 8; width: 142; height: 17
        text: root.burstTitle
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 144; y: 8; width: Math.max(120, root.width - 288); height: 16
        text: root.promptText
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Cancel button (x=769, y=4, w=66, h=24, r=6)
    Rectangle {
        x: root.width - 138; y: 4; width: 66; height: 24; radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.cancelLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    // Done button (x=843, y=4, w=56, h=24, r=6)
    Rectangle {
        x: root.width - 64; y: 4; width: 56; height: 24; radius: 6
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
