// QuartzMeshVerticesPane.qml — Quartz Composer Mesh Vertices Type inspector pane
// Nib: QuartzComposer.framework/QCMeshUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int verticesTypeIndex: 0

    readonly property var typeItems: ["Point Sprites", "Triangle Strips"]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cardPopupBg: dark ? "#3b3939" : "#e4e4e4"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color chevronInk: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 28; y: 11
        text: "Vertices Type"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 17; y: 23; width: 266; height: 48; radius: 10
        color: root.cardBg

        Item {
            x: 15; y: 13; width: 234; height: 20
            Rectangle { anchors.fill: parent; radius: 5; color: root.cardPopupBg }
            Text {
                x: 8; anchors.verticalCenter: parent.verticalCenter
                text: root.typeItems[root.verticesTypeIndex]
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelText
            }
            Canvas {
                id: vertChev
                width: 10; height: 14
                anchors.right: parent.right; anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                Connections {
                    target: root
                    function onDarkChanged() { vertChev.requestPaint() }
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
                onClicked: root.verticesTypeIndex = (root.verticesTypeIndex + 1) % root.typeItems.length
            }
        }
    }
}
