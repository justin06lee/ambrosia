// macOS 27.3 Golden Gate Device Warranty Agreement sheet (AMPDevices DeviceWarrantyViewController.nib 470x475).
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 470
    implicitHeight: 475

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool matchNib: false

    property string deviceName: "iPad"
    property string titleText: deviceName + " Warranty Information"
    property string subtitleText: "Review and accept the terms of the " + deviceName + " Warranty Information before using your new " + deviceName + "."
    property string agreeText: "I have read and agree to the " + deviceName + " Warranty Information."
    property bool agreed: true

    signal cancelled()
    signal saveRequested()
    signal continued()

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: root.dark ? "#fbfbfb" : "#050505"
    readonly property color inkControl: root.dark ? "#e5e5e5" : "#222222"
    readonly property color ruleColor: root.dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color webFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color btnBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: root.dark ? "#464444" : "#dadada"
    readonly property color chkOnBg: root.dark ? "#424141" : "#dbdbdb"
    readonly property color chkOffBg: root.dark ? "#393838" : "#e6e6e6"
    readonly property color chkMark: root.dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Header title (x=38, y=24, 269.5x28, 24pt)
    Text {
        x: 38
        y: 23
        width: 394
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 24
        color: root.inkPrimary
    }

    // Subtitle (x=38, y=64, 390x38, 15pt, 2 lines)
    Text {
        x: 38
        y: 63
        width: 390
        wrapMode: Text.WordWrap
        text: root.subtitleText
        font.family: Theme.uiFont
        font.pixelSize: 15
        lineHeight: 19
        lineHeightMode: Text.FixedHeight
        color: root.inkPrimary
    }

    // Top horizontal rule (x=20, y=131.5, 430x1)
    Rectangle {
        x: 20
        y: 131.5
        width: 430
        height: 1
        color: root.ruleColor
    }

    // Warranty document well (WKWebView x=50, y=133, 370x233)
    Rectangle {
        x: 50
        y: 133
        width: 370
        height: 232.5
        color: root.webFill
    }

    // Middle horizontal rule (x=20, y=365.5, 430x1; top 0.5pt over WKWebView blends to #393939 in Dark)
    Rectangle {
        x: 20
        y: 365.5
        width: 430
        height: 1
        color: root.ruleColor
    }
    Rectangle {
        visible: root.dark
        x: 50
        y: 365.5
        width: 370
        height: 0.5
        color: "#393939"
    }

    // Agreement checkbox row (x=48, y=387, 356x16, 13pt)
    Item {
        x: 48
        y: 387
        width: 376
        height: 16

        Rectangle {
            id: chkBox
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.agreed ? root.chkOnBg : root.chkOffBg

            Canvas {
                anchors.fill: parent
                visible: root.agreed
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chkMark
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.1, 8.4)
                    ctx.lineTo(6.9, 11.4)
                    ctx.lineTo(12.0, 4.7)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { parent.requestPaint() }
                    function onAgreedChanged() { parent.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            verticalAlignment: Text.AlignVCenter
            text: root.agreeText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.inkControl
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.agreed = !root.agreed
        }
    }

    // Bottom horizontal rule (x=40, y=409.5, 390x1)
    Rectangle {
        x: 40
        y: 409.5
        width: 390
        height: 1
        color: root.ruleColor
    }

    // Cancel button (x=40, y=431, 66x24, r=6)
    Rectangle {
        x: 40
        y: 431
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPress : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.inkControl
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    // Save button (x=114, y=431, 66x24, r=6)
    Rectangle {
        x: 114
        y: 431
        width: 66
        height: 24
        radius: 6
        color: saveMa.pressed ? root.btnPress : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Save"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.inkControl
        }

        MouseArea {
            id: saveMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.saveRequested()
        }
    }

    // Continue button (x=351.5, y=431, 78.5x24, r=6)
    Rectangle {
        x: 351.5
        y: 431
        width: 78.5
        height: 24
        radius: 6
        color: contMa.pressed ? root.btnPress : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.inkControl
        }

        MouseArea {
            id: contMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.continued()
        }
    }
}
