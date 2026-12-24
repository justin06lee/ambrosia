// macOS 27.3 Screen Sharing Request Declined status sheet (ScreenSharing).
// Pixel-matched against macOS 27.3 SSSessionSelectViewController-win (239×121 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 239
    implicitHeight: 121
    width: implicitWidth
    height: implicitHeight

    property string message: "The user declined your request."
    property real progress: 0.0

    signal accepted()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color btnTextColor: dark ? "#e0e0e0" : "#242424"
    readonly property color trackRim: dark ? "#3a3a3a" : "#d5d5d5"
    readonly property color trackFill: dark ? "#303030" : "#e8e8e8"
    readonly property color capFill: "#aaaaaa"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnPressedFill: dark ? "#3e3e3e" : "#d4d4d4"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20.5
        text: root.message
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Progress bar (x:20 y:50 w:199 h:8 r:4 with nested 0.5pt rim)
    Rectangle {
        x: 20
        y: 50
        width: 199
        height: 8
        radius: 4
        color: root.trackRim

        Rectangle {
            x: 0.5
            y: 0.5
            width: parent.width - 1
            height: parent.height - 1
            radius: 3.5
            color: root.trackFill
            clip: true

            Rectangle {
                x: 0
                y: 0
                width: Math.max(3.5, Math.round(root.progress * parent.width))
                height: parent.height
                radius: 3.5
                color: root.capFill
            }
        }
    }

    // OK button (x:135 y:84 w:84 h:24)
    Rectangle {
        x: 135
        y: 84
        width: 84
        height: 24
        radius: 6
        color: okArea.pressed ? root.btnPressedFill : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.btnTextColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { id: okArea; anchors.fill: parent; onClicked: root.accepted() }
    }
}
