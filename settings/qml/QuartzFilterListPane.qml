// QuartzFilterListPane.qml — Quartz Filters outline list and action bar pane
// Nib: QuartzFilters.framework/QFilterView2-view-600x280 (600x280)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 600
    implicitHeight: 280
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var filters: []
    property int selectedIndex: -1

    signal addFilter()
    signal removeFilter()
    signal helpClicked()

    readonly property color listBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color barBg: dark ? "#242222" : "#ffffff"
    readonly property color headerLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerSub: dark ? "#323232" : "#e8e8e8"
    readonly property color helpFill: dark ? "#353333" : "#ebebeb"
    readonly property color helpInk: dark ? "#e0e0e0" : "#242424"

    Rectangle { x: 0; y: 0; width: 600; height: 249; color: root.listBg }
    Rectangle { x: 0; y: 27; width: 600; height: 1; color: root.headerLine }
    Rectangle { x: 0; y: 28; width: 600; height: 0.5; color: root.headerSub }

    Rectangle { x: 0; y: 249; width: 600; height: 31; color: root.barBg }

    // Adjacent 21x21 smallSquare + / - pair drawn in Canvas (alpha=255 for exact pixeq)
    Canvas {
        id: qfBtns
        x: 20; y: 254.5; width: 41; height: 21
        Connections {
            target: root
            function onDarkChanged() { qfBtns.requestPaint() }
        }
        onPaint: {
            const ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            const darkBands = [
                [1.0, 2.0, "#454343"],
                [3.0, 3.0, "#444242"],
                [6.0, 2.0, "#434141"],
                [8.0, 2.0, "#424040"],
                [10.0, 2.0, "#413f3f"],
                [12.0, 2.5, "#403f3f"],
                [14.5, 2.0, "#3f3e3e"],
                [16.5, 3.5, "#3f3d3d"]
            ]
            const lightBands = [
                [1.0, 2.5, "#fafafa"],
                [3.5, 4.0, "#f9f9f9"],
                [7.5, 3.0, "#f8f8f8"],
                [10.5, 3.5, "#f7f7f7"],
                [14.0, 4.0, "#f6f6f6"],
                [18.0, 2.0, "#f5f5f5"]
            ]
            const bands = root.dark ? darkBands : lightBands
            for (const b of bands) {
                ctx.fillStyle = b[2]
                ctx.fillRect(1, b[0], 39, b[1])
            }
            const borderCol = root.dark ? "#5b5959" : "#b4b4b4"
            const midCol = root.dark ? "#848383" : "#b4b4b4"
            ctx.fillStyle = borderCol
            ctx.fillRect(0, 0, 41, 1)
            ctx.fillRect(0, 20, 41, 1)
            ctx.fillRect(0, 0, 1, 21)
            ctx.fillRect(40, 0, 1, 21)
            ctx.fillStyle = midCol
            ctx.fillRect(20, 1, 1, 19)

            // + and - glyphs
            ctx.fillStyle = root.dark ? "#e8e8e8" : "#292929"
            // + centered at (10.5, 10.5), 10x10
            ctx.fillRect(5.5, 10.0, 10.0, 1.0)
            ctx.fillRect(10.0, 5.5, 1.0, 10.0)
            // - centered at (30.5, 10.5), 10x1
            ctx.fillRect(25.5, 10.0, 10.0, 1.0)
        }
        MouseArea {
            x: 0; y: 0; width: 20.5; height: 21
            onClicked: root.addFilter()
        }
        MouseArea {
            x: 20.5; y: 0; width: 20.5; height: 21
            onClicked: root.removeFilter()
        }
    }

    Rectangle {
        x: 556; y: 253; width: 24; height: 24; radius: 12
        color: root.helpFill
        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.helpInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }
}
