import QtQuick
import QtQuick.Shapes

// Crisp SF-style vector glyphs for Music sidebar & floating player bar,
// properly scaled from their 18x18 coordinate space to any target size.
Item {
    id: glyph
    property string name: ""
    property color color: "#1d1d1f"
    property real strokeWidth: 1.65
    property bool filled: false

    width: 18
    height: 18

    readonly property var paths: ({
        search:   "M11.6 11.6 L15.5 15.5 M13 7.8 A5.2 5.2 0 1 1 2.6 7.8 A5.2 5.2 0 1 1 13 7.8",
        home:     "M3 8.5 L9 3.2 L15 8.5 V15.2 H11 V11.2 H7 V15.2 H3 Z",
        clock:    "M9 2.5 A6.5 6.5 0 1 1 9 15.5 A6.5 6.5 0 1 1 9 2.5 M9 5.5 V9.2 L11.8 10.8",
        artist:   "M9 3.2 A2.4 2.4 0 1 1 9 8 A2.4 2.4 0 1 1 9 3.2 M4.2 15.2 C4.2 12 6.4 10.6 9 10.6 C11.6 10.6 13.8 12 13.8 15.2",
        albums:   "M4.5 5.5 H13.5 V15.2 H4.5 Z M6 3.5 H12 M7.2 1.8 H10.8",
        songs:    "M7.2 13.6 V5.2 L14.2 3.6 V11.8 M7.2 13.6 A1.8 1.8 0 1 1 3.6 13.6 A1.8 1.8 0 1 1 7.2 13.6 M14.2 11.8 A1.8 1.8 0 1 1 10.6 11.8 A1.8 1.8 0 1 1 14.2 11.8",
        playlists:"M3 4.5 H5.5 V7 H3 Z M7.8 4.5 H15 V7 H7.8 Z M3 8.5 H5.5 V11 H3 Z M7.8 8.5 H15 V11 H7.8 Z M3 12.5 H5.5 V15 H3 Z M7.8 12.5 H15 V15 H7.8 Z",
        plus:     "M9 3.8 V14.2 M3.8 9 H14.2",
        shuffle:  "M2.5 5.5 H5.5 L12.5 12.5 H15.5 M13.2 10.2 L15.5 12.5 L13.2 14.8 M2.5 12.5 H5.5 L7.8 10.2 M10.2 7.8 L12.5 5.5 H15.5 M13.2 3.2 L15.5 5.5 L13.2 7.8",
        prev:     "M9.0 4.6 L2.2 9.0 L9.0 13.4 Z M15.6 4.6 L8.8 9.0 L15.6 13.4 Z",
        next:     "M2.4 4.6 L9.2 9.0 L2.4 13.4 Z M9.0 4.6 L15.8 9.0 L9.0 13.4 Z",
        play:     "M5.0 3.2 L14.8 9.0 L5.0 14.8 Z",
        pause:    "M4.8 3.6 H7.8 V14.4 H4.8 Z M10.2 3.6 H13.2 V14.4 H10.2 Z",
        repeat:   "M3.2 9 C3.2 6.4 5.2 4.5 7.8 4.5 H14.2 M12 2.4 L14.2 4.5 L12 6.6 M14.8 9 C14.8 11.6 12.8 13.5 10.2 13.5 H3.8 M6 11.4 L3.8 13.5 L6 15.6",
        queue:    "M3.2 4.8 H14.8 M3.2 9 H14.8 M3.2 13.2 H10.5",
        speaker:  "M3.2 7.2 H6 L9.8 4.2 V13.8 L6 10.8 H3.2 Z M12.2 6.6 C13.2 7.5 13.2 10.5 12.2 11.4 M14.2 4.8 C15.8 6.8 15.8 11.2 14.2 13.2",
        muted:    "M3.2 7.2 H6 L9.8 4.2 V13.8 L6 10.8 H3.2 Z M12.2 6.8 L15.8 11.2 M15.8 6.8 L12.2 11.2",
        note:     "M7.2 13.6 V4.2 L14.6 2.8 V11.8 M5.2 15.2 A2.1 1.65 0 1 1 5.2 11.9 A2.1 1.65 0 1 1 5.2 15.2 M12.6 13.4 A2.1 1.65 0 1 1 12.6 10.1 A2.1 1.65 0 1 1 12.6 13.4",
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
