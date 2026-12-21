import QtQuick
import Ambrosia

// QuickTime Player Single Job Progress sheet (MGSingleJobProgressWindow-win-350x86, 350x86).
// Pixel-matched against macOS 27.3 QuickTime Player.app (MGSingleJobProgressWindow.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 350
    implicitHeight: 86
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property real progress: 0.0
    property string statusText: "<<Do not localize>>"
    property bool canCancel: true

    signal canceled()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackRim: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color barFill: "#aaaaaa"
    readonly property color btnFill: canCancel ? (dark ? "#353333" : "#ebebeb") : (dark ? "#2d2b2b" : "#f5f5f5")
    readonly property color btnText: canCancel ? (dark ? "#e0e0e0" : "#242424") : (dark ? "#6d6d6d" : "#c3c3c3")

    Rectangle {
        x: 20; y: 20; width: 310; height: 8; radius: 4
        color: root.trackRim

        Rectangle {
            x: 0.5; y: 0.5; width: 309; height: 7; radius: 3.5
            color: root.trackFill
        }

        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.min(310, Math.round(310 * root.progress)))
            height: 8; radius: 4
            color: root.barFill
        }
    }

    Text {
        x: 20; y: 47; width: 236
        text: root.statusText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
        elide: Text.ElideRight
    }

    Rectangle {
        x: 264; y: 43; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.canCancel
            onClicked: root.canceled()
        }
    }
}
