import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 602
    implicitHeight: 774
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property bool canRemoveDevice: false

    signal addDeviceClicked()
    signal removeDeviceClicked()
    signal actionMenuClicked()

    readonly property color sidebarBg: dark ? "#1c1c1c" : "#fbfbfb"
    readonly property color detailBg: dark ? "#242222" : "#ffffff"
    readonly property color splitRule: dark ? "#0d0d0d" : "#c9c9c9"
    readonly property color footRule: dark ? "#383838" : "#e1e1e1"
    readonly property color iconColor: dark ? "#d8d8d8" : "#3a3a3a"
    readonly property color disabledIconColor: dark ? "#5d5d5d" : "#b8b8b8"

    // Left sidebar (0..300)
    Rectangle {
        x: 0
        y: 0
        width: 300
        height: parent.height
        color: root.sidebarBg
    }

    // 0.5pt split divider (x=300)
    Rectangle {
        x: 300
        y: 0
        width: 0.5
        height: parent.height
        color: root.splitRule
    }

    // Right detail pane (300.5..602)
    Rectangle {
        x: 300.5
        y: 0
        width: parent.width - 300.5
        height: parent.height
        color: root.detailBg
    }

    // Sidebar footer separator (y=743.5, h=1)
    Rectangle {
        x: 0
        y: 743.5
        width: 300
        height: 1
        color: root.footRule
    }

    // Footer + / - / gear-menu action bar (y=744..774)
    Item {
        x: 0
        y: 744
        width: 300
        height: 30

        // + icon (12, 8.5, 14x13)
        Canvas {
            id: plusIcon
            x: 12
            y: 8.5
            width: 14
            height: 13
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.iconColor
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(7.0, 1.5); ctx.lineTo(7.0, 11.5)
                ctx.moveTo(2.0, 6.5); ctx.lineTo(12.0, 6.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { plusIcon.requestPaint() }
            }
            Component.onCompleted: requestPaint()

            MouseArea {
                anchors.fill: parent
                onClicked: root.addDeviceClicked()
            }
        }

        // - icon (41.5, 12.5, 14x4)
        Canvas {
            id: minusIcon
            x: 41.5
            y: 12.5
            width: 14
            height: 4
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.canRemoveDevice ? root.iconColor : root.disabledIconColor
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 2.0); ctx.lineTo(12.0, 2.0)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { minusIcon.requestPaint() }
                function onCanRemoveDeviceChanged() { minusIcon.requestPaint() }
            }
            Component.onCompleted: requestPaint()

            MouseArea {
                anchors.fill: parent
                enabled: root.canRemoveDevice
                onClicked: root.removeDeviceClicked()
            }
        }

        // Gear + chevron menu button (64, 8, 25x14)
        Canvas {
            id: gearMenuIcon
            x: 64
            y: 8
            width: 26
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = root.iconColor
                var cx = 7, cy = 7
                for (var i = 0; i < 8; ++i) {
                    ctx.save()
                    ctx.translate(cx, cy)
                    ctx.rotate(i * Math.PI / 4)
                    ctx.beginPath()
                    ctx.roundedRect(-1.1, -5.6, 2.2, 11.2, 0.7, 0.7)
                    ctx.fill()
                    ctx.restore()
                }
                ctx.beginPath()
                ctx.arc(cx, cy, 4.0, 0, Math.PI * 2)
                ctx.fill()
                ctx.fillStyle = root.sidebarBg
                ctx.beginPath()
                ctx.arc(cx, cy, 1.9, 0, Math.PI * 2)
                ctx.fill()

                // Small downward disclosure chevron (x=18..25, y=4.5..9.5)
                ctx.strokeStyle = root.iconColor
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(18.5, 5.5); ctx.lineTo(21.5, 8.5); ctx.lineTo(24.5, 5.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { gearMenuIcon.requestPaint() }
            }
            Component.onCompleted: requestPaint()

            MouseArea {
                anchors.fill: parent
                onClicked: root.actionMenuClicked()
            }
        }
    }
}
