import QtQuick
import QtQuick.Shapes

Item {
    id: g
    property string name: ""
    property color color: "#1d1d1f"
    width: 16; height: 16

    readonly property var paths: ({
        compose: "M3 13.5V15h1.5l8.1-8.1-1.5-1.5L3 13.5z M13.9 5.6l1.1-1.1a.9.9 0 0 0 0-1.3l-.9-.9a.9.9 0 0 0-1.3 0l-1.1 1.1 2.2 2.2z",
        settings: "M9 6.2a2.8 2.8 0 1 0 0 5.6 2.8 2.8 0 0 0 0-5.6z M9 2v2 M9 14v2 M2 9h2 M14 9h2 M4.1 4.1l1.4 1.4 M12.5 12.5l1.4 1.4 M13.9 4.1l-1.4 1.4 M5.5 12.5l-1.4 1.4",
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
                strokeWidth: 1.7
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                fillColor: "transparent"
                PathSvg { path: g.paths[g.name] || "" }
            }
        }
    }
}
