import QtQuick
import Ambrosia

// Mail Account Info sheet container, pixel-matched to macOS 27.3
// Mail.app AccountInfo.nib (591×372 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 591
    implicitHeight: 372
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string accountName: "<do not localize>"
    signal accountClicked()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color tabBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color tabBorder: dark ? "#454343" : "#ececec"
    readonly property color tabInnerBorder: dark ? "#363434" : "#f4f4f4"

    // Account selector row (162.5,20 label & 224.5,16 201×24 popup)
    Text {
        x: 162.5; y: 20; width: 56; height: 16
        horizontalAlignment: Text.AlignRight
        text: "Account:"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
    Rectangle {
        x: 224.5; y: 16; width: 201; height: 24; radius: 7
        color: popMa.pressed ? root.popPressed : root.popFill
        Text {
            x: 12; anchors.verticalCenter: parent.verticalCenter
            text: root.accountName
            color: root.ctrlInk
            font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        Canvas {
            x: parent.width - 20; y: 5; width: 14; height: 14
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2)
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8)
                ctx.stroke()
            }
        }
        MouseArea { id: popMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.accountClicked() }
    }

    // TabView bordered card (20,69 551×283, r=6, 0.5pt outer + 0.5pt inner rim)
    Rectangle {
        x: 20; y: 69; width: 551; height: 283; radius: 6
        color: root.tabBg
        border.width: 0.5; border.color: root.tabBorder
        Rectangle {
            anchors.fill: parent; anchors.margins: 0.5; radius: 5.5
            color: root.tabBg
            border.width: 0.5; border.color: root.tabInnerBorder
        }
    }

    // Centered top tab segmented pill (146.5,57.5 298.5×24, r=7)
    Rectangle {
        x: 146.5; y: 57.5; width: 298.5; height: 24; radius: 7
        color: root.ground
    }
}
