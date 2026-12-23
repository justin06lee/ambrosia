import QtQuick
import Ambrosia

// macOS 27.3 Grapher.app Equation Palette sheet
// (Equation.nib -> Equation Palette, 496x312).
Item {
    id: root
    implicitWidth: 496
    implicitHeight: 312

    property bool dark: Theme.dark
    property bool useShortcutsWhenTyping: false

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color rimOuter: dark ? "#454343" : "#ececec"
    readonly property color rimInner: dark ? "#363434" : "#f4f4f4"
    readonly property color textControl: dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlOff: dark ? "#393838" : "#e6e6e6"
    readonly property color ctrlOn: dark ? "#434141" : "#dbdbdb"
    readonly property color ctrlMark: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Dual-rim NSTabView box (20, 29, 456x241)
    Rectangle {
        x: 20; y: 29; width: 456; height: 241; radius: 6
        color: root.rimOuter
        Rectangle {
            x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1; radius: 5.5
            color: root.rimInner
            Rectangle {
                x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1; radius: 5
                color: root.cardBg
            }
        }
    }

    // Top tab bar cutout pill (110, 19.5, 276.5x20)
    Rectangle {
        x: 110; y: 19.5; width: 276.5; height: 20; radius: 5
        color: root.bgColor
    }

    // Small checkbox: Use Shortcuts When Typing (166, 278)
    Item {
        x: 166; y: 278; width: 175; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.useShortcutsWhenTyping ? root.ctrlOn : root.ctrlOff
            Canvas {
                anchors.fill: parent
                visible: root.useShortcutsWhenTyping
                property color ink: root.ctrlMark
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(5.9, 9.8)
                    ctx.lineTo(10.6, 4.1)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 19; y: 0; height: 14
            text: "Use Shortcuts When Typing"
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.useShortcutsWhenTyping = !root.useShortcutsWhenTyping
        }
    }
}
