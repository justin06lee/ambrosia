// QuartzMeshCreatorPane.qml — Quartz Composer Mesh Creator inspector pane
// Nib: QuartzComposer.framework/QCMeshCreatorUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int drawingMode: 0

    readonly property var modeItems: ["Triangle Strip", "Line Strip", "Point Sprite", "Volume"]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color winPopupBg: dark ? "#353333" : "#ebebeb"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color chevronInk: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 17; y: 24
        text: "Drawing Mode:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Item {
        x: 112; y: 24; width: 171; height: 20
        Rectangle { anchors.fill: parent; radius: 5; color: root.winPopupBg }
        Text {
            x: 8; anchors.verticalCenter: parent.verticalCenter
            text: root.modeItems[root.drawingMode]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
        Canvas {
            id: drawChev
            width: 10; height: 14
            anchors.right: parent.right; anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            Connections {
                target: root
                function onDarkChanged() { drawChev.requestPaint() }
            }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevronInk
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 5.4); ctx.lineTo(5.0, 2.8); ctx.lineTo(7.6, 5.4)
                ctx.moveTo(2.4, 8.6); ctx.lineTo(5.0, 11.2); ctx.lineTo(7.6, 8.6)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.drawingMode = (root.drawingMode + 1) % root.modeItems.length
        }
    }

    Rectangle {
        x: 17; y: 47; width: 266; height: 74; radius: 10
        color: root.cardBg
        Text {
            x: 12; y: 12; width: 238
            text: "The drawing mode describes how the vertices are interpreted when drawn in the Mesh Renderer patch."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.labelBold
        }
    }
}
