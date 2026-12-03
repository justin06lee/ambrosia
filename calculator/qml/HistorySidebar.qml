import QtQuick
import QtQuick.Shapes
import Ambrosia
import "history.mjs" as History
import "calc.mjs" as Calc

// The sums worked out, down the window's left (View ▸ Show History),
// measured from macOS 27's Calculator (2026-12-03): 220 wide on a ground a
// shade warmer than the keys'; each day's heading 36 tall (11 bold, a
// hairline 10.5 over the first sum), each sum 64 tall, what was asked small
// and gray over what it came to, the chosen one on a rounded fill 10 in
// from each side. A click on one shows it again in the display, to be
// carried on from. What a sum came to is written to three places here,
// whatever Decimal Places says (a Mac's: 2 ÷ 3 is 0.667 in the list).
// With none, a clock and "No History".
Rectangle {
    id: sidebar

    // The window: `history`, `chosenEntry`, `now`, `looksActive`,
    // `chooseEntry`.
    required property var window
    readonly property var listed: History.rows(window.history, window.now)
    function written(text) {
        return window.grouped ? text : Calc.ungrouped(text);
    }

    width: 220
    color: "#282624"

    ListView {
        id: list
        y: 52
        width: parent.width
        height: parent.height - y - 8
        clip: true
        topMargin: 10
        boundsBehavior: Flickable.StopAtBounds
        model: sidebar.listed
        delegate: Item {
            id: row
            required property var modelData
            readonly property bool heading: modelData.heading !== undefined
            readonly property bool chosen: !heading && modelData.index === sidebar.window.chosenEntry
            width: list.width
            height: heading ? 36 : 64

            Text {
                visible: row.heading
                x: 16
                y: 1
                height: 14
                verticalAlignment: Text.AlignVCenter
                text: row.modelData.heading ?? ""
                color: "#757372"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 700
                renderType: Text.NativeRendering
            }
            Rectangle {
                visible: row.heading
                y: 25.5
                width: parent.width
                // One of the screen's dots.
                height: 1 / Screen.devicePixelRatio
                color: "#474544"
            }

            Rectangle {
                visible: row.chosen
                x: 10
                width: parent.width - 20
                height: parent.height
                radius: 8
                color: sidebar.window.looksActive ? "#464544" : "#3d3d3d"
            }
            Text {
                visible: !row.heading
                x: 16
                width: parent.width - 32
                y: 29 - baselineOffset
                elide: Text.ElideLeft
                // A sum that was converted: what it came to with its
                // unit, over the same in the other.
                text: row.heading ? "" : sidebar.written(row.modelData.entry.unit ? Calc.format(row.modelData.entry.value, 3) + " " + row.modelData.entry.unit : row.modelData.entry.asked)
                color: "#9e9d9d"
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
            }
            Text {
                visible: !row.heading
                x: 16
                width: parent.width - 32
                y: 44 - baselineOffset
                elide: Text.ElideRight
                text: row.heading ? "" : sidebar.written(row.modelData.entry.unit
                    ? (row.modelData.entry.money ? Calc.money(row.modelData.entry.other) : Calc.format(row.modelData.entry.other, 3)) + " " + row.modelData.entry.otherUnit
                    : Calc.format(row.modelData.entry.value, 3))
                color: "#e9e9e9"
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea {
                anchors.fill: parent
                enabled: !row.heading
                onClicked: sidebar.window.chooseEntry(row.modelData.index)
            }
        }
    }

    // Nothing worked out yet.
    Item {
        visible: sidebar.window.history.length === 0
        anchors.horizontalCenter: parent.horizontalCenter
        y: 198
        Shape {
            x: -15
            width: 30
            height: 30
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: "#9f9e9d"
                strokeWidth: 2
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: "M15 2.5a12.5 12.5 0 1 0 0 25a12.5 12.5 0 1 0 0-25ZM15 8.5V15H9.5" }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 41
            text: "No History"
            color: "#9f9e9d"
            font.family: Theme.uiFont
            font.pixelSize: 17
            font.weight: 600
        }
    }
}
