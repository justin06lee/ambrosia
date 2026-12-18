// macOS 26 Wireless Diagnostics no-problem pane (WDNoProblem-view-446x306).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 446
    implicitHeight: 306

    property bool isDark: Theme.dark
    property int selectedOption: 0
    signal optionSelected(int index)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 20
        text: "Your Wi-Fi connection appears to be working as expected."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 20
        y: 60.5
        text: "If you are experiencing problems maintaining connectivity, you can\nchoose to monitor your Wi-Fi connection for problems."
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        renderType: Text.QtRendering
    }

    Text {
        x: 20
        y: 104.5
        text: "Alternatively, continue to the summary to see any problems\ndetected in your wireless environment."
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        renderType: Text.QtRendering
    }

    Repeater {
        model: [
            { yPos: 206.5, label: "Monitor my Wi-Fi connection" },
            { yPos: 241.5, label: "Continue to summary" }
        ]

        Item {
            required property var modelData
            required property int index
            x: 40
            y: modelData.yPos
            width: 240
            height: 16

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 8
                color: root.selectedOption === index
                       ? (root.isDark ? "#3e3e3e" : "#d4d4d4")
                       : (root.isDark ? "#343434" : "#dedede")

                Rectangle {
                    visible: root.selectedOption === index
                    anchors.centerIn: parent
                    width: 5
                    height: 5
                    radius: 2.5
                    color: root.isDark ? "#e1e1e1" : "#202020"
                }
            }

            Text {
                x: 22
                y: -0.5
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: root.isDark ? "#dddddd" : "#262626"
                renderType: Text.QtRendering
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.selectedOption = index
                    root.optionSelected(index)
                }
            }
        }
    }
}
