// macOS 26 Wireless Diagnostics dropped-connection pane (WDDropDetected-view-446x306).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 446
    implicitHeight: 306

    property bool isDark: Theme.dark
    property string headingText: "Dropped connection detected on October 5, 2012-2014 at\n1:12 PM."
    property int selectedOption: 1
    signal optionSelected(int index)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 20
        text: root.headingText
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 20
        y: 71.5
        text: "Continue to the summary to see any problems detected in your\nwireless environment."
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
        y: 115.5
        text: "Alternatively, you can continue to monitor your Wi-Fi connection\nfor problems."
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
