// SaveToBooksSheet.qml — macOS 27.3 Books Share Extension Save to Books sheet
// Nib: Books.app/BKShareViewController-view-468x272 (468x272)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 468
    implicitHeight: 272
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string heading: "Save to Books"
    property string statusText: "Preparing PDF..."
    signal cancelClicked()
    signal saveClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color spinInk: dark ? "#605f5f" : "#b9b9b9"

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
            if (!ctx) return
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
            target: root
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
