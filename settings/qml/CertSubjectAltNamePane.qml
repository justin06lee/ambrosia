import QtQuick
import Ambrosia

// Certificate Assistant Subject Alternate Name Extension Pane (SubjAltNameExt.nib, 418x327).
// Pixel-matched against macOS 27.3 Golden Gate Certificate Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 418
    implicitHeight: 327
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string introText: "<DNL: set programmatically>"
    property bool includeExtension: false
    property bool isCritical: false
    property string rfc822Name: ""
    property string uriValue: ""
    property string dnsName: ""
    property string ipAddress: ""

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
        height: 54
        text: root.introText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        wrapMode: Text.WordWrap
        renderType: Text.NativeRendering
    }

    Repeater {
        model: [
            { x: 20, y: 86,  w: 290, label: "Include Subject Alternate Name Extension", key: "includeExtension" },
            { x: 39, y: 114, w: 185, label: "This extension is critical",               key: "isCritical" }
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
        x: 37
        y: 141
        width: 109
        height: 16
        text: "Extension Values:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 154
        y: 141
        width: 186.5
        height: 16
        text: "(use a space between entries)"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Repeater {
        model: [
            { label: "rfc822Name:", y: 164, key: "rfc822Name" },
            { label: "URI:",        y: 193, key: "uriValue" },
            { label: "dNSName:",    y: 222, key: "dnsName" },
            { label: "iPAddress:",  y: 251, key: "ipAddress" }
        ]

        Item {
            Text {
                x: 64
                y: modelData.y + 4
                width: 82
                height: 16
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.textPrimary
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }

            Rectangle {
                x: 153
                y: modelData.y - 1
                width: 229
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
                    text: root[modelData.key]
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    color: root.textPrimary
                    clip: true
                    onTextEdited: root[modelData.key] = text
                }
            }
        }
    }

    Rectangle {
        x: 16
        y: 283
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
