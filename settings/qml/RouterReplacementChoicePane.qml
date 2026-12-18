// RouterReplacementChoicePane.qml — Network setup assistant router replacement choice pane
// Reference: macOS 26 StepByStepNSViewController_ReplaceChoice-view-636x90 (636x90)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 636
    implicitHeight: 90
    width: implicitWidth
    height: implicitHeight

    property int selectedChoice: 0 // 0 = AirPort base station, 1 = Device turned off, 2 = Non-Apple router

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#dddddd" : "#262626"
    readonly property color radioOnBg: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color radioDotColor: dark ? "#e1e1e1" : "#202020"
    readonly property color radioOffBg: dark ? "#343434" : "#dedede"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Repeater {
        model: [
            { yPos: 7.5,  label: "An AirPort base station" },
            { yPos: 30.5, label: "A device that is turned off" },
            { yPos: 53.5, label: "A non-Apple router" }
        ]

        Item {
            required property int index
            required property var modelData
            x: 212
            y: modelData.yPos
            width: 240
            height: 16

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 8
                color: root.selectedChoice === index ? root.radioOnBg : root.radioOffBg

                Rectangle {
                    visible: root.selectedChoice === index
                    width: 5
                    height: 5
                    radius: 2.5
                    anchors.centerIn: parent
                    color: root.radioDotColor
                }
            }

            Text {
                x: 23
                y: 0
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.textColor
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.selectedChoice = index
            }
        }
    }
}
