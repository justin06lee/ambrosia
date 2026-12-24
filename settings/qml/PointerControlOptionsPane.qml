import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Accessibility — Pointer Control > Mouse & Trackpad options pane (382×300)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark

    signal trackpadOptionsClicked()
    signal mouseOptionsClicked()

    implicitWidth: 382
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#ffffff"

    // Trackpad Options... button (43, 256, 142×24, r=6)
    Rectangle {
        x: 43
        y: 256
        width: 142
        height: 24
        radius: 6
        color: root.dark ? "#363636" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: qsTr("Trackpad Options...")
            color: root.dark ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.trackpadOptionsClicked()
        }
    }

    // Mouse Options... button (197, 256, 142×24, r=6)
    Rectangle {
        x: 197
        y: 256
        width: 142
        height: 24
        radius: 6
        color: root.dark ? "#363636" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: qsTr("Mouse Options...")
            color: root.dark ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.mouseOptionsClicked()
        }
    }
}
