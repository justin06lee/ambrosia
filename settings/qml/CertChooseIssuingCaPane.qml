import QtQuick
import Ambrosia

// Certificate Assistant Choose Issuing CA Pane (ChooseIssuingCA.nib, 418x325).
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
    property var issuingCas: ["Let me choose", "Default CA"]
    property int issuingCaIndex: 0
    property bool makeDefaultEnabled: false
    property bool makeDefaultChecked: false
    property bool overrideDefaults: false

    signal learnMoreClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color textDisabled: dk ? "#6a6969" : "#b8b8b8"
    readonly property color chkOff: dk ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dk ? "#434141" : "#dbdbdb"
    readonly property color chkDisabled: dk ? "#2f2d2d" : "#f2f2f2"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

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
        x: 31
        y: 134
        width: 70
        height: 16
        text: "Issuing CA:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 107
        y: 130
        width: 284
        height: 24
        radius: 6
        color: caMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 12
            width: parent.width - 29
            anchors.verticalCenter: parent.verticalCenter
            text: root.issuingCas[root.issuingCaIndex] || ""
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
            id: caMa
            anchors.fill: parent
            onClicked: root.issuingCaIndex = (root.issuingCaIndex + 1) % root.issuingCas.length
        }
    }

    // Disabled checkbox: Make this CA the default (x=107, y=167)
    Item {
        x: 107
        y: 167
        width: 185
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: !root.makeDefaultEnabled ? root.chkDisabled
                : (root.makeDefaultChecked ? root.chkOn : root.chkOff)
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: "Make this CA the default"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.makeDefaultEnabled ? root.textPrimary : root.textDisabled
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.makeDefaultEnabled
            onClicked: root.makeDefaultChecked = !root.makeDefaultChecked
        }
    }

    // Enabled checkbox: Let me override defaults for this request (x=107, y=195)
    Item {
        x: 107
        y: 195
        width: 275
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.overrideDefaults ? root.chkOn : root.chkOff

            Canvas {
                anchors.fill: parent
                visible: root.overrideDefaults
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
            text: "Let me override defaults for this request"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.overrideDefaults = !root.overrideDefaults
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
