import QtQuick
import QtQuick.Shapes

// One of the round buttons at the top of a Mac's Calculator, 36 across: a
// glyph of ours on a fill a shade off what it lies on. `glyph` is
// "sidebar", "mode" (a calculator) or "trash".
Rectangle {
    id: button

    property string glyph
    // The window is in front.
    property bool lit: true
    // It lies on the sidebar (a lighter fill there).
    property bool onSidebar: false
    signal clicked()

    readonly property color ink: lit ? "#e3e3e3" : "#807e7d"
    readonly property var strokes: ({
        sidebar: "M6 5.5h12a2.5 2.5 0 0 1 2.5 2.5v8a2.5 2.5 0 0 1-2.5 2.5H6A2.5 2.5 0 0 1 3.5 16V8A2.5 2.5 0 0 1 6 5.5ZM9.6 5.5v13M5.7 8.9h1.8M5.7 11.4h1.8",
        mode: "M8.7 3.6h6.6a2.2 2.2 0 0 1 2.2 2.2v12.4a2.2 2.2 0 0 1-2.2 2.2H8.7a2.2 2.2 0 0 1-2.2-2.2V5.8a2.2 2.2 0 0 1 2.2-2.2Z",
        trash: "M5 7h14M10 7V5.3a1 1 0 0 1 1-1h2a1 1 0 0 1 1 1V7M6.7 7l.8 11.1a2 2 0 0 0 2 1.9h5a2 2 0 0 0 2-1.9L17.3 7M10.3 10.4v6M13.7 10.4v6",
    })
    // A calculator's display and its nine keys, filled.
    readonly property string modeFill: "M9 5.9h6a.5.5 0 0 1 .5.5v2a.5.5 0 0 1-.5.5H9a.5.5 0 0 1-.5-.5v-2a.5.5 0 0 1 .5-.5Z"
        + [9.4, 12, 14.6].map(x => [11.6, 14.4, 17.2].map(y => "M" + (x - 0.85) + " " + y + "a.85.85 0 1 0 1.7 0a.85.85 0 1 0-1.7 0Z").join("")).join("")

    width: 36
    height: 36
    radius: 18
    color: area.pressed ? Qt.lighter(fill, 1.35) : fill
    readonly property color fill: onSidebar ? (lit ? "#4e4a48" : "#43413f") : (lit ? "#464443" : "#3b3a39")
    Accessible.role: Accessible.Button

    Shape {
        anchors.centerIn: parent
        width: 24
        height: 24
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: button.ink
            strokeWidth: 1.5
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: button.strokes[button.glyph] ?? "" }
        }
        ShapePath {
            strokeWidth: -1
            fillColor: button.glyph === "mode" ? button.ink : "transparent"
            PathSvg { path: button.glyph === "mode" ? button.modeFill : "" }
        }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        onClicked: button.clicked()
    }
}
