import QtQuick
import Ambrosia

// macOS 26 Device Test Mode Pane — pixel-matched to DeviceModeTestViewController-view-480x272 (480x272pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string heading: "Test Mode View"
    property var tests: ["Choose Test...", "Hardware Diagnostics", "Sync Verification", "Storage Benchmark"]
    property int currentIndex: 0
    signal testChanged(int index, string name)

    width: 480
    height: 272
    implicitWidth: 480
    implicitHeight: 272
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 132.5
        y: 105.5
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 24
        font.weight: Font.Normal
        color: root.dark ? "#ffffff" : "#000000"
    }

    Rectangle {
        id: popupBtn
        x: 130.5
        y: 143
        width: 219
        height: 24
        radius: 6
        color: popupArea.pressed
            ? (root.dark ? "#3c3c3c" : "#d6d6d6")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            x: 11.5
            anchors.verticalCenter: parent.verticalCenter
            text: root.tests[root.currentIndex] || "Choose Test..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dfdfdf" : "#232323"
        }

        Canvas {
            id: popupChevron
            x: 201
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
            id: popupArea
            anchors.fill: parent
            onClicked: {
                root.currentIndex = (root.currentIndex + 1) % root.tests.length
                root.testChanged(root.currentIndex, root.tests[root.currentIndex])
            }
        }
    }
}
