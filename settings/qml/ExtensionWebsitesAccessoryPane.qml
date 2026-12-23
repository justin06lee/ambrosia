// ExtensionWebsitesAccessoryPane.qml — macOS 27.3 Web extension requested websites disclosure accessory pane
// Nib: Safari.framework/ExtensionsAlertControllerAccessoryView-view-480x248 (480x248)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 248
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool expanded: false
    property var websites: []

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color discInk: dark ? "#989898" : "#787878"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Item {
        x: 0; y: 0; width: 160; height: 16
        Canvas {
            id: extDisc
            x: 0; y: 2; width: 13; height: 12
            Connections {
                target: root
                function onDarkChanged() { extDisc.requestPaint() }
                function onExpandedChanged() { extDisc.requestPaint() }
            }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.discInk
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                if (root.expanded) {
                    ctx.moveTo(2.5, 4.0); ctx.lineTo(6.5, 8.0); ctx.lineTo(10.5, 4.0)
                } else {
                    ctx.moveTo(5.0, 2.0); ctx.lineTo(9.0, 6.0); ctx.lineTo(5.0, 10.0)
                }
                ctx.stroke()
            }
        }
        Text {
            x: 21; y: 0
            text: "Websites Requested"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
        }
        MouseArea { anchors.fill: parent; onClicked: root.expanded = !root.expanded }
    }
}
