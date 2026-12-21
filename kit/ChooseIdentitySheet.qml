import QtQuick
import Ambrosia

// Shared macOS Choose Identity sheet, pixel-matched to macOS 27.3
// SecurityInterface.framework ChooseIdentityPanel.nib (535×496 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 535
    implicitHeight: 496
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool showIcon: true
    property string heading: ""
    property string message: ""
    property bool showingCertificate: true

    signal helpClicked()
    signal toggleCertificateClicked()
    signal cancelClicked()
    signal chooseClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color boxBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"

    Canvas {
        visible: root.showIcon
        x: 16; y: 9; width: 64; height: 64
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

    Text { x: 106; y: 9; width: 413; height: 15; text: root.heading; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Bold }
    Text { x: 106; y: 29; width: 413; height: 55; text: root.message; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; wrapMode: Text.WordWrap }

    Rectangle {
        x: 16; y: 92; width: 503; height: 102
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
    }

    Text {
        x: 17; y: 213; width: 200; height: 14
        text: "Certificate Information:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 17; y: 230; width: 501; height: 197
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
    }

    Rectangle {
        x: 18; y: 457; width: 24; height: 24; radius: 12
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Normal; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 106; y: 457; width: 119; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: root.showingCertificate ? "Hide Certificate" : "Show Certificate"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.toggleCertificateClicked() }
    }

    Rectangle {
        x: 366; y: 457; width: 70.5; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 448.5; y: 457; width: 70.5; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Choose"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.chooseClicked() }
    }
}
