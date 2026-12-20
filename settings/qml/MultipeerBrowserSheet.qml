// MultipeerBrowserSheet — macOS 27.3 Golden Gate MultipeerConnectivity MCBrowserViewController.nib (478x369)
// Multipeer Connectivity nearby peer browser with header label, white list box, Searching... spinner, Cancel, and Done.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 369
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string headerText: "Label"
    property string statusText: "Searching..."
    signal cancelled()
    signal accepted()

    onDarkChanged: mcSpin.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 20; y: 20
        text: root.headerText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.dark ? "#e5e5e5" : "#242424"
    }

    Rectangle {
        x: 20; y: 45; width: 438; height: 260
        color: "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e9e9e9"
    }

    // 16x16 8-spoke progress spinner
    Canvas {
        id: mcSpin
        x: 20; y: 331; width: 16; height: 16
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var cols = root.dark
                ? ["#6d6c6c", "#2f2d2d", "#363434", "#3d3b3b", "#454444", "#4d4b4b", "#565454", "#656464"]
                : ["#c5c5c5", "#f5f5f5", "#f0f0f0", "#eaeaea", "#e3e3e3", "#dcdcdc", "#d5d5d5", "#cdcdcd"]
            ctx.lineCap = "round"
            ctx.lineWidth = 1.8
            for (var i = 0; i < 8; i++) {
                var ang = -Math.PI / 2 + i * (Math.PI / 4)
                ctx.strokeStyle = cols[i]
                ctx.beginPath()
                ctx.moveTo(8 + Math.cos(ang) * 4.4, 8 + Math.sin(ang) * 4.4)
                ctx.lineTo(8 + Math.cos(ang) * 7.1, 8 + Math.sin(ang) * 7.1)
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
        color: root.dark ? "#e5e5e5" : "#242424"
    }

    Rectangle {
        x: 304; y: 325; width: 71; height: 24; radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#242424"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 387; y: 325; width: 71; height: 24; radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"
        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#242424"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
