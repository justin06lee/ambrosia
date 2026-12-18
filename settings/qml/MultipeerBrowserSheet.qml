// MultipeerBrowserSheet — macOS 26 MCBrowserViewController-view-478x369
// Multipeer Connectivity nearby peer browser with white list box, Searching... spinner, Cancel, and Done.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 369
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string statusText: "Searching..."
    signal cancelled()
    signal accepted()

    onIsDarkChanged: mcSpin.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 20; y: 45; width: 438; height: 260
        color: "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#353535" : "#e5e5e5"
    }

    // 16x16 8-spoke progress spinner
    Canvas {
        id: mcSpin
        x: 20; y: 331; width: 16; height: 16
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var cols = root.isDark
                ? ["#5c5c5c", "#252525", "#2d2d2d", "#353535", "#3d3d3d", "#454545", "#4d4d4d", "#545454"]
                : ["#b2b2b2", "#eeeeee", "#e6e6e6", "#dddddd", "#d4d4d4", "#cccccc", "#c3c3c3", "#bbbbbb"]
            ctx.lineCap = "round"
            ctx.lineWidth = 1.6
            for (var i = 0; i < 8; i++) {
                var ang = -Math.PI / 2 + i * (Math.PI / 4)
                ctx.strokeStyle = cols[i]
                ctx.beginPath()
                ctx.moveTo(8 + Math.cos(ang) * 3.5, 8 + Math.sin(ang) * 3.5)
                ctx.lineTo(8 + Math.cos(ang) * 6.8, 8 + Math.sin(ang) * 6.8)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 44; y: 331.5
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
    }

    Rectangle {
        x: 304; y: 325; width: 71; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 387; y: 325; width: 71; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"
        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
