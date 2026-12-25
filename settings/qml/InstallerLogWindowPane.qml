// macOS 27.3 Golden Gate Installer Log Window table pane — pixel-matched to
// IASUtilities LogWindow-win-630x167 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 630
    implicitHeight: 167
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var entries: []
    property int selectedIndex: -1

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    Item {
        x: 0
        y: 0
        width: parent.width
        height: 26
        z: 2

        Repeater {
            model: [65, 612]
            delegate: Rectangle {
                required property real modelData
                x: modelData
                y: 5
                width: 1
                height: 16
                color: root.dark ? "#424242" : "#e5e5e5"
            }
        }

        Text {
            x: 20.5
            y: 6.5
            text: "Line"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#e5e5e5" : "#272727"
            renderType: Text.NativeRendering
        }

        Text {
            x: 71.5
            y: 6.5
            text: "Message"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#e5e5e5" : "#272727"
            renderType: Text.NativeRendering
        }
    }

    Rectangle {
        x: 0
        y: 26
        width: parent.width
        height: 1
        z: 2
        color: root.dark ? "#383838" : "#e5e5e5"
    }
    Rectangle {
        x: 0
        y: 27
        width: parent.width
        height: 0.5
        z: 2
        color: root.dark ? "#323232" : "#e9e9e9"
    }

    ListView {
        x: 0
        y: 27.5
        width: parent.width
        height: parent.height - 27.5
        clip: true
        model: root.entries
        delegate: Rectangle {
            required property int index
            required property var modelData
            width: ListView.view.width
            height: 18
            color: root.selectedIndex === index ? Theme.accent.bg : "transparent"

            Text {
                x: 20.5
                width: 40
                anchors.verticalCenter: parent.verticalCenter
                text: modelData.line !== undefined ? String(modelData.line) : String(index + 1)
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#dfdfdf" : "#232323")
                renderType: Text.NativeRendering
            }

            Text {
                x: 71.5
                width: parent.width - 84
                anchors.verticalCenter: parent.verticalCenter
                text: modelData.message !== undefined ? String(modelData.message) : String(modelData)
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#dfdfdf" : "#232323")
                elide: Text.ElideRight
                renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.selectedIndex = index
            }
        }
    }
}
