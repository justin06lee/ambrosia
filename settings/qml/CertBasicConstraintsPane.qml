import QtQuick
import Ambrosia

// Certificate Assistant Basic Constraints Extension Pane (BasicConstraintsExt.nib, 418x325).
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
    property bool includeExtension: false
    property bool useAsCa: false
    property bool pathLengthPresent: false
    property string pathLengthText: ""

    signal learnMoreClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"
    readonly property color chkOff: dk ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dk ? "#434141" : "#dbdbdb"
    readonly property color btnFill: dk ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 16
        y: 11
        width: 385
        height: 16
        text: root.introText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 48
        y: 111
        width: 140.5
        height: 13
        text: "(Extension is always critical)"
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ opsz: 10 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Repeater {
        model: [
            { x: 20, y: 86,  w: 250, label: "Include Basic Constraints Extension",           key: "includeExtension" },
            { x: 47, y: 131, w: 300, label: "Use this certificate as a certificate authority", key: "useAsCa" },
            { x: 47, y: 157, w: 230, label: "Path Length Constraint Present",                key: "pathLengthPresent" }
        ]

        Item {
            x: modelData.x
            y: modelData.y
            width: modelData.w
            height: 16
            readonly property bool checked: root[modelData.key]

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 4.5
                color: parent.checked ? root.chkOn : root.chkOff

                Canvas {
                    anchors.fill: parent
                    visible: parent.parent.checked
                    property bool dark: root.dk
                    onDarkChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        if (!ctx) return
                        ctx.reset()
                        ctx.strokeStyle = root.dk ? "#e7e7e7" : "#2c2c2c"
                        ctx.lineWidth = 1.7
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 5.0)
                        ctx.stroke()
                    }
                }
            }

            Text {
                x: 22
                y: 0
                height: 16
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.textPrimary
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root[modelData.key] = !root[modelData.key]
            }
        }
    }

    Text {
        x: 120
        y: 184
        width: 79
        height: 16
        text: "Path Length:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 204
        y: 179
        width: 152
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.pathLengthText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            clip: true
            onTextEdited: root.pathLengthText = text
        }
    }

    Rectangle {
        x: 16
        y: 281
        width: 103
        height: 24
        radius: 6
        color: lmMa.pressed ? root.btnPressed : root.btnFill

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
