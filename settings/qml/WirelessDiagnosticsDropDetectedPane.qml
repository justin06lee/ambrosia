// macOS 27.3 Wireless Diagnostics dropped-connection pane (WDDropDetected-view-446x306).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 446
    implicitHeight: 306

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string headingText: "Dropped connection detected on October 5, 2012-2014 at\n1:12 PM."
    property int selectedOption: 1
    signal optionSelected(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 20
        y: 20.5
        text: root.headingText
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        font.weight: Font.Bold
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 71.5
        text: "Continue to the summary to see any problems detected in your\nwireless environment."
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        font.weight: Font.Normal
        color: root.dark ? "#d2d2d2" : "#404040"
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 115.5
        text: "Alternatively, you can continue to monitor your Wi-Fi connection\nfor problems."
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        font.weight: Font.Normal
        color: root.dark ? "#d2d2d2" : "#404040"
        renderType: Text.NativeRendering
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
                       ? (root.dark ? "#434141" : "#dbdbdb")
                       : (root.dark ? "#393838" : "#e6e6e6")

                Rectangle {
                    visible: root.selectedOption === index
                    anchors.centerIn: parent
                    width: 4
                    height: 4
                    radius: 2
                    color: root.dark ? "#e3e2e2" : "#212121"
                }
            }

            Text {
                x: 22
                y: -0.5
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                font.weight: Font.Normal
                color: root.dark ? "#dedddd" : "#272727"
                renderType: Text.NativeRendering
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
