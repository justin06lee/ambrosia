import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate ScreenSharing.framework/SSFileTransferTableCellView.nib (301x53).
Item {
    id: root
    implicitWidth: 301
    implicitHeight: 53
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "DO NOT LOCALIZE: text field"
    property string subtitleText: "DO NOT LOCALIZE: lower text field"
    signal cancelTransfer()
    signal revealTransfer()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color inkSecondary: dark ? "#828181" : "#919191"
    readonly property color badgeFill: dark ? "#9c9b9b" : "#7f7f7f"
    readonly property color badgeCut: dark ? "#242222" : "#ffffff"

    onDarkChanged: {
        docCanvas.requestPaint()
        stopCanvas.requestPaint()
        revealCanvas.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia stacked document sheet emblem (32x32).
    Canvas {
        id: docCanvas
        x: 18; y: 11; width: 32; height: 32
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            // Back sheet
            ctx.fillStyle = "#e6e6e6"
            ctx.beginPath()
            ctx.roundedRect(3, 3, 22, 28, 2, 2)
            ctx.fill()
            // Front sheet
            ctx.fillStyle = "#f4f4f4"
            ctx.beginPath()
            ctx.moveTo(7, 1); ctx.lineTo(22, 1); ctx.lineTo(29, 8)
            ctx.lineTo(29, 27); ctx.quadraticCurveTo(29, 29, 27, 29)
            ctx.lineTo(9, 29); ctx.quadraticCurveTo(7, 29, 7, 27); ctx.closePath()
            ctx.fill()
            // Folded corner
            ctx.fillStyle = "#d9d9d9"
            ctx.beginPath()
            ctx.moveTo(22, 1); ctx.lineTo(22, 8); ctx.lineTo(29, 8); ctx.closePath()
            ctx.fill()
        }
    }

    Text {
        x: 58; y: 6; width: 175; height: 14
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 58; y: 36; width: 175; height: 11
        text: root.subtitleText
        color: root.inkSecondary
        font.family: Theme.uiFont
        font.pixelSize: 9
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Stop (x) circular badge button
    Canvas {
        id: stopCanvas
        x: 250.5; y: 19.5; width: 13; height: 13
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.badgeFill
            ctx.beginPath()
            ctx.arc(6.5, 6.5, 6.2, 0, Math.PI * 2)
            ctx.fill()
            ctx.strokeStyle = root.badgeCut
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(4.2, 4.2); ctx.lineTo(8.8, 8.8)
            ctx.moveTo(8.8, 4.2); ctx.lineTo(4.2, 8.8)
            ctx.stroke()
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelTransfer() }
    }

    // Reveal (magnifying glass) circular badge button
    Canvas {
        id: revealCanvas
        x: 269.5; y: 19.5; width: 13; height: 13
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.badgeFill
            ctx.beginPath()
            ctx.arc(6.5, 6.5, 6.2, 0, Math.PI * 2)
            ctx.fill()
            ctx.strokeStyle = root.badgeCut
            ctx.lineWidth = 1.25
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.arc(5.8, 5.8, 2.4, 0, Math.PI * 2)
            ctx.moveTo(7.7, 7.7); ctx.lineTo(9.5, 9.5)
            ctx.stroke()
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.revealTransfer() }
    }
}
