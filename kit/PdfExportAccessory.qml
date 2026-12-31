import QtQuick
import Ambrosia

// Shared macOS Export as PDF Save accessory, pixel-matched to macOS 27.3
// AppKit.framework NSPDFPanelAccessoryViewController.nib (178×81 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 178
    implicitHeight: 81
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string paperSize: "US Letter"
    property int orientation: 1 // 0 = Portrait, 1 = Landscape

    signal paperSizeClicked()

    readonly property color labelInk: dark ? "#dadada" : "#515151"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color segSelected: dark ? "#5a5959" : "#d6d6d6"
    readonly property color a11yRim: dark ? "#8e8c8a" : "#707070"
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"

    Text {
        x: 0; y: 15.5; width: 72; height: 16
        text: "Paper Size:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        id: paperPop
        x: 76; y: 11; width: 102; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.ComboBox
        Accessible.name: "Paper Size"
        Accessible.description: root.paperSize
        Keys.onSpacePressed: event => { root.paperSizeClicked(); event.accepted = true; }
        Keys.onReturnPressed: event => { root.paperSizeClicked(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.paperSizeClicked(); event.accepted = true; }
        Keys.onDownPressed: event => { root.paperSizeClicked(); event.accepted = true; }
        Rectangle { visible: paperPop.activeFocus; anchors.fill: parent; anchors.margins: -3; radius: paperPop.radius + 3; color: "transparent"; border.width: 2.5; border.color: root.focusRing }
        Text {
            x: 10.5; y: 0.5; width: parent.width - 28; height: 24
            text: root.paperSize
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 8
            y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 6.0); ctx.lineTo(6.0, 2.8); ctx.lineTo(9.2, 6.0)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.8, 9.4); ctx.lineTo(6.0, 12.6); ctx.lineTo(9.2, 9.4)
                ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.paperSizeClicked() }
    }

    Text {
        x: 0; y: 49; width: 73; height: 16
        text: "Orientation:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        id: orientSeg
        x: 76; y: 44.5; width: 64; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Grouping
        Accessible.name: "Orientation"
        Accessible.description: root.orientation === 0 ? "Portrait" : "Landscape"
        Keys.onLeftPressed: event => { root.orientation = 0; event.accepted = true; }
        Keys.onRightPressed: event => { root.orientation = 1; event.accepted = true; }
        Keys.onSpacePressed: event => { root.orientation = root.orientation === 0 ? 1 : 0; event.accepted = true; }
        Rectangle { visible: orientSeg.activeFocus; anchors.fill: parent; anchors.margins: -3; radius: orientSeg.radius + 3; color: "transparent"; border.width: 2.5; border.color: root.focusRing }

        Rectangle {
            x: root.orientation === 0 ? 0 : 32
            y: 0; width: 32; height: 24; radius: 7
            color: root.segSelected
        }

        // Portrait icon
        Canvas {
            x: 0; y: 0; width: 32; height: 24
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.fillStyle = ink
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                // Filled up-arrow triangle + stem
                ctx.beginPath()
                ctx.moveTo(10.5, 8.6); ctx.lineTo(8.3, 11.2); ctx.lineTo(12.7, 11.2)
                ctx.closePath()
                ctx.fill()
                ctx.beginPath()
                ctx.moveTo(10.5, 11.0); ctx.lineTo(10.5, 14.2)
                ctx.stroke()
                // Page rect
                ctx.beginPath()
                ctx.roundedRect(14.3, 5.2, 9.8, 12.6, 1.8, 1.8)
                ctx.stroke()
                // Person head + dome shoulders
                ctx.beginPath()
                ctx.arc(19.2, 9.6, 1.6, 0, Math.PI * 2)
                ctx.fill()
                ctx.beginPath()
                ctx.moveTo(16.0, 14.4)
                ctx.quadraticCurveTo(16.2, 12.0, 19.2, 12.0)
                ctx.quadraticCurveTo(22.2, 12.0, 22.4, 14.4)
                ctx.closePath()
                ctx.fill()
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.orientation = 0 }
        }

        // Landscape icon
        Canvas {
            x: 32; y: 0; width: 32; height: 24
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.fillStyle = ink
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                // Filled up-arrow triangle + stem
                ctx.beginPath()
                ctx.moveTo(10.5, 8.6); ctx.lineTo(8.3, 11.2); ctx.lineTo(12.7, 11.2)
                ctx.closePath()
                ctx.fill()
                ctx.beginPath()
                ctx.moveTo(10.5, 11.0); ctx.lineTo(10.5, 14.2)
                ctx.stroke()
                // Page rect
                ctx.beginPath()
                ctx.roundedRect(14.3, 5.2, 9.8, 12.6, 1.8, 1.8)
                ctx.stroke()
                // Sideways person (head left, dome shoulders right)
                ctx.beginPath()
                ctx.arc(17.5, 11.2, 1.6, 0, Math.PI * 2)
                ctx.fill()
                ctx.beginPath()
                ctx.moveTo(22.5, 8.2)
                ctx.quadraticCurveTo(20.1, 8.4, 20.1, 11.2)
                ctx.quadraticCurveTo(20.1, 14.0, 22.5, 14.2)
                ctx.closePath()
                ctx.fill()
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.orientation = 1 }
        }
    }
}
