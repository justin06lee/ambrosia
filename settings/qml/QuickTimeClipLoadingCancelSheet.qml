// QuickTimeClipLoadingCancelSheet.qml — macOS 27.3 QuickTime Player clip loading sheet with Cancel (MGClipLoadingWithCancelWindow.nib, 350x91)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 350
    implicitHeight: 91
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string statusText: "Loading Clips..."
    property real progress: 0.0
    signal cancelRequested()

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e5e5e5" : "#262626"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color barBg: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color barBorder: dark ? "#454444" : "#e5e5e5"

    Rectangle { anchors.fill: parent; color: root.bg }

    // Progress bar (20, 13, 310x8, r=4, exact 0.5pt rim)
    Rectangle {
        x: 20; y: 13; width: 310; height: 8; radius: 4
        color: root.barBorder

        Rectangle {
            x: 0.5; y: 0.5; width: 309; height: 7; radius: 3.5
            color: root.barBg
        }

        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.min(parent.width, Math.round(root.progress * parent.width)))
            height: 8; radius: 4
            color: "#a9a9a9"
        }
    }

    Text {
        x: 20; y: 52
        text: root.statusText
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.QtRendering
    }

    // Cancel button (264, 47, 66x24, r=6)
    Rectangle {
        x: 264; y: 47; width: 66; height: 24; radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelRequested()
        }
    }
}
