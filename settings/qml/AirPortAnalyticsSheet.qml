import QtQuick
import Ambrosia

// AirPort Utility Analytics & Diagnostics Sheet (AUDiagsAndUsageViewController.nib, 520x377).
// Pixel-matched against macOS 27.3 Golden Gate AirPort Utility.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 520
    implicitHeight: 377
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string heading: "AirPort Analytics"
    property string introText: "< TEXT >"
    property bool sendAnalytics: false
    property string dataHeading: "AirPort analytics data"
    property string emptyMessage: "No Information has been collected"
    property string footerNote: "This data will not be sent to Apple."
    property string privacyLinkText: "<LINK GOES HERE>"
    property bool saveEnabled: false

    signal cancelled()
    signal saved()
    signal privacyLinkClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color textDisabled: dk ? "#6a6969" : "#b8b8b8"
    readonly property color ruleColor: dk ? "#3f3d3d" : "#e5e5e5"
    readonly property color chkOff: dk ? "#393838" : "#e6e6e6"
    readonly property color chkOn: "#017aff"
    readonly property color wellFill: dk ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dk ? "#353535" : "#e5e5e5"
    readonly property color btnFill: dk ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dk ? "#444242" : "#dadada"
    readonly property color btnDisabled: dk ? "#2d2b2b" : "#f5f5f5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 480
        height: 16
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Horizontal rule (x=12, y=43.5, w=496, h=1)
    Rectangle {
        x: 12
        y: 43.5
        width: 496
        height: 1
        color: root.ruleColor
    }

    Text {
        x: 20
        y: 53
        width: 480
        height: 16
        text: root.introText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Checkbox: Send analytics data to Apple (x=20, y=77)
    Item {
        x: 20
        y: 77
        width: 480
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.sendAnalytics ? root.chkOn : root.chkOff

            Canvas {
                anchors.fill: parent
                visible: root.sendAnalytics
                property bool dark: root.dk
                onDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = "#ffffff"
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
            text: "Send analytics data to Apple"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.sendAnalytics = !root.sendAnalytics
                root.saveEnabled = true
            }
        }
    }

    Text {
        x: 20
        y: 101
        width: 480
        height: 16
        text: root.dataHeading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Analytics data well (x=20, y=125, w=480, h=166)
    Rectangle {
        x: 20
        y: 125
        width: 480
        height: 166
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder

        Text {
            x: 132
            y: 75
            width: 216
            height: 16
            text: root.emptyMessage
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }
    }

    Text {
        x: 18
        y: 299
        width: 484
        height: 14
        text: root.footerNote
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 338
        width: 328
        height: 14
        text: root.privacyLinkText
        textFormat: Text.PlainText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.privacyLinkClicked()
        }
    }

    Rectangle {
        x: 356
        y: 333
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 434
        y: 333
        width: 66
        height: 24
        radius: 6
        color: !root.saveEnabled ? root.btnDisabled
            : (saveMa.pressed ? root.btnPressed : root.btnFill)

        Text {
            anchors.centerIn: parent
            text: "Save"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.saveEnabled ? root.textControl : root.textDisabled
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: saveMa
            anchors.fill: parent
            enabled: root.saveEnabled
            onClicked: root.saved()
        }
    }
}
