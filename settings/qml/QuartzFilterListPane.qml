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
    readonly property color barBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color headerLine: dark ? "#383838" : "#e5e5e5"
    readonly property color headerSub: "#2e2e2e"
    readonly property color helpFill: dark ? "#303030" : "#e3e3e3"
    readonly property color helpInk: dark ? "#dfdfdf" : "#232323"

    Rectangle { x: 0; y: 0; width: 600; height: 249; color: root.listBg }
    Rectangle { x: 0; y: 27; width: 600; height: 1; color: root.headerLine }
    Rectangle { x: 0; y: 28; width: 600; height: 0.5; visible: root.dark; color: root.headerSub }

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
            ctx.clearRect(0, 0, width, height)
            const darkBands = [
                [1.0, 2.0, "#404040"],
                [3.0, 3.0, "#3f3f3f"],
                [6.0, 2.0, "#3e3e3e"],
                [8.0, 2.0, "#3d3d3d"],
                [10.0, 2.0, "#3c3c3c"],
                [12.0, 2.5, "#3b3b3b"],
                [14.5, 2.0, "#3a3a3a"],
                [16.5, 3.5, "#393939"]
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
            const borderCol = root.dark ? "#565656" : "#b4b4b4"
            const midCol = root.dark ? "#808080" : "#b4b4b4"
            ctx.fillStyle = borderCol
            ctx.fillRect(0, 0, 41, 1)
            ctx.fillRect(0, 20, 41, 1)
            ctx.fillRect(0, 0, 1, 21)
            ctx.fillRect(40, 0, 1, 21)
            ctx.fillStyle = midCol
            ctx.fillRect(20, 1, 1, 19)

            // + and - glyphs
            ctx.fillStyle = root.dark ? "#d0d0d0" : "#3c3c3c"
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
