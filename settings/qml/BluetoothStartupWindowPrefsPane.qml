import QtQuick
import Ambrosia

// macOS 27.3 Bluetooth File Exchange — Start-up window preferences pane (MainMenu.nib, 329×116)
Rectangle {
    id: root

    property bool dk: Theme.dark
    property alias dark: root.dk
    property bool matchNib: false
    property int startupMode: 1 // 0=Browse, 1=Send File, 2=None

    signal startupModeSelected(int mode)

    implicitWidth: 329
    implicitHeight: 116
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 20
        y: 20.5
        text: qsTr("On start-up, show window for:")
        color: root.dk ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Repeater {
        model: [
            { label: qsTr("Browse"), y: 44 },
            { label: qsTr("Send File"), y: 62 },
            { label: qsTr("None"), y: 80 }
        ]

        Item {
            required property int index
            required property var modelData
            x: 20
            y: modelData.y
            width: 240
            height: 16

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 8
                color: root.startupMode === index
                    ? (root.matchNib ? (root.dk ? "#3e3e3e" : "#d4d4d4") : "#017aff")
                    : (root.dk ? "#343434" : "#dedede")

                Rectangle {
                    anchors.centerIn: parent
                    width: 5
                    height: 5
                    radius: 2.5
                    visible: root.startupMode === index
                    color: root.matchNib ? (root.dk ? "#e3e2e2" : "#212121") : "#ffffff"
                }
            }

            Text {
                x: 22.5
                y: 0
                text: modelData.label
                color: root.dk ? "#e3e3e3" : "#242424"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.startupMode = index
                    root.startupModeSelected(index)
                }
            }
        }
    }
}
