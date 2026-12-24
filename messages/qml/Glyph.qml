import QtQuick
import QtQuick.Shapes

Item {
    id: g
    property string name: ""
    property color color: "#1d1d1f"
    width: 16; height: 16

    readonly property var paths: ({
        compose: "M3 13.5V15h1.5l8.1-8.1-1.5-1.5L3 13.5z M13.9 5.6l1.1-1.1a.9.9 0 0 0 0-1.3l-.9-.9a.9.9 0 0 0-1.3 0l-1.1 1.1 2.2 2.2z",
        settings: "M9 6.8a2.2 2.2 0 1 0 0 4.4 2.2 2.2 0 0 0 0-4.4z M9 4.5a4.5 4.5 0 1 0 0 9 4.5 4.5 0 0 0 0-9z M9 3.0v1.5 M9 13.5v1.5 M3.0 9h1.5 M13.5 9h1.5 M4.8 4.8l1.0 1.0 M12.2 12.2l1.0 1.0 M13.2 4.8l-1.0 1.0 M5.8 12.2l-1.0 1.0",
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
