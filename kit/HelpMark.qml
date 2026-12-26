import QtQuick
import QtQuick.Shapes
import Ambrosia

// The shared question-mark glyph for circular Help buttons across System
// Settings and app Settings windows: one vector drawing in a 24×24 box,
// rendered at 18 pt inside a 24×24 circle to match macOS 27.3's 7.5×12.5 pt
// Help mark weight and proportions.
Item {
    id: mark

    property real size: 18
    property color color: Theme.color.label.primary

    implicitWidth: size
    implicitHeight: size

    Shape {
        width: 24
        height: 24
        scale: mark.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: mark.color
            strokeWidth: 2.25
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: "M8.6 8.6a3.4 3.4 0 1 1 5.2 2.9c-1.05.65-1.8 1.25-1.8 2.55v.35" }
        }
        ShapePath {
            strokeColor: "transparent"
            fillColor: mark.color
            fillRule: ShapePath.WindingFill
            PathSvg { path: "M10.65 18.4a1.35 1.35 0 1 0 2.7 0a1.35 1.35 0 1 0-2.7 0" }
        }
    }
}
