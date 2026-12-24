import QtQuick
import QtQuick.Shapes

// One of the Liquid Glass round/pill buttons at the top of macOS 26.6.2
// Calculator (36 tall, 36 or 39 wide): dark glass well (#1c1c1c) with a
// subtle drop shadow ring and a 1 pt 45-degree diagonal specular rim.
// `glyph` is "sidebar", "mode" (a calculator) or "trash".
Item {
    id: button

    property string glyph
    // The window is in front.
    property bool lit: true
    // It lies on the sidebar (a slightly warmer fill there).
    property bool onSidebar: false
    signal clicked()

    readonly property color ink: lit ? "#e4e4e3" : "#8a8887"
    readonly property color baseFill: onSidebar ? (lit ? "#534a45" : "#403b38") : (lit ? "#494743" : "#3a3836")
    readonly property color fillColor: area.pressed ? Qt.lighter(baseFill, 1.35) : baseFill
    readonly property color rimTop: onSidebar ? (lit ? "#837a73" : "#5e5854") : (lit ? "#5f5b58" : "#52504d")
    readonly property color rimBottom: onSidebar ? (lit ? "#837a73" : "#5e5854") : (lit ? "#5f5b58" : "#52504d")
    readonly property real cornerRadius: Math.min(width, height) / 2

    width: 36
    height: 36
    Accessible.role: Accessible.Button

    readonly property string pillPath: {
        const w = width, h = height, r = cornerRadius;
        if (Math.abs(w - h) < 0.5)
            return `M ${r} 0 A ${r} ${r} 0 1 1 ${r} ${h} A ${r} ${r} 0 1 1 ${r} 0 Z`;
        return `M ${r} 0 H ${w - r} A ${r} ${r} 0 0 1 ${w} ${r} V ${h - r} A ${r} ${r} 0 0 1 ${w - r} ${h} H ${r} A ${r} ${r} 0 0 1 0 ${h - r} V ${r} A ${r} ${r} 0 0 1 ${r} 0 Z`;
    }

    // Subtle recessed outer shadow halo matching Liquid Glass floating toolbar buttons.
    Rectangle {
        x: -2
        y: -1
        width: parent.width + 4
        height: parent.height + 4
        radius: Math.min(width, height) / 2
        color: "#22000000"
    }

    // Vertical Liquid Glass specular meniscus rim (peaks at top 270° & bottom 90°).
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            fillGradient: LinearGradient {
                x1: 0
                y1: 0
                x2: 0
                y2: button.height
                GradientStop { position: 0.0; color: button.rimTop }
                GradientStop { position: 0.36; color: button.fillColor }
                GradientStop { position: 0.64; color: button.fillColor }
                GradientStop { position: 1.0; color: button.rimBottom }
            }
            PathSvg { path: button.pillPath }
        }
    }

    // Inner dark Liquid Glass well inset by 1 pt.
    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: Math.max(0, button.cornerRadius - 1)
        color: button.fillColor
    }

    // Sidebar icon (measured 19.5 × 15 pt, 3 dashes in left pane) & Trash icon.
    Shape {
        visible: button.glyph !== "mode"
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
            PathSvg {
                path: button.glyph === "sidebar"
                    ? "M5.6 5.5h12.8a2.3 2.3 0 0 1 2.3 2.3v8.4a2.3 2.3 0 0 1-2.3 2.3H5.6A2.3 2.3 0 0 1 3.3 16.2V7.8A2.3 2.3 0 0 1 5.6 5.5ZM9.6 5.5v13.0M5.4 9.2h1.9M5.4 11.5h1.9M5.4 13.8h1.9"
                    : button.glyph === "trash"
                    ? "M5 7h14M10 7V5.3a1 1 0 0 1 1-1h2a1 1 0 0 1 1 1V7M6.7 7l.8 11.1a2 2 0 0 0 2 1.9h5a2 2 0 0 0 2-1.9L17.3 7M10.3 10.4v6M13.7 10.4v6"
                    : ""
            }
        }
    }

    // Mode (Calculator) icon: hollow top display over solid keypad body with 3×3 dark holes
    // (measured 12 × 16.5 pt on macOS 26.6.2 Calculator).
    Item {
        visible: button.glyph === "mode"
        anchors.centerIn: parent
        width: 12
        height: 16.5
        // Outer rounded calculator shell (hollow top, filled bottom).
        Rectangle {
            anchors.fill: parent
            radius: 2.2
            color: "transparent"
            border.width: 1.4
            border.color: button.ink
        }
        // Solid lower keypad body.
        Rectangle {
            x: 0.7
            y: 5.5
            width: parent.width - 1.4
            height: parent.height - 6.2
            bottomLeftRadius: 1.6
            bottomRightRadius: 1.6
            color: button.ink
            // 3×3 dark button dots cut out of the solid keypad (matching macOS 27.3).
            Grid {
                anchors.centerIn: parent
                columns: 3
                columnSpacing: 0.9
                rowSpacing: 0.9
                Repeater {
                    model: 9
                    Rectangle {
                        width: 2.0
                        height: 2.0
                        radius: 1.0
                        color: button.fillColor
                    }
                }
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        onClicked: button.clicked()
    }
}
