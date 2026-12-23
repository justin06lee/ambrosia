// QuartzTimelineEditorPane.qml — macOS 27.3 Quartz Animation Curve Timeline Editor pane
// Nib: QuartzComposer.framework/QCTimeLineUI-view-800x600 (800x600)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 800
    implicitHeight: 600
    width: implicitWidth
    height: implicitHeight
    color: root.dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool showCurveHulls: false
    property bool showLegend: false
    signal fitSelectionClicked()
    signal fitAllClicked()
    signal zoomInTClicked()
    signal zoomOutTClicked()
    signal zoomInVClicked()
    signal zoomOutVClicked()
    signal addTimelineClicked()
    signal deleteTimelineClicked()

    readonly property color ctrlInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color chkGlyph: root.dark ? "#e3e2e2" : "#212121"
    readonly property color sqBorder: root.dark ? "#5b5959" : "#b4b4b4"
    readonly property color cbOffFill: root.dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: root.dark ? "#434141" : "#dbdbdb"
    readonly property color legendBg: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color legendBorder: root.dark ? "#3a3939" : "#e5e5e5"
    readonly property color legendInk: root.dark ? "#8c8c8c" : "#666666"

    component SquareBtn: Item {
        property string label: ""
        signal clicked()
        height: 18

        Canvas {
            id: sqBg
            anchors.fill: parent
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var rows = darkMode ? [
                    "#5b5959","#5b5959","#454343","#454343","#454343","#454343","#454343","#444242",
                    "#444242","#444242","#444242","#434141","#434141","#434141","#424040","#424040",
                    "#424040","#424040","#413f3f","#413f3f","#413f3f","#403f3f","#403f3f","#403f3f",
                    "#3f3e3e","#3f3e3e","#3f3e3e","#3f3e3e","#3f3e3e","#3f3d3d","#3f3d3d","#3f3d3d",
                    "#3f3d3d","#3f3d3d","#5b5959","#5b5959"
                ] : [
                    "#b4b4b4","#b4b4b4","#fafafa","#fafafa","#fafafa","#fafafa","#fafafa","#f9f9f9",
                    "#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9","#f8f8f8","#f8f8f8","#f8f8f8",
                    "#f8f8f8","#f8f8f8","#f7f7f7","#f7f7f7","#f7f7f7","#f7f7f7","#f7f7f7","#f7f7f7",
                    "#f6f6f6","#f6f6f6","#f6f6f6","#f6f6f6","#f6f6f6","#f5f5f5","#f5f5f5","#f5f5f5",
                    "#f5f5f5","#f5f5f5","#b4b4b4","#b4b4b4"
                ]
                for (var i = 0; i < rows.length; i++) {
                    ctx.fillStyle = rows[i]
                    ctx.fillRect(0, i * 0.5, width, 0.5)
                }
                ctx.fillStyle = root.sqBorder.toString()
                ctx.fillRect(0, 0, 1, height)
                ctx.fillRect(width - 1, 0, 1, height)
            }
        }

        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.ctrlInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    component SmallCheck: Item {
        property string label: ""
        property bool checked: false
        signal toggled()
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: parent.checked ? root.cbOnFill : root.cbOffFill
            Canvas {
                id: scChk
                anchors.fill: parent
                visible: parent.parent.checked
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.chkGlyph
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 10.0); ctx.lineTo(10.5, 4.2)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 19; y: 0; height: 14
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            onClicked: parent.toggled()
        }
    }

    // Top-left toolbar pair
    SquareBtn { x: 10; y: 0; width: 100; label: "Fit Selection"; onClicked: root.fitSelectionClicked() }
    SquareBtn { x: 110; y: 0; width: 50; label: "Fit All"; onClicked: root.fitAllClicked() }

    // Top-right zoom quad
    SquareBtn { x: 490; y: 0; width: 75; label: "Zoom In T"; onClicked: root.zoomInTClicked() }
    SquareBtn { x: 565; y: 0; width: 75; label: "Zoom Out T"; onClicked: root.zoomOutTClicked() }
    SquareBtn { x: 640; y: 0; width: 75; label: "Zoom In V"; onClicked: root.zoomInVClicked() }
    SquareBtn { x: 715; y: 0; width: 75; label: "Zoom Out V"; onClicked: root.zoomOutVClicked() }

    // Lower toolbar row
    SquareBtn { x: 10; y: 423; width: 116; label: "Add New Timeline"; onClicked: root.addTimelineClicked() }
    SquareBtn { x: 126; y: 423; width: 164; label: "Delete Selected Timelines"; onClicked: root.deleteTimelineClicked() }

    SmallCheck {
        x: 580; y: 425; width: 115
        label: "Show Curve Hulls"
        checked: root.showCurveHulls
        onToggled: root.showCurveHulls = !root.showCurveHulls
    }

    SmallCheck {
        x: 698; y: 425; width: 96
        label: "Show  Legend"
        checked: root.showLegend
        onToggled: root.showLegend = !root.showLegend
    }

    // Legend box at bottom (0, 450, 800x150)
    Rectangle {
        x: 0; y: 450; width: 800; height: 150
        color: root.legendBg
        border.width: 1
        border.color: root.legendBorder

        Repeater {
            model: [
                "<b>Double-Click:</b> Edit a key frame or control point coordinates.",
                "<b>[Option]-Click:</b> Add a new key frame to, or remove clicked key frame from, the selected timeline.",
                "<b>[Option]-[Shift]-Click:</b> Add a new key frame onto the curve, preserving the curve's shape.",
                "<b>[Control]-Click:</b> Collapse clicked control point, or both control points if a key frame is clicked.",
                "<b>[Control]-Drag:</b> Expose control points for clicked key frame, or break and reset linear relationship between control points.",
                "<b>[Shift]-Drag:</b> Constrain control point dragging to multiples of 45 degrees angles."
            ]
            Text {
                required property string modelData
                required property int index
                x: 6
                y: 14.5 + index * 22
                text: modelData
                textFormat: Text.RichText
                font.family: Theme.uiFont
                font.pixelSize: 12
                color: root.legendInk
            }
        }
    }
}
