import QtQuick
import Ambrosia

// Certificate Assistant Additional Certificate Info Pane (AdditionalCertInfo.nib, 418x337).
// Pixel-matched against macOS 27.3 Golden Gate Certificate Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 418
    implicitHeight: 337
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string introText: "Please specify some certificate information below:"
    property string serialNumber: ""
    property string validityDays: ""
    property string validFromText: ""
    property string validToText: ""
    property bool createCaWebsite: true
    property bool signInvitation: true
    property bool subOptionChecked: true
    property string subOptionLabel: "<DNL: set programmatically>"

    signal otherLocationClicked()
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

    // Serial Number & Validity Period rows
    Repeater {
        model: [
            { label: "Serial Number:",          y: 53, key: "serialNumber" },
            { label: "Validity Period (days):", y: 82, key: "validityDays" }
        ]

        Item {
            Text {
                x: 13
                y: modelData.y + 4
                width: 134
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
                x: 152
                y: modelData.y - 1
                width: 232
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

    // Valid From / Valid To readouts (11pt)
    Repeater {
        model: [
            { label: "Valid From:", y: 114, key: "validFromText" },
            { label: "Valid To:",   y: 135, key: "validToText" }
        ]

        Item {
            Text {
                x: 160
                y: modelData.y
                width: 61
                height: 14
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.textPrimary
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }

            Text {
                x: 229
                y: modelData.y
                width: 171
                height: 14
                text: root[modelData.key]
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.textPrimary
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }
        }
    }

    // Checkboxes: Create a CA web site:, Sign your invitation, sub-option
    Repeater {
        model: [
            { x: 153, y: 168, w: 160, label: "Create a CA web site:", key: "createCaWebsite" },
            { x: 153, y: 241, w: 150, label: "Sign your invitation",  key: "signInvitation" },
            { x: 176, y: 263, w: 220, label: root.subOptionLabel,     key: "subOptionChecked" }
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

    // Other Location... button (x=176, y=190, w=125.5, h=24)
    Rectangle {
        x: 176
        y: 190
        width: 125.5
        height: 24
        radius: 6
        color: locMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Other Location..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: locMa
            anchors.fill: parent
            onClicked: root.otherLocationClicked()
        }
    }

    // Learn More… button (x=16, y=293, w=103, h=24)
    Rectangle {
        x: 16
        y: 293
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
