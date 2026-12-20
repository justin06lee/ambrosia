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
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 12
        y: 7.5
        text: "Orientation"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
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
                       ? (root.dark ? "#4c4b4b" : "#e2e2e2")
                       : (root.dark ? "#403f3f" : "#ebebeb")

                Rectangle {
                    visible: root.selectedOrientation === index
                    anchors.centerIn: parent
                    width: 6
                    height: 6
                    radius: 3
                    color: root.dark ? "#e7e7e7" : "#2c2c2c"
                }
            }

            Text {
                x: modelData.lx - modelData.rx
                y: 0.5
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: root.dark ? "#e5e5e5" : "#262626"
                renderType: Text.QtRendering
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
