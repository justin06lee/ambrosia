// macOS 27.3 Golden Gate AirPort Utility extend Wi-Fi network picker row (StepByStepNSViewController_ExtendWiredOrWireless-view-636x30).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 636
    implicitHeight: 30

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property string labelText: "Wi-Fi Network:"
    property var networks: []
    property int currentIndex: -1
    signal selectionChanged(int index)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0
        y: 6.5
        width: 244
        text: root.labelText
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#e5e5e5" : "#262626"
        font.letterSpacing: Theme.trackingFor(13)
    }

    Rectangle {
        id: pill
        x: 247
        y: 4
        width: 228
        height: 24
        radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            visible: root.currentIndex >= 0 && root.currentIndex < root.networks.length
            x: 8
            width: parent.width - 26
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: (root.currentIndex >= 0 && root.currentIndex < root.networks.length) ? root.networks[root.currentIndex] : ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e5e5e5" : "#303030"
            font.letterSpacing: Theme.trackingFor(13)
        }

        Canvas {
            id: chevCanvas
            x: parent.width - 18
            y: 4
            width: 14
            height: 16
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#e5e5e5" : "#303030"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.0)
                ctx.lineTo(6.5, 3.0)
                ctx.lineTo(9.5, 6.0)
                ctx.moveTo(3.5, 10.0)
                ctx.lineTo(6.5, 13.0)
                ctx.lineTo(9.5, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.networks.length > 0) {
                    root.currentIndex = (root.currentIndex + 1) % root.networks.length
                    root.selectionChanged(root.currentIndex)
                }
            }
        }
    }
}
