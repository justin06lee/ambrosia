import QtQuick
import QtQuick.Shapes
import Ambrosia
import "glyphs.js" as Glyphs

// A glyph from glyphs.js, drawn as vectors so it is sharp at any scale
// and takes any color (as the shell's Icon.qml); its `dim` part takes a
// fifth of it (the unlit dots by the input volume's quiet end), its
// `dimStroke` a quarter (a weak signal's unlit bars).
Item {
    id: glyph

    property string name
    property real size: 16
    property color color: Theme.color.label.primary
    property color cutColor: Look.capsule
    readonly property var shape: Glyphs.glyphs[name] ?? {}
    property real weight: shape.width ?? 1.5

    readonly property bool flipRtl: LayoutMirroring.enabled
        && (name === "chevronLeft" || name === "chevronRight"
            || name === "back" || name === "forward"
            || name === "chevron.left" || name === "chevron.right")

    implicitWidth: size
    implicitHeight: size

    Shape {
        width: 24
        height: 24
        scale: glyph.size / 24
        transformOrigin: Item.TopLeft
        transform: Scale {
            origin.x: glyph.size / 2
            xScale: glyph.flipRtl ? -1 : 1
        }
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: glyph.shape.stroke ? glyph.color : "transparent"
            strokeWidth: glyph.weight
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: glyph.shape.stroke ?? "" }
        }
        ShapePath {
            strokeColor: "transparent"
            fillColor: glyph.shape.fill ? glyph.color : "transparent"
            fillRule: ShapePath.WindingFill
            PathSvg { path: glyph.shape.fill ?? "" }
        }
        ShapePath {
            strokeColor: glyph.shape.dimStroke ? Qt.alpha(glyph.color, glyph.color.a * 0.25) : "transparent"
            strokeWidth: glyph.weight
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathSvg { path: glyph.shape.dimStroke ?? "" }
        }
        ShapePath {
            strokeColor: "transparent"
            fillColor: glyph.shape.dim ? Qt.alpha(glyph.color, glyph.color.a * 0.2) : "transparent"
            fillRule: ShapePath.WindingFill
            PathSvg { path: glyph.shape.dim ?? "" }
        }
        ShapePath {
            strokeColor: glyph.shape.cut ? glyph.cutColor : "transparent"
            strokeWidth: glyph.shape.cutWidth ?? 1.7
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: glyph.shape.cut ?? "" }
        }
    }
}
