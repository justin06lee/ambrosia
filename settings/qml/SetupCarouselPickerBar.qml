// SetupCarouselPickerBar.qml — macOS 27.3 Internet Accounts / Setup horizontal carousel picker
// Nib: IASUtilities.framework/IASPickerViewController.nib (670x160)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 670
    implicitHeight: 160
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    signal previousClicked()
    signal nextClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color stageFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color arrowColor: dark ? "#9c9b9b" : "#7f7f7f"

    color: bgColor

    // Center collection stage
    Rectangle {
        x: 49; y: 0; width: 572; height: 160
        color: root.stageFill
    }

    // Left circular arrow button
    Canvas {
        id: leftBtn
        x: 3; y: 70.5; width: 26; height: 25.5
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.arrowColor
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.arc(13.0, 12.75, 10.2, 0, Math.PI * 2)
            ctx.stroke()

            ctx.beginPath()
            ctx.moveTo(17.5, 12.75)
            ctx.lineTo(8.8, 12.75)
            ctx.moveTo(12.2, 9.2)
            ctx.lineTo(8.6, 12.75)
            ctx.lineTo(12.2, 16.3)
            ctx.stroke()
        }
        Connections { target: root; function onDarkChanged() { leftBtn.requestPaint() } }
        MouseArea {
            anchors.fill: parent
            onClicked: root.previousClicked()
        }
    }

    // Right circular arrow button
    Canvas {
        id: rightBtn
        x: 641; y: 67.5; width: 26; height: 25.5
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.arrowColor
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.arc(13.0, 12.75, 10.2, 0, Math.PI * 2)
            ctx.stroke()

            ctx.beginPath()
            ctx.moveTo(8.5, 12.75)
            ctx.lineTo(17.2, 12.75)
            ctx.moveTo(13.8, 9.2)
            ctx.lineTo(17.4, 12.75)
            ctx.lineTo(13.8, 16.3)
            ctx.stroke()
        }
        Connections { target: root; function onDarkChanged() { rightBtn.requestPaint() } }
        MouseArea {
            anchors.fill: parent
            onClicked: root.nextClicked()
        }
    }
}
