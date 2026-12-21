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

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color trackFill: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackRim: dark ? "#454444" : "#e5e5e5"
    readonly property color barFill: "#a9a9a9"
    readonly property color btnFill: canCancel ? (dark ? "#3b3a3a" : "#efefef") : (dark ? "#2f2f2f" : "#f7f7f7")
    readonly property color btnText: canCancel ? (dark ? "#e5e5e5" : "#262626") : (dark ? "#5c5c5c" : "#afafaf")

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
