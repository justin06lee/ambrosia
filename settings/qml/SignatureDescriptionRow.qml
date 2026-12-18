// macOS 26 Markup Signature Description row (AKSignatureDescriptionView-view-252x20).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 252
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property var options: ["None", "Initials", "Full Name", "Custom..."]
    property int currentIndex: 0
    signal optionChanged(int index)

    Text {
        x: 1
        y: 4
        text: "Description:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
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
            ? (root.dark ? "#3e3e3e" : "#d4d4d4")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            x: 12.5
            y: 4
            text: root.options[root.currentIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        Canvas {
            id: chevronCanvas
            x: 152
            y: 6
            width: 11
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#dfdfdf" : "#232323"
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
