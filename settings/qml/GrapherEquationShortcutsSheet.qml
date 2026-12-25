import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 496
    implicitHeight: 312
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool useShortcutsWhenTyping: false
    signal shortcutsToggled(bool enabled)

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color panelBg: dark ? "#252525" : "#eeeeee"
    readonly property color panelBorder: dark ? "#404040" : "#e4e4e4"
    readonly property color ink: dark ? "#dddddd" : "#262626"
    readonly property color cbOff: dark ? "#343434" : "#dedede"
    readonly property color cbOn: dark ? "#434141" : "#dbdbdb"
    readonly property color cbTick: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Tab-view container box (20, 29, 456x241, r=6, dual 0.5pt outer/inner border)
    Rectangle {
        x: 20
        y: 29
        width: 456
        height: 241
        radius: 6
        color: root.panelBg
        border.width: 0.5
        border.color: root.panelBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 5.5
            color: root.panelBg
            border.width: 0.5
            border.color: root.dark ? "#313131" : "#ebebeb"
        }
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
                    if (!ctx) return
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
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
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

    onDarkChanged: shortTick.requestPaint()
}
