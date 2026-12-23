import QtQuick
import Ambrosia

// Mail Draft Diagnostic / Sysdiagnose confirmation sheet, pixel-matched to
// macOS 27.3 Mail's ReportBugWindowController.nib (400×164 pt).
Rectangle {
    id: root

    implicitWidth: 400
    implicitHeight: 164
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string promptText: "If you click continue, the next sysdiagnose performed will\ncontain all content that has ever been inserted into or\nremoved from this draft. Would you like to continue?"
    property bool enableObfuscation: false

    signal cancelled()
    signal saveEditingDataOnly()
    signal continued()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e5e5e5" : "#303030"
    readonly property color checkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color checkOnTick: dark ? "#e3e2e2" : "#212121"

    Text {
        x: 20; y: 21; width: 360
        text: root.promptText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        lineHeight: 1.05
    }

    Item {
        x: 244; y: 88; width: 145; height: 16
        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.enableObfuscation ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: root.enableObfuscation
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tick; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0; height: 16; text: "Enable obfuscation"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.enableObfuscation = !root.enableObfuscation }
    }

    // Cancel (x=14, y=123, 82×24, r=7)
    Rectangle {
        x: 14; y: 123; width: 82; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }

    // Save editing data only (x=117, y=123, 174×24, r=7)
    Rectangle {
        x: 117; y: 123; width: 174; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Save editing data only"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.saveEditingDataOnly() }
    }

    // Continue (x=291, y=123, 95×24, r=7)
    Rectangle {
        x: 291; y: 123; width: 95; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Continue"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continued() }
    }
}
