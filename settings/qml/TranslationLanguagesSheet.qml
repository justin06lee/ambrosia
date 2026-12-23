// macOS 27.3 System Settings Translation Languages download sheet (TranslationUI).
// Pixel-matched against macOS 27.3 LTUITranslationSheet (533×479 pt) in Dark & Light.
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

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color chkTextColor: dark ? "#dedddd" : "#272727"
    readonly property color textColor: dark ? "#e0e0e0" : "#242424"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color chkFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkUnchecked: dark ? "#393838" : "#e6e6e6"
    readonly property color chkMark: dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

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
        color: root.labelColor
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
                if (!ctx) return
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
        color: root.chkTextColor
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
        color: root.labelColor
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
        color: privArea.pressed ? (root.dark ? "#434141" : "#dcdcdc") : root.btnFill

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
        color: doneArea.pressed ? (root.dark ? "#434141" : "#dcdcdc") : root.btnFill

        Text { anchors.centerIn: parent; text: "Done"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: doneArea; anchors.fill: parent; onClicked: root.doneRequested() }
    }
}
