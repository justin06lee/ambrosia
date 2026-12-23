import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AirPort Replace Configuration Row — pixel-matched to StepByStepNSViewController_ReplaceConfiguration_Config-view-636x30 (636x30pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string label: "Configuration to Replace:"
    property var configs: ["", "Home Network", "Office Network", "Guest Wi-Fi"]
    property int currentIndex: 0
    signal configChanged(int index, string name)

    width: 636
    height: 30
    implicitWidth: 636
    implicitHeight: 30
    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 91
        y: 7
        text: root.label
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dark ? "#e5e5e5" : "#262626"
    }

    Rectangle {
        x: 247
        y: 4
        width: 228
        height: 24
        radius: 7
        color: popArea.pressed
            ? (root.dark ? "#4a4949" : "#dcdcdc")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.configs[root.currentIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#303030"
        }

        Canvas {
            id: repCfgChev
            x: 210
            y: 6
            width: 12
            height: 12
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = isDark ? "#e5e5e5" : "#303030"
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
                root.currentIndex = (root.currentIndex + 1) % root.configs.length
                root.configChanged(root.currentIndex, root.configs[root.currentIndex])
            }
        }
    }
}
