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

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnBg: dark ? "#303030" : "#e3e3e3"
    readonly property color barBg: dark ? "#303030" : "#e8e8e8"
    readonly property color barBorder: dark ? "#3a3a3a" : "#d5d5d5"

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
            color: "#aaaaaa"
        }
    }

    Text {
        x: 20; y: 52
        text: root.statusText
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Cancel button (264, 47, 66x24, r=6)
    Rectangle {
        x: 264; y: 47; width: 66; height: 24; radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelRequested()
        }
    }
}
