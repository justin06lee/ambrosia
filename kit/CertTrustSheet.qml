import QtQuick
import Ambrosia

// Shared macOS Certificate Trust sheet, pixel-matched to macOS 27.3
// SecurityInterface.framework CertTrustPanel.nib (587×440 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 587
    implicitHeight: 440
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#242222" : "#ffffff"

    property bool showIcon: true
    property bool activeControls: true
    property string heading: ""
    property string message: ""
    property bool alwaysTrust: false
    property bool showingCertificate: true

    signal helpClicked()
    signal toggleCertificateClicked()
    signal cancelClicked()
    signal continueClicked()

    readonly property color labelInk: Theme.dark ? "#e6e6e5" : "#262626"
    readonly property color ctrlFill: Theme.dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e5" : "#262626"
    readonly property color boxBorder: Theme.dark ? "#3e3e3e" : "#eaeaea"
    readonly property color boxFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color checkOffFill: Theme.dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: activeControls ? "#007aff" : (Theme.dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkOnTick: activeControls ? "#ffffff" : (Theme.dark ? "#e6e6e5" : "#262626")

    Canvas {
        visible: root.showIcon
        x: 16; y: 16; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.fillStyle = "#3ba9ea"
            ctx.beginPath()
            ctx.roundedRect(3, 9, 58, 45, 5, 5)
            ctx.fill()
            var g = ctx.createLinearGradient(0, 16, 0, 54)
            g.addColorStop(0, "#66c8fa")
            g.addColorStop(1, "#3ba7e8")
            ctx.fillStyle = g
            ctx.beginPath()
            ctx.roundedRect(3, 16, 58, 38, 5, 5)
            ctx.fill()
        }
    }

    Text { x: 94; y: 16; width: 472; height: 15; text: root.heading; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Bold }
    Text { x: 94; y: 39; width: 472; height: 59; text: root.message; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; wrapMode: Text.WordWrap }

    Item {
        x: 16; y: 128; width: 300; height: 14
        Rectangle {
            width: 14; height: 14; radius: 4
            color: root.alwaysTrust ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: root.alwaysTrust
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.2)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 19; y: 0; height: 14
            text: "Always trust these certificates"
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.alwaysTrust = !root.alwaysTrust }
    }

    Rectangle {
        x: 16; y: 150; width: 550; height: 98
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
    }

    Rectangle {
        x: 16; y: 257; width: 550; height: 131
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
    }

    Rectangle {
        x: 18; y: 401; width: 24; height: 24; radius: 12
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Normal; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 94; y: 401; width: 119; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: root.showingCertificate ? "Hide Certificate" : "Show Certificate"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.toggleCertificateClicked() }
    }

    Rectangle {
        x: 409.5; y: 401; width: 66; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 487.5; y: 401; width: 78.5; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Continue"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continueClicked() }
    }
}
