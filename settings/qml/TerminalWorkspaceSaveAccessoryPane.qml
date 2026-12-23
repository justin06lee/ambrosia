import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool restoreAllCommands: true
    property bool useWindowGroupOnStart: true

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#242424"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#424141" : "#dbdbdb"
    readonly property color chkMark: dark ? "#e3e2e2" : "#212121"

    implicitWidth: 402
    implicitHeight: 130

    Rectangle { anchors.fill: parent; color: root.groundColor }

    component WksCheck: Item {
        property string label: ""
        property bool checked: true
        signal toggled()
        x: 20; width: 320; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: parent.checked ? root.chkOnBg : root.chkOffBg
            Canvas {
                anchors.fill: parent; visible: parent.parent.checked
                property bool isDark: root.dark; onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chkMark; ctx.lineWidth = 1.9; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.7)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: -0.5; height: 17; verticalAlignment: Text.AlignVCenter
            text: parent.label; font.family: Theme.uiFont; font.pixelSize: 13; color: root.bodyInk
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.toggled() }
    }

    WksCheck { y: 20; label: "Restore all commands"; checked: root.restoreAllCommands; onToggled: root.restoreAllCommands = !root.restoreAllCommands }

    Text {
        x: 37; y: 44; width: 350; height: 44
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight; lineHeight: 14
        text: root.matchNib
            ? "Window groups automatically restore Remote Connections and\ncommands that are considered safe to run without confirmation.\nEnable this to restore all commands when opening this group."
            : "Window groups automatically restore Remote Connections and commands that are considered safe to run without confirmation. Enable this to restore all commands when opening this group."
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.primaryInk
    }

    WksCheck { y: 94; label: "Use window group when Terminal starts"; checked: root.useWindowGroupOnStart; onToggled: root.useWindowGroupOnStart = !root.useWindowGroupOnStart }
}
