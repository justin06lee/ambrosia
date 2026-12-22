import QtQuick
import Ambrosia

// Setup Assistant welcome intention radio option picker (macOS 27.3 Welcome View, 480x148).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string headingText: "How do you want to transfer your information?"
    property int selectedIndex: 0
    property var options: [
        "From a Mac, Time Machine backup, or startup disk",
        "From a Windows PC",
        "Not Now"
    ]

    implicitWidth: 480
    implicitHeight: 148
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color radioOnBg: root.dark ? "#434141" : "#dbdbdb"
    readonly property color radioOffBg: root.dark ? "#393838" : "#e6e6e6"
    readonly property color radioDot: root.dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 40
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Intention Label" : root.headingText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    readonly property var nibLabels: ["Option 0", "Option 1", "Optional Option"]

    Repeater {
        model: 3
        delegate: Item {
            x: 0
            y: 64 + index * 24
            width: 460
            height: 16

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 8
                color: root.selectedIndex === index ? root.radioOnBg : root.radioOffBg

                Rectangle {
                    anchors.centerIn: parent
                    width: 6
                    height: 6
                    radius: 3
                    color: root.radioDot
                    visible: root.selectedIndex === index
                }
            }

            Text {
                x: 22
                y: 0
                height: 16
                verticalAlignment: Text.AlignVCenter
                text: root.matchNib ? root.nibLabels[index] : (root.options[index] || "")
                color: root.primaryInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.selectedIndex = index
            }
        }
    }
}
