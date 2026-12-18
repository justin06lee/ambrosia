// macOS 26 System Settings Translation Languages download sheet (TranslationUI).
// Pixel-matched against macOS 26 LTUITranslationSheet-win-533x475 (533×479 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 533
    implicitHeight: 479
    width: implicitWidth
    height: implicitHeight

    property bool onDeviceMode: true

    signal privacyRequested()
    signal doneRequested()

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color chkFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color chkUnchecked: dark ? "#343434" : "#dedede"
    readonly property color chkMark: dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"

    onDarkChanged: chkCanvas.requestPaint()
    onOnDeviceModeChanged: chkCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 21
        text: "Languages available for download:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    // Downloadable languages list well (x:20 y:44 w:493 h:305)
    Rectangle {
        x: 20
        y: 44
        width: 493
        height: 305
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
    }

    // On-Device Mode checkbox (x:20 y:357 w:16 h:16)
    Rectangle {
        x: 20
        y: 357
        width: 16
        height: 16
        radius: 4
        color: root.onDeviceMode ? root.chkFill : root.chkUnchecked

        Canvas {
            id: chkCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                if (!root.onDeviceMode) return
                ctx.strokeStyle = root.chkMark.toString()
                ctx.lineWidth = 1.9
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.8, 8.2)
                ctx.lineTo(6.8, 11.4)
                ctx.lineTo(12.2, 4.4)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.onDeviceMode = !root.onDeviceMode
        }
    }

    Text {
        x: 42
        y: 358
        text: "On-Device Mode"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        MouseArea { anchors.fill: parent; onClicked: root.onDeviceMode = !root.onDeviceMode }
    }

    Text {
        x: 41
        y: 382
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        text: "Always translate offline using downloaded languages. Offline translations may not be as\naccurate as online translations. Siri and Safari will always process translations online."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    // Translation & Privacy... button (x:20 y:435 w:161 h:24)
    Rectangle {
        x: 20
        y: 435
        width: 161
        height: 24
        radius: 6
        color: privArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

        Text { anchors.centerIn: parent; text: "Translation & Privacy..."; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: privArea; anchors.fill: parent; onClicked: root.privacyRequested() }
    }

    // Done button (x:457 y:435 w:56 h:24)
    Rectangle {
        x: 457
        y: 435
        width: 56
        height: 24
        radius: 6
        color: doneArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

        Text { anchors.centerIn: parent; text: "Done"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: doneArea; anchors.fill: parent; onClicked: root.doneRequested() }
    }
}
