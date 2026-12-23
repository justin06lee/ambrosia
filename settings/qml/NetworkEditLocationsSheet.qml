// NetworkEditLocationsSheet.qml — macOS 27.3 Network Edit Locations sheet
// Nib: Network.appex/ANPEditLocationsSheet-win-290x244 (290x244)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 290
    implicitHeight: 244
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var locationsModel: []
    property int selectedIndex: -1
    property bool busy: true
    signal addClicked()
    signal removeClicked(int index)
    signal actionClicked()
    signal cancelClicked()
    signal doneClicked()

    readonly property color labelInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color hdrSep: dark ? "#383838" : "#e5e5e5"

    onDarkChanged: {
        locBar.requestPaint()
        locSpinner.requestPaint()
    }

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
            x: 1; y: 29; width: 248; height: 0.5
            color: root.dark ? "#2e2e2e" : "#e5e5e5"
        }

        ListView {
            x: 1; y: 29; width: 248; height: 112
            clip: true
            model: root.locationsModel
            delegate: Rectangle {
                width: ListView.view.width; height: 24
                color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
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
            if (!ctx) return
            ctx.reset()
            var topRim = root.dark ? "#686868" : "#b4b4b4"
            var rim = root.dark ? "#5b5959" : "#b4b4b4"
            var ink = root.dark ? "#e0e0e0" : "#242424"

            var bands = root.dark
                ? [[1.0, 2.0, "#454343"], [3.0, 3.0, "#444242"], [6.0, 2.0, "#434141"],
                   [8.0, 2.0, "#424040"], [10.0, 2.0, "#413f3f"], [12.0, 2.5, "#403f3f"],
                   [14.5, 2.0, "#3f3e3e"], [16.5, 3.5, "#3f3d3d"]]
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
            ctx.fillStyle = root.dark ? "#848383" : rim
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
    }
    MouseArea { x: 20; y: 161; width: 25; height: 21; onClicked: root.addClicked() }
    MouseArea { x: 45; y: 161; width: 25; height: 21; onClicked: root.removeClicked(root.selectedIndex) }
    MouseArea { x: 70; y: 161; width: 30; height: 21; onClicked: root.actionClicked() }

    // 16x16 8-blade macOS 27.3 progress spinner at (20, 205)
    Canvas {
        id: locSpinner
        x: 20; y: 205; width: 16; height: 16
        visible: root.busy
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var cols = root.dark
                ? ["#605f5f", "#2b2929", "#333131", "#3a3939", "#424040", "#4a4848", "#525050", "#585757"]
                : ["#b9b9b9", "#f7f7f7", "#eeeeee", "#e5e5e5", "#dcdcdc", "#d3d3d3", "#cacaca", "#c2c2c2"]
            ctx.lineWidth = 1.8; ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                var a = (i * Math.PI / 4) - Math.PI / 2
                ctx.strokeStyle = cols[i]
                ctx.beginPath()
                ctx.moveTo(8 + Math.cos(a) * 4.4, 8 + Math.sin(a) * 4.4)
                ctx.lineTo(8 + Math.cos(a) * 7.1, 8 + Math.sin(a) * 7.1)
                ctx.stroke()
            }
        }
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
