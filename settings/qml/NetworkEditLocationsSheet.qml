// NetworkEditLocationsSheet.qml — macOS 26 Network Edit Locations sheet
// Nib: Network.appex/ANPEditLocationsSheet-win-290x244 (290x244)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 290
    implicitHeight: 244
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property var locationsModel: []
    property int selectedIndex: -1
    property bool busy: true
    signal addClicked()
    signal removeClicked(int index)
    signal actionClicked()
    signal cancelClicked()
    signal doneClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color wellFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color hdrSep: Theme.dark ? "#383838" : "#e5e5e5"

    // Locations table well
    Rectangle {
        x: 20; y: 20; width: 250; height: 142
        color: root.wellFill
        border.color: root.wellBorder
        border.width: 1

        Text {
            x: 11; y: 7; height: 16
            text: "Locations"
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
            color: root.labelInk
            verticalAlignment: Text.AlignVCenter
        }
        Rectangle {
            x: 1; y: 28; width: 248; height: 1
            color: root.hdrSep
        }
        Rectangle {
            visible: Theme.dark
            x: 1; y: 29; width: 248; height: 0.5
            color: "#2e2e2e"
        }

        ListView {
            x: 1; y: 29; width: 248; height: 112
            clip: true
            model: root.locationsModel
            delegate: Rectangle {
                width: ListView.view.width; height: 24
                color: index === root.selectedIndex ? (Theme.dark ? "#2c5aa0" : "#0063e1") : "transparent"
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont; font.pixelSize: 13
                    color: index === root.selectedIndex ? "#ffffff" : root.labelInk
                }
                MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
            }
        }
    }

    // Bottom small-square segmented toolbar (+ | - | ...v | filler) drawn in Canvas for exact 255 alpha gradient
    Canvas {
        id: locBar
        x: 20; y: 161; width: 250; height: 21
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var topRim = Theme.dark ? "#686868" : "#b4b4b4"
            var rim = Theme.dark ? "#565656" : "#b4b4b4"
            var ink = Theme.dark ? "#dddddd" : "#272727"

            var bands = Theme.dark
                ? [[1.0, 2.0, "#404040"], [3.0, 3.0, "#3f3f3f"], [6.0, 2.0, "#3e3e3e"],
                   [8.0, 2.0, "#3d3d3d"], [10.0, 2.0, "#3c3c3c"], [12.0, 2.5, "#3b3b3b"],
                   [14.5, 2.0, "#3a3a3a"], [16.5, 3.5, "#393939"]]
                : [[1.0, 2.5, "#fafafa"], [3.5, 4.0, "#f9f9f9"], [7.5, 3.0, "#f8f8f8"],
                   [10.5, 3.5, "#f7f7f7"], [14.0, 4.0, "#f6f6f6"], [18.0, 2.0, "#f5f5f5"]]
            for (var b = 0; b < bands.length; b++) {
                ctx.fillStyle = bands[b][2]
                ctx.fillRect(1, bands[b][0], 248, bands[b][1])
            }

            // Outer border & segment dividers (at x=25, x=50, x=79)
            ctx.fillStyle = topRim
            ctx.fillRect(0, 0, 250, 1)
            ctx.fillStyle = rim
            ctx.fillRect(0, 20, 250, 1)
            ctx.fillRect(0, 1, 1, 19)
            ctx.fillRect(249, 1, 1, 19)
            ctx.fillRect(25, 1, 1, 19)
            ctx.fillRect(50, 1, 1, 19)
            ctx.fillRect(79, 1, 1, 19)

            // Plus icon centered in [1..25]
            ctx.strokeStyle = ink
            ctx.lineWidth = 1.4; ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(8.0, 10.5); ctx.lineTo(18.0, 10.5)
            ctx.moveTo(13.0, 5.5); ctx.lineTo(13.0, 15.5)
            ctx.stroke()

            // Minus icon centered in [26..50]
            ctx.beginPath()
            ctx.moveTo(33.0, 10.5); ctx.lineTo(43.0, 10.5)
            ctx.stroke()

            // Ellipsis-in-circle + chevron in [51..79]
            ctx.lineWidth = 1.15
            ctx.beginPath()
            ctx.arc(59.5, 10.5, 5.2, 0, Math.PI * 2)
            ctx.stroke()
            ctx.fillStyle = ink
            var dx = [-2.5, 0, 2.5]
            for (var i = 0; i < 3; i++) {
                ctx.beginPath()
                ctx.arc(59.5 + dx[i], 10.5, 0.85, 0, Math.PI * 2)
                ctx.fill()
            }
            ctx.lineWidth = 1.3; ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(69.5, 9.2); ctx.lineTo(72.5, 12.2); ctx.lineTo(75.5, 9.2)
            ctx.stroke()
        }
        Connections { target: Theme; function onDarkChanged() { locBar.requestPaint() } }
    }
    MouseArea { x: 20; y: 161; width: 25; height: 21; onClicked: root.addClicked() }
    MouseArea { x: 45; y: 161; width: 25; height: 21; onClicked: root.removeClicked(root.selectedIndex) }
    MouseArea { x: 70; y: 161; width: 30; height: 21; onClicked: root.actionClicked() }

    // 16x16 8-blade macOS 26 progress spinner at (20, 205)
    Canvas {
        id: locSpinner
        x: 20; y: 205; width: 16; height: 16
        visible: root.busy
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var cols = Theme.dark
                ? ["#5c5c5c", "#252525", "#2d2d2d", "#353535", "#3d3d3d", "#454545", "#4d4d4d", "#545454"]
                : ["#b2b2b2", "#eeeeee", "#e6e6e6", "#dddddd", "#d4d4d4", "#cccccc", "#c3c3c3", "#bbbbbb"]
            ctx.lineWidth = 1.75; ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                var a = (i * Math.PI / 4) - Math.PI / 2
                ctx.strokeStyle = cols[i]
                ctx.beginPath()
                ctx.moveTo(8 + Math.cos(a) * 4.0, 8 + Math.sin(a) * 4.0)
                ctx.lineTo(8 + Math.cos(a) * 6.9, 8 + Math.sin(a) * 6.9)
                ctx.stroke()
            }
        }
        Connections { target: Theme; function onDarkChanged() { locSpinner.requestPaint() } }
    }

    Rectangle {
        x: 126; y: 201; width: 70; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 208; y: 201; width: 62; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Done"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.doneClicked() }
    }
}
