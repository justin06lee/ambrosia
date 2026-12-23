import QtQuick
import QtQuick.Shapes

// Crisp SF-style vector glyphs for Mail sidebar, categories, and floating toolbar.
Item {
    id: glyph
    property string name: ""
    property color color: "#1d1d1f"
    property real strokeWidth: 1.5
    property bool filled: false

    width: 18
    height: 18

    readonly property var paths: ({
        sidebar:  "M2.5 3.5 H15.5 V14.5 H2.5 Z M6.8 3.5 V14.5 M4.2 6.5 H5.4 M4.2 9 H5.4 M4.2 11.5 H5.4",
        inbox:    "M2.5 10.2 L4.4 4.2 H13.6 L15.5 10.2 V14.2 H2.5 Z M2.5 10.2 H6.4 L7.4 11.8 H10.6 L11.6 10.2 H15.5",
        drafts:   "M4.5 2.8 H11 L13.8 5.6 V15.2 H4.5 Z M10.8 2.8 V5.8 H13.8",
        sent:     "M2.6 8.8 L15.2 3.2 L10.6 15.2 L8.6 10.4 Z M8.6 10.4 L15.2 3.2",
        flag:     "M4.5 3 V15.2 M4.5 3.6 H13.8 L11.8 6.8 L13.8 10 H4.5",
        archive:  "M2.5 4 H15.5 V6.8 H2.5 Z M3.6 6.8 V14.5 H14.4 V6.8 M7.2 9.6 H10.8",
        trash:    "M3.5 5 H14.5 M6.5 5 V3.2 H11.5 V5 M5 5 L5.8 15 H12.2 L13 5 M7.8 7.5 V12.5 M10.2 7.5 V12.5",
        junk:     "M4.5 4 L13.5 13 M13.5 4 L4.5 13 M3 3 H15 V15 H3 Z",
        folder:   "M2.5 4.8 H7.2 L8.8 6.5 H15.5 V14.2 H2.5 Z",
        compose:  "M12.5 2.8 L15.2 5.5 L7.8 12.9 L4.8 13.4 L5.3 10.4 Z M13.8 9.2 V14.8 H3.2 V4.2 H8.8",
        reply:    "M7.4 5.2 L3 9 L7.4 12.8 M3 9 H11.2 C13.6 9 15 10.4 15 12.8 V13.6",
        replyall: "M6.4 5.2 L2 9 L6.4 12.8 M9.6 5.2 L5.2 9 L9.6 12.8 M5.2 9 H12 C14.2 9 15.5 10.4 15.5 12.8",
        forward:  "M10.6 5.2 L15 9 L10.6 12.8 M15 9 H6.8 C4.4 9 3 10.4 3 12.8 V13.6",
        search:   "M11.6 11.6 L15.5 15.5 M13 7.8 A5.2 5.2 0 1 1 2.6 7.8 A5.2 5.2 0 1 1 13 7.8",
        filter:   "M3 5 H15 M5.2 9 H12.8 M7.6 13 H10.4",
        more:     "M4.5 9 A1.1 1.1 0 1 1 2.3 9 A1.1 1.1 0 1 1 4.5 9 M10.1 9 A1.1 1.1 0 1 1 7.9 9 A1.1 1.1 0 1 1 10.1 9 M15.7 9 A1.1 1.1 0 1 1 13.5 9 A1.1 1.1 0 1 1 15.7 9",
        person:   "M9 3.6 A2.4 2.4 0 1 1 9 8.4 A2.4 2.4 0 1 1 9 3.6 M4 14.8 C4 12 6.2 10.6 9 10.6 C11.8 10.6 14 12 14 14.8",
        cart:     "M2.6 4.2 H4.8 L6.4 11.5 H13.6 L15 6.4 H5.4 M7.2 14.4 A1 1 0 1 1 7.2 12.4 A1 1 0 1 1 7.2 14.4 M12.8 14.4 A1 1 0 1 1 12.8 12.4 A1 1 0 1 1 12.8 14.4",
        bubble:   "M3 4.2 H15 V12.4 H8.2 L4.8 15 V12.4 H3 Z M6 7.4 H12 M6 9.8 H10",
        promo:    "M3.5 9.8 V7.2 L13.5 4 V13 L3.5 9.8 Z M6 10.6 L7.2 14.4",
        chevron:  "M5.5 7.2 L9 10.8 L12.5 7.2",
        refresh:  "M14.2 6.8 A5.8 5.8 0 1 0 14.6 10.4 M14.6 3.5 V7.2 H11",
        smart:    "M9 6.2 A2.8 2.8 0 1 1 9 11.8 A2.8 2.8 0 1 1 9 6.2 M9 2.6 V4.2 M9 13.8 V15.4 M2.6 9 H4.2 M13.8 9 H15.4 M4.5 4.5 L5.6 5.6 M12.4 12.4 L13.5 13.5 M13.5 4.5 L12.4 5.6 M5.6 12.4 L4.5 13.5",
    })

    Shape {
        width: 18
        height: 18
        scale: Math.min(glyph.width, glyph.height) / 18
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: glyph.filled ? "transparent" : glyph.color
            strokeWidth: glyph.filled ? 0 : glyph.strokeWidth
            fillColor: glyph.filled ? glyph.color : "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: glyph.paths[glyph.name] || "" }
        }
    }
}
