import QtQuick
import Ambrosia

// Certificate Assistant Key Pair Attributes Pane (KeyPairAttributes.nib, 418x325).
// Pixel-matched against macOS 27.3 Golden Gate Certificate Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 418
    implicitHeight: 325
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string introText: "<DNL: set programmatically>"
    property var keySizes: ["2048 bits", "3072 bits", "4096 bits", "256 bits", "384 bits"]
    property int keySizeIndex: 0
    property var algorithms: ["ECC", "RSA"]
    property int algorithmIndex: 0

    signal learnMoreClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 16
        y: 11
        width: 389
        height: 16
        text: root.introText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Key Size row
    Text {
        x: 83
        y: 160
        width: 65
        height: 16
        text: "Key Size:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 154
        y: 156
        width: 170
        height: 24
        radius: 6
        color: ksMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 11.5
            width: parent.width - 28.5
            anchors.verticalCenter: parent.verticalCenter
            text: root.keySizes[root.keySizeIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            x: parent.width - 19
            y: 6.5
            width: 11
            height: 11
            property bool dark: root.dk
            onDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 4.2); ctx.lineTo(5.5, 1.1); ctx.lineTo(8.6, 4.2)
                ctx.moveTo(2.4, 6.8); ctx.lineTo(5.5, 9.9); ctx.lineTo(8.6, 6.8)
                ctx.stroke()
            }
        }

        MouseArea {
            id: ksMa
            anchors.fill: parent
            onClicked: root.keySizeIndex = (root.keySizeIndex + 1) % root.keySizes.length
        }
    }

    // Algorithm row
    Text {
        x: 83
        y: 191
        width: 65
        height: 16
        text: "Algorithm:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 154
        y: 187
        width: 170
        height: 24
        radius: 6
        color: algMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 11.5
            width: parent.width - 28.5
            anchors.verticalCenter: parent.verticalCenter
            text: root.algorithms[root.algorithmIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            x: parent.width - 19
            y: 6.5
            width: 11
            height: 11
            property bool dark: root.dk
            onDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 4.2); ctx.lineTo(5.5, 1.1); ctx.lineTo(8.6, 4.2)
                ctx.moveTo(2.4, 6.8); ctx.lineTo(5.5, 9.9); ctx.lineTo(8.6, 6.8)
                ctx.stroke()
            }
        }

        MouseArea {
            id: algMa
            anchors.fill: parent
            onClicked: root.algorithmIndex = (root.algorithmIndex + 1) % root.algorithms.length
        }
    }

    Rectangle {
        x: 16
        y: 281
        width: 103
        height: 24
        radius: 6
        color: lmMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Learn More…"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: lmMa
            anchors.fill: parent
            onClicked: root.learnMoreClicked()
        }
    }
}
