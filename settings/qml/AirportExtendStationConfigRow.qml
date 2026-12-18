// AirportExtendStationConfigRow — macOS 26 StepByStepNSViewController_ExtendWireless_Config-view-636x30
// AirPort base station extension row ("Base Station to Extend:") with popup selector.
import QtQuick
import Ambrosia

Rectangle {
    id: root
    property bool dark: Theme.dark
    property string label: "Base Station to Extend:"
    property var stations: ["", "AirPort Extreme", "AirPort Express", "Time Capsule"]
    property int currentIndex: 0
    signal stationChanged(int index, string name)

    width: 636
    height: 30
    implicitWidth: 636
    implicitHeight: 30
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 105
        y: 7
        text: root.label
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dark ? "#ffffff" : "#000000"
    }

    Rectangle {
        x: 247
        y: 4
        width: 228
        height: 24
        radius: 6
        color: popArea.pressed
            ? (root.dark ? "#3c3c3c" : "#d6d6d6")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.stations[root.currentIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dfdfdf" : "#232323"
        }

        Canvas {
            id: extChev
            x: 210
            y: 6
            width: 12
            height: 12
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = isDark ? "#dfdfdf" : "#232323"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.5)
                ctx.lineTo(5.5, 1.5)
                ctx.lineTo(8.5, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.5, 7.5)
                ctx.lineTo(5.5, 10.5)
                ctx.lineTo(8.5, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popArea
            anchors.fill: parent
            onClicked: {
                root.currentIndex = (root.currentIndex + 1) % root.stations.length
                root.stationChanged(root.currentIndex, root.stations[root.currentIndex])
            }
        }
    }
}
