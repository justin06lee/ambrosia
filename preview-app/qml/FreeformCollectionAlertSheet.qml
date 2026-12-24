import QtQuick
import Ambrosia

// Freeform Collection Alert Sheet (CRLMacCollectionAlertWindowController.nib, 480x206).
// Pixel-matched against macOS 27.3 Golden Gate Freeform.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 480
    implicitHeight: 206
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string heading: "<<Do not localize>>"
    property var items: []
    property string okLabel: "OK"

    signal accepted()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color tableBorder: dk ? "#353535" : "#e5e5e5"
    readonly property color rowEven: dk ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dk ? "#292929" : "#f4f5f5"
    readonly property color btnFill: dk ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia sky-blue folder emblem (64x64 at x=20, y=20)
    Canvas {
        id: folderEmblem
        x: 20
        y: 20
        width: 64
        height: 64
        property bool dark: root.dk
        onDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.save()
            // Back tab body
            var tabGrad = ctx.createLinearGradient(0, 8, 0, 26)
            tabGrad.addColorStop(0, "#63c8fa")
            tabGrad.addColorStop(1, "#3ba7eb")
            ctx.fillStyle = tabGrad
            ctx.beginPath()
            ctx.moveTo(6, 14)
            ctx.quadraticCurveTo(6, 9, 11, 9)
            ctx.lineTo(22, 9)
            ctx.quadraticCurveTo(25, 9, 27, 12)
            ctx.lineTo(29, 14)
            ctx.lineTo(54, 14)
            ctx.quadraticCurveTo(59, 14, 59, 19)
            ctx.lineTo(59, 24)
            ctx.lineTo(6, 24)
            ctx.closePath()
            ctx.fill()

            // Front rounded folder body
            var bodyGrad = ctx.createLinearGradient(0, 17, 0, 56)
            bodyGrad.addColorStop(0, "#6fd2ff")
            bodyGrad.addColorStop(0.5, "#50bdf4")
            bodyGrad.addColorStop(1, "#39a4e6")
            ctx.fillStyle = bodyGrad
            ctx.beginPath()
            ctx.roundedRect(5, 17, 54, 38, 6, 6)
            ctx.fill()

            // Crisp top sheen
            ctx.strokeStyle = "rgba(255,255,255,0.45)"
            ctx.lineWidth = 1
            ctx.beginPath()
            ctx.moveTo(9, 18)
            ctx.lineTo(55, 18)
            ctx.stroke()
            ctx.restore()
        }
    }

    Text {
        x: 92
        y: 20
        width: 370
        height: 16
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Bordered 6-row zebra list well (x=92, y=44, w=368, h=98 -> 6 rows x 16pt)
    Rectangle {
        x: 92
        y: 44
        width: 368
        height: 98
        color: root.rowEven
        border.width: 1
        border.color: root.tableBorder
        clip: true

        Item {
            anchors.fill: parent
            anchors.margins: 1
            clip: true

            Repeater {
                model: Math.max(6, root.items.length)

                Rectangle {
                    x: 0
                    y: index * 16
                    width: parent.width
                    height: 16
                    color: (index % 2 === 0) ? root.rowEven : root.rowOdd

                    Text {
                        visible: index < root.items.length
                        x: 6
                        width: parent.width - 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: index < root.items.length ? String(root.items[index]) : ""
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        font.variableAxes: ({ "opsz": 12 })
                        color: root.textPrimary
                        elide: Text.ElideRight
                        renderType: Text.NativeRendering
                    }
                }
            }
        }
    }

    Rectangle {
        x: 378
        y: 162
        width: 82
        height: 24
        radius: 6
        color: okMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.okLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
