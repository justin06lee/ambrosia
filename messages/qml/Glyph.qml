import QtQuick
import QtQuick.Shapes

Item {
    id: g
    property string name: ""
    property color color: "#1d1d1f"
    width: 16; height: 16

    readonly property var paths: ({
        // macOS 27.3 square-and-pencil compose glyph
        compose: "M10.4 3.4H5.4A2.4 2.4 0 0 0 3 5.8v6.8A2.4 2.4 0 0 0 5.4 15h6.8a2.4 2.4 0 0 0 2.4-2.4V7.6 M8.8 9.2l5.8-5.8 M13.8 2.6l1.6 1.6",
        // macOS 27.3 line.3.horizontal.decrease filter glyph (3 centered tapering bars)
        filter: "M2.4 5.4h13.2 M4.6 9.0h8.8 M6.8 12.6h4.4",
        // Clean horizontal sliders / settings glyph (macOS 27.3 slider.horizontal.3 with broken rails)
        settings: "M3 5.2h2.2 M8.4 5.2h6.6 M3 9h7.0 M13.2 9h1.8 M3 12.8h3.4 M9.6 12.8h5.4 M6.8 3.6a1.6 1.6 0 1 0 0 3.2 1.6 1.6 0 1 0 0-3.2z M11.6 7.4a1.6 1.6 0 1 0 0 3.2 1.6 1.6 0 1 0 0-3.2z M8.0 11.2a1.6 1.6 0 1 0 0 3.2 1.6 1.6 0 1 0 0-3.2z",
        search: "M7.8 3a4.8 4.8 0 1 0 0 9.6 4.8 4.8 0 0 0 0-9.6z M11.4 11.4L15 15",
        refresh: "M14.2 9A5.2 5.2 0 1 1 12.5 5.1 M12.6 2.5v3h-3",
        send: "M9 14V4 M4.8 8.2L9 4l4.2 4.2",
        plus: "M9 3.5v11 M3.5 9h11",
        smile: "M9 2.5a6.5 6.5 0 1 0 0 13 6.5 6.5 0 1 0 0-13z M6.6 7.5a.4.4 0 1 0 0 .01 M11.4 7.5a.4.4 0 1 0 0 .01 M6.3 10.6c.7 1.1 1.6 1.6 2.7 1.6s2-.5 2.7-1.6",
    })

    Item {
        width: 18; height: 18
        anchors.centerIn: parent
        scale: Math.min(g.width, g.height) / 18
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: g.color
                strokeWidth: 1.35
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                fillColor: "transparent"
                PathSvg { path: g.paths[g.name] || "" }
            }
        }
    }
}
