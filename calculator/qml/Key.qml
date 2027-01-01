import QtQuick
import QtQuick.Shapes
import Ambrosia

// One round key (a pill when it is wider than tall, as the scientific
// view's are), matched pixel-for-pixel to macOS 26.6.2 Liquid Glass Calculator.
// Every key wears a 1 pt 45-degree diagonal Liquid Glass specular rim
// (peaking at top-left and bottom-right, falling to zero at TR/BL) around
// its neutral fill.
Item {
    id: key

    // What Calc.press takes for it.
    property string name
    property string label
    property string kind: "digit"
    // Drawn instead of a label: "back" (delete) or "sign" (plus over minus).
    property string glyph: ""
    property bool lit: true
    // Set for a moment when its key on the keyboard is pressed.
    property bool flashed: false
    // Stays down (2nd while it is on).
    property bool held: false
    property bool usable: true
    // Dimmed key (e.g. parentheses in Scientific RPN): keeps its fill, dims its label.
    property bool dimmed: false
    // The label's size, when not its kind's.
    property real textSize: 0
    signal pressed()

    readonly property color face: kind === "operator" ? (lit ? "#ff9c00" : "#73716f")
        : kind === "function" ? (lit ? "#9a9896" : "#73716f") : kind === "science" ? "#605c5a" : "#73716f"
    readonly property bool down: usable && !dimmed && (area.pressed || flashed || held)
    property color fillColor: !usable ? "#403f3f" : down ? Qt.lighter(face, kind === "operator" ? 1.25 : 1.5) : face
    // macOS 27.3 true-sRGB 1px vertical Liquid Glass specular meniscus rims.
    readonly property color rimTop: !usable ? "#5a5957"
        : kind === "operator" ? (lit ? "#ffb100" : "#918e8b")
        : kind === "function" ? (lit ? "#b0aeab" : "#918e8b")
        : kind === "science" ? "#807c79"
        : "#918e8b"
    readonly property color rimBottom: !usable ? "#5a5957"
        : kind === "operator" ? (lit ? "#ffb000" : "#8d8b88")
        : kind === "function" ? (lit ? "#adaba8" : "#8d8b88")
        : kind === "science" ? "#787472"
        : "#8d8b88"
    readonly property real cornerRadius: Math.min(width, height) / 2
    // True geometric operator glyphs (÷ × − + =) match macOS SF Symbol stroke weight exactly.
    readonly property bool isOpGlyph: kind === "operator" && textSize === 0 && (label === "÷" || label === "×" || label === "−" || label === "+" || label === "=")

    width: 48
    height: 48
    activeFocusOnTab: key.usable && !key.dimmed
    Accessible.role: Accessible.Button
    Accessible.name: key.name === "back" ? qsTr("Delete")
        : key.name === "ac" ? qsTr("All Clear")
        : key.name === "c" ? qsTr("Clear")
        : key.name === "pct" ? qsTr("Percent")
        : key.name === "neg" ? qsTr("Plus/Minus")
        : (key.label || key.name || key.glyph)
    Keys.onSpacePressed: (event) => { if (key.usable && !key.dimmed) { key.pressed(); event.accepted = true; } }
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (key.usable && !key.dimmed) { key.pressed(); event.accepted = true; } }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (key.usable && !key.dimmed) { key.pressed(); event.accepted = true; } }

    Behavior on fillColor {
        ColorAnimation { duration: Theme.reduceMotion ? 0 : 80 }
    }

    Rectangle {
        visible: key.activeFocus
        anchors.fill: parent
        anchors.margins: -2
        radius: key.cornerRadius + 2
        color: "transparent"
        border.width: 2
        border.color: Theme.accent.bg
        z: 10
    }

    // Exact rounded-rect / circle SVG path for the 45-degree diagonal Liquid Glass rim.
    readonly property string pillPath: {
        const w = width, h = height, r = cornerRadius;
        if (Math.abs(w - h) < 0.5)
            return `M ${r} 0 A ${r} ${r} 0 1 1 ${r} ${h} A ${r} ${r} 0 1 1 ${r} 0 Z`;
        return `M ${r} 0 H ${w - r} A ${r} ${r} 0 0 1 ${w} ${r} V ${h - r} A ${r} ${r} 0 0 1 ${w - r} ${h} H ${r} A ${r} ${r} 0 0 1 0 ${h - r} V ${r} A ${r} ${r} 0 0 1 ${r} 0 Z`;
    }

    // Outer vertical Liquid Glass specular meniscus rim shell.
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            fillGradient: LinearGradient {
                x1: 0
                y1: 0
                x2: 0
                y2: key.height
                GradientStop { position: 0.0; color: key.rimTop }
                GradientStop { position: 0.36; color: key.fillColor }
                GradientStop { position: 0.64; color: key.fillColor }
                GradientStop { position: 1.0; color: key.rimBottom }
            }
            PathSvg { path: key.pillPath }
        }
    }

    // Inner key face inset by 0.5 pt (1 physical px at 2x) for macOS 27.3 crisp meniscus edge.
    Rectangle {
        anchors.fill: parent
        anchors.margins: 0.5
        radius: Math.max(0, key.cornerRadius - 0.5)
        color: key.fillColor
        border.width: key.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
        border.color: key.activeFocus ? Theme.accent.bg : ((Theme.increaseContrast || Theme.showBorders) ? Qt.rgba(1, 1, 1, 0.42) : "transparent")
    }

    readonly property bool isRootGlyph: glyph === "root2" || glyph === "root3" || glyph === "rooty" || glyph === "rootx"
    readonly property string rootIdx: glyph === "root2" ? "2" : glyph === "root3" ? "3" : glyph === "rooty" ? "y" : glyph === "rootx" ? "x" : ""
    readonly property string rootArg: glyph === "rootx" ? "y" : "x"

    Text {
        readonly property int _px: key.textSize > 0 ? Math.round(key.textSize)
            : key.kind === "science" ? 16
            : key.label === "%" ? 27
            : key.label.length > 1 ? 22
            : 22
        visible: key.glyph === "" && !key.isOpGlyph && key.label !== "."
        anchors.centerIn: parent
        text: key.label
        textFormat: key.kind === "science" ? Text.RichText : Text.PlainText
        color: !key.usable ? "#888787" : key.dimmed ? "#a2a2a1" : "#ffffff"
        font.family: Theme.uiFont
        font.pixelSize: _px
        font.weight: key.kind === "science" ? 500 : key.label === "%" ? 500 : 500
        font.letterSpacing: (key.kind !== "science" && key.label.length > 1 && key.label !== "enter") ? -0.8 : 0
        font.variableAxes: ({ "opsz": _px, "wght": key.kind === "science" ? 550 : key.label === "%" ? 500 : 540 })
        renderType: Text.NativeRendering
    }

    // Crisp macOS radical sign with vinculum overbar for ²√x, ³√x, ʸ√x.
    Item {
        visible: key.isRootGlyph
        anchors.centerIn: parent
        width: 30
        height: 24
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: !key.usable ? "#888787" : key.dimmed ? "#a2a2a1" : "#ffffff"
                strokeWidth: 1.7
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: "M7.4 13.0L9.5 12.0L12.0 19.6L15.2 4.2H24.6" }
            }
        }
        Text {
            x: key.rootIdx === "y" ? 4.4 : 4.2
            y: key.rootIdx === "y" ? 1.5 : 2.0
            text: key.rootIdx
            color: !key.usable ? "#888787" : key.dimmed ? "#a2a2a1" : "#ffffff"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 500
            font.variableAxes: ({ "opsz": 11, "wght": 550 })
            renderType: Text.NativeRendering
        }
        Text {
            x: 15.8
            y: 3.5
            text: key.rootArg
            color: !key.usable ? "#888787" : key.dimmed ? "#a2a2a1" : "#ffffff"
            font.family: Theme.uiFont
            font.pixelSize: 17
            font.weight: 500
            font.variableAxes: ({ "opsz": 17, "wght": 550 })
            renderType: Text.NativeRendering
        }
    }

    // Crisp round decimal dot matching macOS 27.3 Calculator independent of UI font metrics.
    Rectangle {
        visible: key.glyph === "" && !key.isOpGlyph && key.label === "."
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: 0.5
        anchors.verticalCenterOffset: 7
        width: 3.5
        height: 3.5
        radius: 1.75
        color: !key.usable ? "#888787" : key.dimmed ? "#a2a2a1" : "#f6f6f6"
    }

    // Crisp macOS geometric vector symbols for ÷ × − + =, backspace, and +/−.
    Shape {
        visible: (key.glyph !== "" && !key.isRootGlyph) || key.isOpGlyph
        anchors.centerIn: parent
        width: 26
        height: 26
        preferredRendererType: Shape.CurveRenderer

        // Delete (backspace): tag pointing left with a cross inside (measured 22 × 18.5 pt).
        ShapePath {
            strokeColor: key.glyph === "back" ? "#f8f8f8" : "transparent"
            strokeWidth: 1.9
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: "M9.0 4.2h10.8a2.5 2.5 0 0 1 2.5 2.5v12.6a2.5 2.5 0 0 1-2.5 2.5H9.0a2.2 2.2 0 0 1-1.7-.8L1.8 13l5.5-8.0a2.2 2.2 0 0 1 1.7-.8ZM11.4 9.2l6.6 7.6M18.0 9.2l-6.6 7.6" }
        }
        // Sign (+/−): tilted slash with compact + top-left and − bottom-right (macOS 27.3).
        ShapePath {
            strokeColor: key.glyph === "sign" ? "#f6f6f6" : "transparent"
            strokeWidth: 1.55
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathSvg { path: "M4.5 7.8h5.4M7.2 5.1v5.4M19.0 5.6L7.4 19.6M15.2 17.4h5.6" }
        }
        // Operator strokes: ÷ × − + = (measured on macOS 26.6.2: 2.0 pt crisp white stroke).
        ShapePath {
            strokeColor: key.isOpGlyph ? "#ffffff" : "transparent"
            strokeWidth: 2.0
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathSvg {
                path: key.label === "÷" ? "M5.5 13.0H20.5"
                    : key.label === "×" ? "M7.2 7.2L18.8 18.8M18.8 7.2L7.2 18.8"
                    : key.label === "−" ? "M5.5 13.0H20.5"
                    : key.label === "+" ? "M5.5 13.0H20.5M13.0 5.5V20.5"
                    : key.label === "=" ? "M6.5 9.6H19.5M6.5 16.4H19.5"
                    : ""
            }
        }
        // Division dots for ÷.
        ShapePath {
            strokeWidth: -1
            fillColor: key.isOpGlyph && key.label === "÷" ? "#ffffff" : "transparent"
            PathSvg { path: "M13.0 6.1a1.55 1.55 0 1 0 0 3.1a1.55 1.55 0 1 0 0-3.1ZM13.0 16.8a1.55 1.55 0 1 0 0 3.1a1.55 1.55 0 1 0 0-3.1Z" }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: key.usable && !key.dimmed
        onClicked: key.pressed()
    }
}
