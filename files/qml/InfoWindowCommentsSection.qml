import QtQuick
import Ambrosia

// Finder Get Info Comments Section (Finder.app/InfoWindowCommentsView.nib, 265x75).
// Pixel-matched against macOS 27.3 Golden Gate Finder.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 265
    implicitHeight: 75
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property bool expanded: true
    property string commentsText: ""
    onCommentsTextChanged: if (commentsEdit.text !== commentsText) commentsEdit.text = commentsText

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color chevronColor: dk ? "#909090" : "#757575"
    readonly property color wellBorder: dk ? "#353535" : "#e5e5e5"
    readonly property color wellFill: dk ? "#1e1e1e" : "#ffffff"
    readonly property color ruleColor: dk ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Disclosure chevron (7, 3, 13x13)
    Canvas {
        x: 7
        y: 3
        width: 13
        height: 13
        property color ink: root.chevronColor
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = ink
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(4.6, 3.0)
            ctx.lineTo(8.4, 6.5)
            ctx.lineTo(4.6, 10.0)
            ctx.stroke()
        }
    }

    Text {
        x: 22
        y: 2.5
        height: 14
        text: "Comments:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.variableAxes: ({ "opsz": 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Comments text well (4, 24, 257x46)
    Rectangle {
        x: 4
        y: 24
        width: 257
        height: 46
        color: root.wellBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            color: root.wellFill
            clip: true

            TextEdit {
                id: commentsEdit
                anchors.fill: parent
                anchors.margins: 4
                text: root.commentsText
                onTextChanged: root.commentsText = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ "opsz": 11 })
                color: root.textPrimary
                wrapMode: TextEdit.WordWrap
                renderType: Text.NativeRendering
            }
        }
    }

    // Bottom separator rule (0, 73.5, 265x1)
    Rectangle {
        x: 0
        y: 73.5
        width: 265
        height: 1
        color: root.ruleColor
    }
}
