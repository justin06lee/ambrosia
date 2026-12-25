// macOS 27.3 Print Panel Orientation radio row (PMOrientation-view-478x30).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 30

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property int selectedOrientation: -1
    signal orientationSelected(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 12
        y: 7.5
        text: "Orientation"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Repeater {
        model: [
            { rx: 295, lx: 321, label: "Portrait" },
            { rx: 374, lx: 400, label: "Landscape" }
        ]

        Item {
            required property var modelData
            required property int index
            x: modelData.rx
            y: 7
            width: (index === 0 ? 74 : 96)
            height: 16

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 8
                color: root.selectedOrientation === index
                       ? (root.dark ? "#3e3e3e" : "#d4d4d4")
                       : (root.dark ? "#343434" : "#dedede")

                Rectangle {
                    visible: root.selectedOrientation === index
                    anchors.centerIn: parent
                    width: 6
                    height: 6
                    radius: 3
                    color: root.dark ? "#e3e2e2" : "#212121"
                }
            }

            Text {
                x: modelData.lx - modelData.rx
                y: 0.5
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: root.dark ? "#e0e0e0" : "#242424"
                renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.selectedOrientation = index
                    root.orientationSelected(index)
                }
            }
        }
    }
}
