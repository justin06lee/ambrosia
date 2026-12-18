// SaveToBooksSheet.qml — macOS 26 Books Share Extension Save to Books sheet
// Nib: Books.app/BKShareViewController-view-468x272 (468x272)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 468
    implicitHeight: 272
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string heading: "Save to Books"
    property string statusText: "Preparing PDF..."
    signal cancelClicked()
    signal saveClicked()

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color sepColor: Theme.dark ? "#393939" : "#dddddd"
    readonly property color spinInk: Theme.dark ? "#5c5c5c" : "#b2b2b2"

    Text {
        x: 199.5; y: 13; width: 100; height: 17
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle { x: 0; y: 39.5; width: 468; height: 1; color: root.sepColor }
    Rectangle { x: 0; y: 76.5; width: 468; height: 1; color: root.sepColor }
    Rectangle { x: 0; y: 231.5; width: 468; height: 1; color: root.sepColor }

    // 8-blade progress spinner (20x20)
    Canvas {
        id: booksSpinner
        x: 13; y: 241.5; width: 20; height: 20
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.strokeStyle = root.spinInk
            ctx.lineWidth = 2.0
            ctx.lineCap = "round"
            var cx = 10, cy = 10
            for (var i = 0; i < 8; i++) {
                var a = i * Math.PI / 4
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 4.4, cy + Math.sin(a) * 4.4)
                ctx.lineTo(cx + Math.cos(a) * 8.4, cy + Math.sin(a) * 8.4)
                ctx.stroke()
            }
        }
        Connections {
            target: Theme
            function onDarkChanged() { booksSpinner.requestPaint() }
        }
    }

    Text {
        x: 37; y: 242; width: 110; height: 19
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 303; y: 239.5; width: 72; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 387; y: 239.5; width: 72; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Save"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.saveClicked()
        }
    }
}
