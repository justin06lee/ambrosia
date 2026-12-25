// macOS 27.3 Markup Signature Description row (AnnotationKit.framework/AKSignatureDescriptionView, 252x24).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 252
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var options: ["None", "Full Name", "Given Name", "Family Name", "Nickname", "Initials", "Custom\u2026"]
    property int currentIndex: 0
    signal optionChanged(int index)

    Text {
        x: 0.5
        y: 3.5
        text: "Description:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    // NSPopUpButton: x=81.5..252 (w=170.5), y=0..24 (h=24), r=6
    Rectangle {
        id: descPopup
        x: 81.5
        y: 0
        width: 170.5
        height: 24
        radius: 6
        color: popupMa.pressed
            ? (root.dark ? "#4c4b4b" : "#dedede")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            x: 12
            y: 3.5
            text: root.options[root.currentIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e5e5e5" : "#303030"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chevronCanvas
            x: 152
            y: 6
            width: 11
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e5e5e5" : "#303030"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.75)
                ctx.lineTo(5.0, 1.75)
                ctx.lineTo(8.0, 4.75)
                ctx.moveTo(2.0, 7.75)
                ctx.lineTo(5.0, 10.75)
                ctx.lineTo(8.0, 7.75)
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
                root.currentIndex = (root.currentIndex + 1) % root.options.length
                root.optionChanged(root.currentIndex)
            }
        }
    }
}
