// macOS 27.3 Print Fax Recipients row — pixel-matched to
// PrintingPrivate PMFaxInfo-view-478x48 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 48
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string recipientsText: ""

    signal contactsClicked()

    onDarkChanged: contactCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 13
        y: 1.5
        text: "Recipients"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    // Recipients text field (height 26 clipped at parent bottom y=48, matching Mac nib)
    Rectangle {
        x: 11
        y: 23
        width: 437
        height: 26
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.recipientsText
            onTextChanged: root.recipientsText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
            clip: true
        }
    }

    // Person-in-circle contacts picker button (13x13 at x=456, y=29.5)
    Item {
        x: 455
        y: 28.5
        width: 15
        height: 15

        Canvas {
            id: contactCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var fg = root.dark ? "#a8a8a8" : "#7b7b7b"
                ctx.strokeStyle = fg
                ctx.fillStyle = fg
                ctx.lineWidth = 1.15
                // Outer circle (cx=7.5, cy=7.5, r=5.9)
                ctx.beginPath()
                ctx.arc(7.5, 7.5, 5.9, 0, Math.PI * 2)
                ctx.stroke()
                // Clip interior for head & shoulders
                ctx.save()
                ctx.beginPath()
                ctx.arc(7.5, 7.5, 5.3, 0, Math.PI * 2)
                ctx.clip()
                // Head
                ctx.beginPath()
                ctx.arc(7.5, 5.7, 2.05, 0, Math.PI * 2)
                ctx.fill()
                // Shoulders arc
                ctx.beginPath()
                ctx.arc(7.5, 13.0, 4.3, Math.PI, Math.PI * 2)
                ctx.fill()
                ctx.restore()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.contactsClicked()
        }
    }
}
