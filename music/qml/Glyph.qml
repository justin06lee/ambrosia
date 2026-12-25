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
        shuffle:  "M2.6 6.0 H5.2 C6.4 6.0 7.2 6.7 8.1 7.8 L9.9 10.2 C10.8 11.3 11.6 12.0 12.8 12.0 H15.2 M13.3 10.1 L15.4 12.0 L13.3 13.9 M2.6 12.0 H5.2 C6.4 12.0 7.2 11.3 8.1 10.2 L9.9 7.8 C10.8 6.7 11.6 6.0 12.8 6.0 H15.2 M13.3 4.1 L15.4 6.0 L13.3 7.9",
        prev:     "M8.1 5.3 Q9.1 4.7 9.1 5.8 V12.2 Q9.1 13.3 8.1 12.7 L2.4 9.6 Q1.5 9.0 2.4 8.4 Z M15.6 5.3 Q16.6 4.7 16.6 5.8 V12.2 Q16.6 13.3 15.6 12.7 L9.9 9.6 Q9.0 9.0 9.9 8.4 Z",
        next:     "M2.4 5.3 Q1.4 4.7 1.4 5.8 V12.2 Q1.4 13.3 2.4 12.7 L8.1 9.6 Q9.0 9.0 8.1 8.4 Z M9.9 5.3 Q8.9 4.7 8.9 5.8 V12.2 Q8.9 13.3 9.9 12.7 L15.6 9.6 Q16.5 9.0 15.6 8.4 Z",
        play:     "M5.2 3.4 Q4.0 2.7 4.0 4.1 V13.9 Q4.0 15.3 5.2 14.6 L14.1 9.8 Q15.3 9.0 14.1 8.2 Z",
        pause:    "M4.8 3.6 H7.8 V14.4 H4.8 Z M10.2 3.6 H13.2 V14.4 H10.2 Z",
        repeat:   "M3.0 8.4 C3.0 6.3 4.5 5.2 6.6 5.2 H14.4 M12.4 3.2 L14.6 5.2 L12.4 7.2 M15.0 9.6 C15.0 11.7 13.5 12.8 11.4 12.8 H3.6 M5.6 10.8 L3.4 12.8 L5.6 14.8",
        filter:   "M2.2 5.2 H15.8 M4.2 9.0 H13.8 M6.2 12.8 H11.8",
        lyrics:   "M4.0 2.8 H14.0 A2.2 2.2 0 0 1 16.2 5.0 V11.2 A2.2 2.2 0 0 1 14.0 13.4 H8.6 L5.6 16.0 V13.4 H4.0 A2.2 2.2 0 0 1 1.8 11.2 V5.0 A2.2 2.2 0 0 1 4.0 2.8 Z",
        airplay:  "M4.5 13.0 A6.3 6.3 0 1 1 13.5 13.0 M6.2 11.3 A4.0 4.0 0 1 1 11.8 11.3 M7.7 9.7 A1.9 1.9 0 1 1 10.3 9.7",
        queue:    "M6.2 5.2 H14.8 M6.2 9.0 H14.8 M6.2 12.8 H14.8",
        speaker:  "M11.6 6.8 C12.6 7.8 12.6 10.2 11.6 11.2 M13.6 5.0 C15.2 7.0 15.2 11.0 13.6 13.0 M15.6 3.3 C17.7 6.2 17.7 11.8 15.6 14.7",
        muted:    "M12.2 6.8 L15.8 11.2 M15.8 6.8 L12.2 11.2",
        note:     "M7.2 13.6 V4.2 L14.6 2.8 V11.8 M5.2 15.2 A2.1 1.65 0 1 1 5.2 11.9 A2.1 1.65 0 1 1 5.2 15.2 M12.6 13.4 A2.1 1.65 0 1 1 12.6 10.1 A2.1 1.65 0 1 1 12.6 13.4",
        smart:    "M9 6.2 A2.8 2.8 0 1 1 9 11.8 A2.8 2.8 0 1 1 9 6.2 M9 2.6 V4.2 M9 13.8 V15.4 M2.6 9 H4.2 M13.8 9 H15.4 M4.5 4.5 L5.6 5.6 M12.4 12.4 L13.5 13.5 M13.5 4.5 L12.4 5.6 M5.6 12.4 L4.5 13.5",
    })

    // Hybrid solid-filled parts paired with the stroked paths above (macOS 27.3 Music icons).
    readonly property var fillPaths: ({
        lyrics:  "M6.7 5.6 A1.65 1.65 0 1 1 6.7 8.9 A1.65 1.65 0 1 1 6.7 5.6 Z M8.3 7.5 C8.4 9.5 7.7 10.7 6.0 11.3 L5.6 10.4 C6.6 10.0 7.1 9.3 7.1 8.4 Z M11.3 5.6 A1.65 1.65 0 1 1 11.3 8.9 A1.65 1.65 0 1 1 11.3 5.6 Z M12.9 7.5 C13.0 9.5 12.3 10.7 10.6 11.3 L10.2 10.4 C11.2 10.0 11.7 9.3 11.7 8.4 Z",
        airplay: "M9.0 10.6 L4.6 15.6 H13.4 Z",
        queue:   "M3.3 5.2 A1.22 1.22 0 1 1 3.3 5.19 Z M3.3 9.0 A1.22 1.22 0 1 1 3.3 8.99 Z M3.3 12.8 A1.22 1.22 0 1 1 3.3 12.79 Z",
        speaker: "M2.2 6.6 H5.5 L9.3 3.9 Q10.1 3.3 10.1 4.2 V13.8 Q10.1 14.7 9.3 14.1 L5.5 11.4 H2.2 A1.1 1.1 0 0 1 1.1 10.3 V7.7 A1.1 1.1 0 0 1 2.2 6.6 Z",
        muted:   "M2.2 6.6 H5.5 L9.3 3.9 Q10.1 3.3 10.1 4.2 V13.8 Q10.1 14.7 9.3 14.1 L5.5 11.4 H2.2 A1.1 1.1 0 0 1 1.1 10.3 V7.7 A1.1 1.1 0 0 1 2.2 6.6 Z",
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
        ShapePath {
            strokeColor: "transparent"
            strokeWidth: 0
            fillColor: glyph.fillPaths[glyph.name] ? glyph.color : "transparent"
            fillRule: ShapePath.WindingFill
            PathSvg { path: glyph.fillPaths[glyph.name] || "" }
        }
    }
}
