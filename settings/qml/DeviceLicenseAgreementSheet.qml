// DeviceLicenseAgreementSheet.qml — Software License Agreement sheet with scrollable document and acceptance checkbox
// Reference: macOS 26 DeviceEULAViewController-view-470x475 (470x475)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 470
    implicitHeight: 475
    width: implicitWidth
    height: implicitHeight

    property string titleText: "iPad Software License Agreement"
    property string subtitleText: "Review and accept the terms of the iPad Software License Agreement before using your new iPad."
    property string documentText: ""
    property bool agreed: true

    signal cancelled()
    signal saveRequested()
    signal continued()

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color checkTextColor: dark ? "#dddddd" : "#262626"
    readonly property color sepColor: dark ? "#393939" : "#dddddd"
    readonly property color checkedBoxColor: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color uncheckedBoxColor: dark ? "#343434" : "#dedede"
    readonly property color checkMarkColor: dark ? "#e1e1e1" : "#202020"
    readonly property color buttonBg: dark ? "#303030" : "#e3e3e3"
    readonly property color buttonText: dark ? "#dfdfdf" : "#232323"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 40
        y: 25
        width: 390
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 22
        color: root.textColor
    }

    Text {
        x: 40
        y: 65
        width: 400
        wrapMode: Text.WordWrap
        lineHeight: 1.28
        text: root.subtitleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }

    // Top rule
    Rectangle {
        x: 20
        y: 131.5
        width: 430
        height: 1
        color: root.sepColor
    }

    // Middle rule (sits behind the white document viewport at y=365.5..366.0)
    Rectangle {
        x: 20
        y: 365.5
        width: 430
        height: 1
        color: root.sepColor
    }

    // White license document viewport
    Rectangle {
        x: 50
        y: 133
        width: 370
        height: 233
        color: "#ffffff"
        clip: true

        Flickable {
            anchors.fill: parent
            anchors.margins: 12
            contentWidth: width
            contentHeight: docBody.implicitHeight

            Text {
                id: docBody
                width: parent.width
                wrapMode: Text.WordWrap
                text: root.documentText
                font.family: Theme.uiFont
                font.pixelSize: 12
                color: "#1d1d1d"
            }
        }
    }

    // Acceptance checkbox
    Rectangle {
        x: 48
        y: 387
        width: 16
        height: 16
        radius: 4
        color: root.agreed ? root.checkedBoxColor : root.uncheckedBoxColor

        Canvas {
            id: agreeCheck
            anchors.fill: parent
            visible: root.agreed
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.checkMarkColor
                ctx.lineWidth = 1.9
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.6, 8.2)
                ctx.lineTo(6.6, 11.4)
                ctx.lineTo(12.4, 4.6)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { agreeCheck.requestPaint() }
                function onAgreedChanged() { agreeCheck.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.agreed = !root.agreed
        }
    }

    Text {
        x: 71
        y: 387
        text: "I have read and agree to the Terms and Conditions."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.checkTextColor

        MouseArea {
            anchors.fill: parent
            onClicked: root.agreed = !root.agreed
        }
    }

    // Bottom rule
    Rectangle {
        x: 40
        y: 409.5
        width: 390
        height: 1
        color: root.sepColor
    }

    // Cancel / Save / Continue buttons
    Rectangle {
        x: 40
        y: 431
        width: 66
        height: 24
        radius: 6
        color: root.buttonBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 114
        y: 431
        width: 66
        height: 24
        radius: 6
        color: root.buttonBg

        Text {
            anchors.centerIn: parent
            text: "Save"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.saveRequested()
        }
    }

    Rectangle {
        x: 351.5
        y: 431
        width: 78.5
        height: 24
        radius: 6
        color: root.buttonBg

        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonText
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.agreed
            onClicked: root.continued()
        }
    }
}
