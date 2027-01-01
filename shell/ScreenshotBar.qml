import Quickshell
import QtQuick
import QtQuick.Shapes
import Ambrosia

// The macOS 27.3 ⇧⌘5 floating Liquid Glass Screenshot & Screen Recording toolbar:
// 547×50 pt rounded rectangle (radius 16) with close circle, 3 capture modes
// (Entire Screen, Selected Window, Selected Portion), separator, 3 record modes
// (with circular record badge), separator, Options ⌄ pop-up menu, and primary
// Capture / Record action button (radius 10).
Item {
    id: bar
    LayoutMirroring.enabled: Tr.isRtl
    LayoutMirroring.childrenInherit: true

    // "screen" | "window" | "region" | "record-screen" | "record-window" | "record-region"
    property string mode: "screen"
    property string saveTo: "desktop"       // "desktop" | "documents" | "clipboard" | "preview"
    property int timerSeconds: 0            // 0 | 5 | 10
    property bool showThumbnail: true
    property bool showPointer: false
    property int countdown: 0
    property ShellScreen screen: null
    property string hoveredTip: ""
    property real hoveredCx: 0

    readonly property bool recordingMode: mode.startsWith("record-")
    readonly property color ink: Theme.increaseContrast
        ? (Theme.dark ? "#f0f0f0" : "#111111")
        : (Theme.dark ? "#909090" : "#7c7c7c")
    readonly property color selectedInk: Theme.increaseContrast
        ? (Theme.dark ? "#ffffff" : "#000000")
        : (Theme.dark ? "#a4a4a4" : "#686868")
    readonly property color sepColor: Theme.increaseContrast
        ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.32))
        : (Theme.dark ? "#575757" : "#d1d1d1")
    readonly property color pillColor: Theme.dark ? "#575757" : "#d1d1d1"
    readonly property color hoverColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.08)

    signal dismissed()
    signal triggered(string mode)
    signal optionsRequested(real globalX, real globalY)

    readonly property Region blurArea: Region { item: bar; radius: 16 }

    width: 548
    height: 50
    Accessible.role: Accessible.ToolBar
    Accessible.name: Tr.t("Screenshot")

    Glass {
        anchors.fill: parent
        material: "clear"
        radius: 16
        tint: Theme.dark ? "#414141" : "#e3e3e3"
        rimColor: "transparent"
        edgeColor: Theme.dark ? "#191919" : "#b3b3b3"
        shadow: Theme.color.shadow.popover
        ring: false
    }

    // Close circle (⊗) at cx=23.5, cy=25.0
    Item {
        anchors.left: parent.left
        anchors.leftMargin: 7.5
        y: 9.0
        width: 32
        height: 32
        Accessible.role: Accessible.Button
        Accessible.name: Tr.t("Close Screenshot")

        Rectangle {
            anchors.centerIn: parent
            width: 16
            height: 16
            radius: 8
            color: closeMouse.pressed
                ? (Theme.dark ? "#b0b0b4" : "#666668")
                : closeMouse.containsMouse
                    ? (Theme.dark ? "#a0a0a4" : "#747476")
                    : bar.ink

            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: Theme.dark ? "#414141" : "#e3e3e3"
                    strokeWidth: 1.4
                    capStyle: ShapePath.RoundCap
                    fillColor: "transparent"
                    startX: 5.4; startY: 5.4
                    PathLine { x: 10.6; y: 10.6 }
                }
                ShapePath {
                    strokeColor: Theme.dark ? "#414141" : "#e3e3e3"
                    strokeWidth: 1.4
                    capStyle: ShapePath.RoundCap
                    fillColor: "transparent"
                    startX: 10.6; startY: 5.4
                    PathLine { x: 5.4; y: 10.6 }
                }
            }
        }
        MouseArea {
            id: closeMouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: bar.dismissed()
        }
    }

    // Reusable vector mode button matching macOS 26.6.2 geometry pixel-for-pixel.
    component ModeButton: Item {
        id: btn
        required property string key
        required property string kind    // "screen" | "window" | "region"
        property string tip: ""
        property bool recordBadge: false
        property real cx: 0

        readonly property bool selected: bar.mode === key
        readonly property color glyphInk: selected ? bar.selectedInk : bar.ink
        readonly property real iconW: recordBadge ? 33.0 : 28.0
        readonly property real iconH: recordBadge ? 24.0 : 21.5

        anchors.left: parent.left
        anchors.leftMargin: cx - width / 2
        y: 7.0
        width: 44
        height: 36
        Accessible.role: Accessible.RadioButton
        Accessible.name: tip
        Accessible.checked: selected

        Rectangle {
            anchors.fill: parent
            radius: 8
            color: btn.selected ? bar.pillColor : (btnMouse.containsMouse ? bar.hoverColor : "transparent")
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: btn.selected
                ? Theme.accent.bg
                : (Theme.dark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(0, 0, 0, 0.26))
        }

        // Main 28x21.5 screen/window/portion glyph aligned to macOS 27.3 exact y=14.5 pt.
        // Center the 28 pt frame inside the 44 pt pill (record badge overhangs 2.5 pt right, matching macOS).
        Item {
            anchors.fill: parent
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true

            Item {
                id: glyphBox
                width: btn.iconW
                height: btn.iconH
                x: (parent.width - 28.0) / 2
                y: 7.5

            // Solid rounded rectangle frame for Screen & Window (no badge)
            Rectangle {
                visible: btn.kind !== "region" && !btn.recordBadge
                x: 0; y: 0
                width: 28.0
                height: 21.5
                radius: 4.5
                color: "transparent"
                border.width: 1.75
                border.color: btn.glyphInk
            }

            // Open-corner rounded frame for Screen & Window WITH Record badge
            // (stops cleanly around the circular record badge with zero opaque knockout!)
            Shape {
                visible: btn.kind !== "region" && btn.recordBadge
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeColor: btn.glyphInk
                    strokeWidth: 1.75
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    fillColor: "transparent"
                    // Start near bottom edge just left of record badge, go left -> up -> top -> right -> down stopping above badge
                    startX: 16.8; startY: 20.6
                    PathLine { x: 4.9; y: 20.6 }
                    PathQuad { x: 0.9; y: 16.6; controlX: 0.9; controlY: 20.6 }
                    PathLine { x: 0.9; y: 4.9 }
                    PathQuad { x: 4.9; y: 0.9; controlX: 0.9; controlY: 0.9 }
                    PathLine { x: 22.6; y: 0.9 }
                    PathQuad { x: 26.6; y: 4.9; controlX: 26.6; controlY: 0.9 }
                    PathLine { x: 26.6; y: 8.8 }
                }
            }

            // Top menu bar divider line for Entire Screen
            Rectangle {
                visible: btn.kind === "screen"
                x: 1.5
                y: 4.5
                width: 24.5
                height: 1.6
                color: btn.glyphInk
            }

            // Dock pill at bottom of Entire Screen
            Rectangle {
                visible: btn.kind === "screen"
                x: 4.8
                y: 14.3
                width: btn.recordBadge ? 13.6 : 18.0
                height: 3.4
                radius: 1.5
                color: btn.glyphInk
            }

            // 3 traffic-light dots at top-left of Selected Window
            Row {
                visible: btn.kind === "window"
                x: 4.2
                y: 4.2
                spacing: 1.8
                Repeater {
                    model: 3
                    Rectangle { width: 2.0; height: 2.0; radius: 1.0; color: btn.glyphInk }
                }
            }

            // Dashed rounded rectangle for Selected Portion (closed, or open at BR for Record badge)
            Shape {
                visible: btn.kind === "region"
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer

                // Top-left corner + top edge dashes + top-right corner + left edge + bottom-left & bottom dashes
                ShapePath {
                    strokeColor: btn.glyphInk
                    strokeWidth: 1.75
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    fillColor: "transparent"
                    // TL corner
                    startX: 0.9; startY: 5.2
                    PathQuad { x: 4.8; y: 0.9; controlX: 0.9; controlY: 0.9 }
                    // Top dash 1
                    PathMove { x: 7.7; y: 0.9 }
                    PathLine { x: 11.7; y: 0.9 }
                    // Top dash 2
                    PathMove { x: 14.8; y: 0.9 }
                    PathLine { x: 18.8; y: 0.9 }
                    // TR corner
                    PathMove { x: 21.8; y: 0.9 }
                    PathQuad { x: 26.6; y: 5.2; controlX: 26.6; controlY: 0.9 }
                    // Left edge middle dash
                    PathMove { x: 0.9; y: 8.3 }
                    PathLine { x: 0.9; y: 12.6 }
                    // BL corner
                    PathMove { x: 0.9; y: 15.8 }
                    PathQuad { x: 4.8; y: 20.6; controlX: 0.9; controlY: 20.6 }
                    // Bottom dash 1
                    PathMove { x: 7.7; y: 20.6 }
                    PathLine { x: 11.7; y: 20.6 }
                }

                // Right/bottom dashes shown only when there is no Record badge at BR
                ShapePath {
                    strokeColor: btn.recordBadge ? "transparent" : btn.glyphInk
                    strokeWidth: 1.75
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    fillColor: "transparent"
                    // Right edge middle dash
                    startX: 26.6; startY: 8.3
                    PathLine { x: 26.6; y: 12.6 }
                    // Bottom dash 2
                    PathMove { x: 14.8; y: 20.6 }
                    PathLine { x: 18.8; y: 20.6 }
                    // BR corner
                    PathMove { x: 26.6; y: 15.8 }
                    PathQuad { x: 21.8; y: 20.6; controlX: 26.6; controlY: 20.6 }
                }

                // Right-edge short dash above Record badge + full bottom dash 2 when Record badge is present
                ShapePath {
                    strokeColor: btn.recordBadge ? btn.glyphInk : "transparent"
                    strokeWidth: 1.75
                    capStyle: ShapePath.RoundCap
                    fillColor: "transparent"
                    startX: 26.6; startY: 8.3
                    PathLine { x: 26.6; y: 9.4 }
                    PathMove { x: 14.8; y: 20.6 }
                    PathLine { x: 18.4; y: 20.6 }
                }
            }

            // Circular Record badge bottom-right (transparent around ring so Liquid Glass shines through!)
            Rectangle {
                visible: btn.recordBadge
                x: btn.iconW - 12.2
                y: btn.iconH - 12.2
                width: 11.8
                height: 11.8
                radius: 5.9
                color: "transparent"
                border.width: 1.55
                border.color: btn.glyphInk

                Rectangle {
                    anchors.centerIn: parent
                    width: 6.4
                    height: 6.4
                    radius: 3.2
                    color: btn.glyphInk
                }
            }
            }
        }

        MouseArea {
            id: btnMouse
            anchors.fill: parent
            hoverEnabled: true
            onEntered: {
                bar.hoveredTip = btn.tip;
                bar.hoveredCx = btn.cx;
            }
            onExited: {
                if (bar.hoveredTip === btn.tip) bar.hoveredTip = "";
            }
            onClicked: bar.mode = btn.key
        }
    }

    // 3 Capture modes: cx = 65.0, 113.0, 161.0 (measured live macOS 27.3)
    ModeButton { key: "screen"; kind: "screen"; tip: Tr.t("Capture Entire Screen"); cx: 65.0 }
    ModeButton { key: "window"; kind: "window"; tip: Tr.t("Capture Selected Window"); cx: 113.0 }
    ModeButton { key: "region"; kind: "region"; tip: Tr.t("Capture Selected Portion"); cx: 161.0 }

    // Separator 1 at x=190.5
    Rectangle { anchors.left: parent.left; anchors.leftMargin: 190.5; y: 14.0; width: 1; height: 23; color: bar.sepColor }

    // 3 Record modes: 28 pt frame centered at cx = 227.0, 284.0, 341.0 (57 pt pitch; badge overhangs 2.5 pt right)
    ModeButton { key: "record-screen"; kind: "screen"; tip: Tr.t("Record Entire Screen"); recordBadge: true; cx: 227.0 }
    ModeButton { key: "record-window"; kind: "window"; tip: Tr.t("Record Selected Window"); recordBadge: true; cx: 284.0 }
    ModeButton { key: "record-region"; kind: "region"; tip: Tr.t("Record Selected Portion"); recordBadge: true; cx: 341.0 }

    // Hover tooltip above the hovered mode icon (invisible at rest).
    Rectangle {
        id: modeTip
        visible: bar.hoveredTip !== ""
        y: -26
        x: Math.max(4, Math.min(bar.width - width - 4, Math.round((Tr.isRtl ? (bar.width - bar.hoveredCx) : bar.hoveredCx) - width / 2)))
        width: modeTipLabel.implicitWidth + 16
        height: 20
        radius: 6
        color: Theme.dark ? Qt.rgba(0.18, 0.18, 0.19, 0.94) : Qt.rgba(0.97, 0.97, 0.98, 0.96)
        border.width: 0.5
        border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.14)

        Label {
            id: modeTipLabel
            anchors.centerIn: parent
            text: bar.hoveredTip
            style: Theme.text.caption
            font.pixelSize: 11
            color: Theme.color.label.primary
        }
    }

    // Separator 2 at x=375.5
    Rectangle { anchors.left: parent.left; anchors.leftMargin: 375.5; y: 14.0; width: 1; height: 23; color: bar.sepColor }

    // Options ⌄ pop-up trigger: x=384.5..456.5
    Item {
        id: optBtn
        anchors.left: parent.left
        anchors.leftMargin: 384.5
        y: 7.5
        width: 72
        height: 36

        Rectangle {
            anchors.fill: parent
            radius: 10
            color: optMouse.pressed ? bar.pillColor : (optMouse.containsMouse ? bar.hoverColor : "transparent")
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.34) : Qt.rgba(0, 0, 0, 0.28)
        }

        Row {
            anchors.centerIn: parent
            spacing: 5.5

            Label {
                text: Tr.t("Options")
                style: Theme.text.body
                font.weight: Font.Normal
                color: bar.ink
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0
            }
            Shape {
                width: 7.5
                height: 4.5
                anchors.verticalCenter: parent.verticalCenter
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: bar.ink
                    strokeWidth: 1.35
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    fillColor: "transparent"
                    startX: 0.75; startY: 0.9
                    PathLine { x: 3.75; y: 3.8 }
                    PathLine { x: 6.75; y: 0.9 }
                }
            }
        }

        MouseArea {
            id: optMouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: {
                const pt = optBtn.mapToItem(null, 0, 0);
                bar.optionsRequested(pt.x, pt.y);
            }
        }
    }

    // Primary Capture / Record button: x=464.5, y=7.0, 76x36, concentric rounded rect radius=10.5 (macOS 27.3)
    Rectangle {
        id: actionBtn
        anchors.left: parent.left
        anchors.leftMargin: 464.5
        y: 7.0
        width: 76
        height: 36
        radius: 10.5
        color: actMouse.pressed
            ? Theme.accent.pressed
            : (Theme.accentName === "blue" && !Theme.increaseContrast
                ? (Theme.dark ? "#00c4ff" : "#007bee")
                : Theme.accent.bg)
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.55) : Qt.rgba(0, 0, 0, 0.35)

        Label {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0
            text: bar.countdown > 0 ? (bar.countdown + "s") : (bar.recordingMode ? Tr.t("Record") : Tr.t("Capture"))
            style: Theme.text.body
            font.pixelSize: 13
            font.weight: Font.Medium
            color: Theme.accent.fg
        }

        MouseArea {
            id: actMouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: bar.triggered(bar.mode)
        }
    }
}
