// macOS 27.3 Golden Gate Automator Get New Mail account scope row — pixel-matched to
// Get New Mail main.nib (267x39) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 267
    implicitHeight: 39
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string label: "For:"
    property var accounts: ["All Accounts", "iCloud", "Work", "Personal"]
    property int currentIndex: -1
    signal accountSelected(int index, string name)

    onDkChanged: chevronCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 10
        y: 13
        text: root.label
        color: root.dk ? "#e5e5e5" : "#262626"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 39
        y: 10
        width: 194
        height: 20
        radius: 5
        color: popArea.pressed
               ? (root.dk ? "#474646" : "#e2e2e2")
               : (root.dk ? "#3b3a3a" : "#efefef")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 28
            elide: Text.ElideRight
            text: (root.currentIndex >= 0 && root.currentIndex < root.accounts.length)
                ? (root.accounts[root.currentIndex] || "")
                : ""
            color: root.dk ? "#e5e5e5" : "#303030"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        Canvas {
            id: chevronCanvas
            x: parent.width - 17
            y: 4
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#d8d8d8" : "#303030"
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 4.4)
                ctx.lineTo(5.6, 1.8)
                ctx.lineTo(8.2, 4.4)
                ctx.moveTo(3.0, 7.6)
                ctx.lineTo(5.6, 10.2)
                ctx.lineTo(8.2, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popArea
            anchors.fill: parent
            onClicked: {
                root.currentIndex = (root.currentIndex + 1) % root.accounts.length
                root.accountSelected(root.currentIndex, root.accounts[root.currentIndex])
            }
        }
    }
}
