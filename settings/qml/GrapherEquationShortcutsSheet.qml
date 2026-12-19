import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 496
    implicitHeight: 312
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    property bool useShortcutsWhenTyping: false
    signal shortcutsToggled(bool enabled)

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color panelBg: dk ? "#252525" : "#eeeeee"
    readonly property color panelBorder: dk ? "#404040" : "#e4e4e4"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color cbOff: dk ? "#343434" : "#dedede"
    readonly property color cbOn: dk ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbTick: dk ? "#e1e1e1" : "#202020"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Tab-view container box (20, 29, 456x241, r=6, 0.5pt hairline border)
    Rectangle {
        x: 20
        y: 29
        width: 456
        height: 241
        radius: 6
        color: root.panelBg
        border.width: 0.5
        border.color: root.panelBorder
    }

    // Top recessed tab strip overlapping top border (110, 19, 276.5x20.5, r=6)
    Rectangle {
        x: 110
        y: 19
        width: 276.5
        height: 20.5
        radius: 6
        color: root.bg
    }

    // Small checkbox: Use Shortcuts When Typing (166, 278, 14x14)
    Item {
        x: 166
        y: 278
        width: 170
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 4
            color: root.useShortcutsWhenTyping ? root.cbOn : root.cbOff

            Canvas {
                id: shortTick
                anchors.fill: parent
                visible: root.useShortcutsWhenTyping
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.cbTick
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.6, 7.2)
                    ctx.lineTo(6.0, 9.7)
                    ctx.lineTo(10.4, 4.4)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 18.5
            y: 0
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Use Shortcuts When Typing"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.useShortcutsWhenTyping = !root.useShortcutsWhenTyping
                shortTick.requestPaint()
                root.shortcutsToggled(root.useShortcutsWhenTyping)
            }
        }
    }

    onDkChanged: shortTick.requestPaint()
}
