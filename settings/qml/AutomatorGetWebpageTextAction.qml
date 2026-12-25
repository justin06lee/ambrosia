// macOS 27.3 Golden Gate Automator Get Text from Webpage action (GetWebpageText.nib 229x39).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 229
    implicitHeight: 39
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var formatOptions: ["Plain Text", "Rich Text"]
    property int formatIndex: 0
    signal formatChanged(int index)

    Text {
        x: 10
        y: 12.5
        text: "Get"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dark ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    // Small NSPopUpButton: x=37..134 (w=97), y=9..29 (h=20), r=5
    Rectangle {
        id: formatPopup
        x: 37
        y: 9
        width: 97
        height: 20
        radius: 5
        color: popupMa.pressed
            ? (root.dark ? "#454343" : "#dcdcdc")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            x: 10
            y: 3.5
            text: root.formatOptions[root.formatIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#e0e0e0" : "#242424"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chevronCanvas
            x: 81
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.5)
                ctx.lineTo(4.75, 1.75)
                ctx.lineTo(7.5, 4.5)
                ctx.moveTo(2.0, 7.5)
                ctx.lineTo(4.75, 10.25)
                ctx.lineTo(7.5, 7.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chevronCanvas.requestPaint() }
            }
        }

        MouseArea {
            id: popupMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.formatIndex = (root.formatIndex + 1) % root.formatOptions.length
                root.formatChanged(root.formatIndex)
            }
        }
    }

    Text {
        x: 142
        y: 12.5
        text: "from Webpage"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dark ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }
}
