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
        shuffle:  "M2.4 6.2 H5.2 C6.4 6.2 7.2 6.8 8.0 7.8 L10.0 10.2 C10.8 11.2 11.6 11.8 12.8 11.8 H15.4 M13.4 9.8 L15.6 11.8 L13.4 13.8 M2.4 11.8 H5.2 C6.4 11.8 7.2 11.2 8.0 10.2 L10.0 7.8 C10.8 6.8 11.6 6.2 12.8 6.2 H15.4 M13.4 4.2 L15.6 6.2 L13.4 8.2",
        prev:     "M8.4 4.9 Q9.2 4.4 9.2 5.4 V12.6 Q9.2 13.6 8.4 13.1 L2.1 9.5 Q1.4 9.0 2.1 8.5 Z M15.8 4.9 Q16.6 4.4 16.6 5.4 V12.6 Q16.6 13.6 15.8 13.1 L9.5 9.5 Q8.8 9.0 9.5 8.5 Z",
        next:     "M2.2 4.9 Q1.4 4.4 1.4 5.4 V12.6 Q1.4 13.6 2.2 13.1 L8.5 9.5 Q9.2 9.0 8.5 8.5 Z M9.6 4.9 Q8.8 4.4 8.8 5.4 V12.6 Q8.8 13.6 9.6 13.1 L15.9 9.5 Q16.6 9.0 15.9 8.5 Z",
        play:     "M4.6 3.5 Q3.6 2.9 3.6 4.1 V13.9 Q3.6 15.1 4.6 14.5 L14.4 9.7 Q15.4 9.0 14.4 8.3 Z",
        pause:    "M4.8 3.6 H7.8 V14.4 H4.8 Z M10.2 3.6 H13.2 V14.4 H10.2 Z",
        repeat:   "M3.0 8.4 C3.0 6.3 4.5 5.2 6.6 5.2 H14.4 M12.4 3.2 L14.6 5.2 L12.4 7.2 M15.0 9.6 C15.0 11.7 13.5 12.8 11.4 12.8 H3.6 M5.6 10.8 L3.4 12.8 L5.6 14.8",
        filter:   "M2.4 5.4 H15.6 M4.6 9.0 H13.4 M6.8 12.6 H11.2",
        lyrics:   "M3.8 2.8 H14.2 A2.2 2.2 0 0 1 16.4 5.0 V11.4 A2.2 2.2 0 0 1 14.2 13.6 H8.8 L5.8 16.2 V13.6 H3.8 A2.2 2.2 0 0 1 1.6 11.4 V5.0 A2.2 2.2 0 0 1 3.8 2.8 Z",
        airplay:  "M4.6 12.9 A6.2 6.2 0 1 1 13.4 12.9 M6.2 11.2 A4.0 4.0 0 1 1 11.8 11.2 M7.7 9.6 A1.9 1.9 0 1 1 10.3 9.6",
        queue:    "M6.4 4.6 H15.8 M6.4 9.0 H15.8 M6.4 13.4 H15.8",
        speaker:  "M11.6 6.8 C12.5 7.8 12.5 10.2 11.6 11.2 M13.4 5.2 C14.8 7.0 14.8 11.0 13.4 12.8 M15.3 3.7 C17.1 6.3 17.1 11.7 15.3 14.3",
        muted:    "M12.2 6.8 L15.8 11.2 M15.8 6.8 L12.2 11.2",
        note:     "M7.2 13.6 V4.2 L14.6 2.8 V11.8 M5.2 15.2 A2.1 1.65 0 1 1 5.2 11.9 A2.1 1.65 0 1 1 5.2 15.2 M12.6 13.4 A2.1 1.65 0 1 1 12.6 10.1 A2.1 1.65 0 1 1 12.6 13.4",
        smart:    "M9 6.2 A2.8 2.8 0 1 1 9 11.8 A2.8 2.8 0 1 1 9 6.2 M9 2.6 V4.2 M9 13.8 V15.4 M2.6 9 H4.2 M13.8 9 H15.4 M4.5 4.5 L5.6 5.6 M12.4 12.4 L13.5 13.5 M13.5 4.5 L12.4 5.6 M5.6 12.4 L4.5 13.5",
    })

    // Hybrid solid-filled parts paired with the stroked paths above (macOS 27.3 Music icons).
    readonly property var fillPaths: ({
        lyrics:  "M6.5 6.4 A1.55 1.55 0 1 1 6.5 9.5 C7.1 9.5 7.0 10.2 6.0 10.7 L6.6 11.4 C8.2 10.7 8.4 8.7 8.0 7.5 A1.55 1.55 0 0 0 6.5 6.4 Z M11.0 6.4 A1.55 1.55 0 1 1 11.0 9.5 C11.6 9.5 11.5 10.2 10.5 10.7 L11.1 11.4 C12.7 10.7 12.9 8.7 12.5 7.5 A1.55 1.55 0 0 0 11.0 6.4 Z",
        airplay: "M9.0 10.8 L5.0 15.6 H13.0 Z",
        queue:   "M3.2 4.6 A1.1 1.1 0 1 1 3.2 4.59 Z M3.2 9.0 A1.1 1.1 0 1 1 3.2 8.99 Z M3.2 13.4 A1.1 1.1 0 1 1 3.2 13.39 Z",
        speaker: "M2.6 6.8 H5.6 L9.3 3.8 Q10.0 3.3 10.0 4.2 V13.8 Q10.0 14.7 9.3 14.2 L5.6 11.2 H2.6 A1.0 1.0 0 0 1 1.6 10.2 V7.8 A1.0 1.0 0 0 1 2.6 6.8 Z",
        muted:   "M2.6 6.8 H5.6 L9.3 3.8 Q10.0 3.3 10.0 4.2 V13.8 Q10.0 14.7 9.3 14.2 L5.6 11.2 H2.6 A1.0 1.0 0 0 1 1.6 10.2 V7.8 A1.0 1.0 0 0 1 2.6 6.8 Z",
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
            PathSvg { path: glyph.fillPaths[glyph.name] || "" }
        }
    }
}
