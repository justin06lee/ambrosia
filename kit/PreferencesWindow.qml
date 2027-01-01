import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import QtQuick.Effects
import Ambrosia

// A Mac app's Settings window, as an app of ours shows its own from the
// menu named for it (Preferences.qml shows it). Measured in true sRGB from
// live macOS 26 Finder Settings (Dark & Light, 2× Retina): 377 wide frameless
// rounded window (radius 16) with unified 32 pt title bar (red close + unlit
// yellow/green lights, centered bold 13 pt title) seamless into a 56 pt tab
// strip (total 88 pt header, #312e2c Dark / #ffffff Light), 0.5 pt hairline
// (#3a3837 / #e8e8e8), then the tab's page on #292623 / #ffffff.
Window {
    id: prefs

    // [{ title, glyph, page }]: the tab's name, its glyph (one of `glyphs`
    // by name, or { stroke, fill } paths in a 24 box) and its page, a
    // Component whose root says how tall it is (implicitHeight).
    property var tabs: []
    property int current: 0
    property string helpTitle: ""
    property string helpBody: ""
    function showHelp(title, body) {
        helpTitle = title || qsTr("Help");
        helpBody = body || "";
    }
    function dismissHelp() {
        helpTitle = "";
        helpBody = "";
    }
    onCurrentChanged: dismissHelp()

    readonly property real titleBar: 32
    readonly property real bar: titleBar
    // Follows Theme.dark (bound by each app's Appearance) and can be overridden.
    property bool dark: Theme.dark
    property bool forceActive: false
    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || forceActive
    onActiveChanged: if (active) menusOpen = 0
    readonly property QtObject colors: dark ? Theme.darkColors : Theme.lightColors
    // Neutral dark defaults so all PreferencesWindow apps share one consistent ground
    // (real desktop wallpaper tinting is tracked separately in docs/GAPS.md).
    property color strip: dark ? Theme.tintGround("#2d2d2c", 0.020, dark) : "#ffffff"
    property color ground: dark ? Theme.tintGround("#242323", 0.022, dark) : "#ffffff"
    property color hairline: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#7d7c7a" : "#8c8c8c") : (dark ? "#383636" : "#e5e5e5")
    property color accent: Theme.accentName === "blue" ? (dark ? "#0d87ff" : "#0170f5") : Theme.accent.bg
    property bool tabPill: true
    property real iconScale: 1.0
    readonly property color titleInk: looksActive ? (dark ? "#a6a4a2" : "#565656")
                                                  : (dark ? "#6d6b69" : "#b0b0b0")
    // One page: no strip of tabs over it (Notes' Settings).
    readonly property bool stripped: tabs.length < 2
    readonly property real stripHeight: stripped ? 0 : 56
    readonly property real headerHeight: titleBar + stripHeight

    // The glyphs tabs are commonly given, drawn by us in a 24 box.
    readonly property var glyphs: ({
        gear: { width: 1.5, stroke: "M10.19 4.72L10.65 2.50L13.35 2.50L13.81 4.72A7.50 7.50 0 0 1 15.87 5.57L17.76 4.32L19.68 6.24L18.43 8.13A7.50 7.50 0 0 1 19.28 10.19L21.50 10.65L21.50 13.35L19.28 13.81A7.50 7.50 0 0 1 18.43 15.87L19.68 17.76L17.76 19.68L15.87 18.43A7.50 7.50 0 0 1 13.81 19.28L13.35 21.50L10.65 21.50L10.19 19.28A7.50 7.50 0 0 1 8.13 18.43L6.24 19.68L4.32 17.76L5.57 15.87A7.50 7.50 0 0 1 4.72 13.81L2.50 13.35L2.50 10.65L4.72 10.19A7.50 7.50 0 0 1 5.57 8.13L4.32 6.24L6.24 4.32L8.13 5.57A7.50 7.50 0 0 1 10.19 4.72ZM15.10 12.00A3.10 3.10 0 1 0 8.90 12.00A3.10 3.10 0 1 0 15.10 12.00Z" },
        gears: { width: 1.15, stroke: "M11.89 8.28L13.70 8.41L13.70 10.79L11.89 10.92A5.45 5.45 0 0 1 11.27 12.41L12.46 13.78L10.78 15.46L9.41 14.27A5.45 5.45 0 0 1 7.92 14.89L7.79 16.70L5.41 16.70L5.28 14.89A5.45 5.45 0 0 1 3.79 14.27L2.42 15.46L0.74 13.78L1.93 12.41A5.45 5.45 0 0 1 1.31 10.92L-0.50 10.79L-0.50 8.41L1.31 8.28A5.45 5.45 0 0 1 1.93 6.79L0.74 5.42L2.42 3.74L3.79 4.93A5.45 5.45 0 0 1 5.28 4.31L5.41 2.50L7.79 2.50L7.92 4.31A5.45 5.45 0 0 1 9.41 4.93L10.78 3.74L12.46 5.42L11.27 6.79A5.45 5.45 0 0 1 11.89 8.28ZM9.15 9.60A2.55 2.55 0 1 0 4.05 9.60A2.55 2.55 0 1 0 9.15 9.60ZM23.17 16.87L24.49 17.44L23.79 19.12L22.46 18.59A3.60 3.60 0 0 1 21.79 19.26L22.32 20.59L20.64 21.29L20.07 19.97A3.60 3.60 0 0 1 19.13 19.97L18.56 21.29L16.88 20.59L17.41 19.26A3.60 3.60 0 0 1 16.74 18.59L15.41 19.12L14.71 17.44L16.03 16.87A3.60 3.60 0 0 1 16.03 15.93L14.71 15.36L15.41 13.68L16.74 14.21A3.60 3.60 0 0 1 17.41 13.54L16.88 12.21L18.56 11.51L19.13 12.83A3.60 3.60 0 0 1 20.07 12.83L20.64 11.51L22.32 12.21L21.79 13.54A3.60 3.60 0 0 1 22.46 14.21L23.79 13.68L24.49 15.36L23.17 15.93A3.60 3.60 0 0 1 23.17 16.87ZM21.25 16.40A1.65 1.65 0 1 0 17.95 16.40A1.65 1.65 0 1 0 21.25 16.40Z" },
        sidebar: { width: 1.3, stroke: "M3.8 4.0h16.4a2.8 2.8 0 0 1 2.8 2.8v10.4a2.8 2.8 0 0 1-2.8 2.8H3.8A2.8 2.8 0 0 1 1.0 17.2V6.8A2.8 2.8 0 0 1 3.8 4.0zM8.6 4.0v16.0M3.6 8.0h2.5M3.6 11.2h2.5M3.6 14.4h2.5" },
        document: { stroke: "M7 3.5h6.5L18.5 8.5v10.5a1.5 1.5 0 0 1-1.5 1.5H7a1.5 1.5 0 0 1-1.5-1.5V5A1.5 1.5 0 0 1 7 3.5zM13.5 3.5V8.5h5" },
        folder: { stroke: "M3.5 7.2a2 2 0 0 1 2-2h3.6l2 2.3h7.4a2 2 0 0 1 2 2v7.8a2 2 0 0 1-2 2h-13a2 2 0 0 1-2-2z" },
        pictures: {
            width: 1.5,
            stroke: "M7.2 6.8h13.5a2.3 2.3 0 0 1 2.3 2.3v9.4a2.3 2.3 0 0 1-2.3 2.3H7.2a2.3 2.3 0 0 1-2.3-2.3V9.1a2.3 2.3 0 0 1 2.3-2.3zM4.9 16.8H3.3a2.3 2.3 0 0 1-2.3-2.3V5.1a2.3 2.3 0 0 1 2.3-2.3h13.5a2.3 2.3 0 0 1 2.3 2.3v1.6",
            fill: "M8.6 10.7a1.45 1.45 0 1 0 2.9 0a1.45 1.45 0 1 0-2.9 0zM4.9 18.0l4.2-3.5 2.7 2.2 4.6-4.7 6.6 6.0v0.5a2.3 2.3 0 0 1-2.3 2.3H7.2a2.3 2.3 0 0 1-2.3-2.3z"
        },
        page: { width: 1.5, stroke: "M6.5 2.4h7.3L19.2 7.8v11.6a1.7 1.7 0 0 1-1.7 1.7H6.5a1.7 1.7 0 0 1-1.7-1.7V4.1a1.7 1.7 0 0 1 1.7-1.7zM13.8 2.4v5.4h5.4M8.4 11.8h7.2M8.4 15.2h7.2" },
        accounts: { stroke: "M15.6 14.3a3.6 3.6 0 1 1 0-4.6v4.6a2.3 2.3 0 0 0 4.6-.5V12a8.2 8.2 0 1 0-2.7 6.1" },
        cube: { width: 1.5, stroke: "M12 1.8L21.0 7.0v10.4L12 22.6L3.0 17.4V7.0zM12 12.2v10.4M12 12.2L21.0 7.0M12 12.2L3.0 7.0" },
        install: { stroke: "M12 3.5v10.5M8.5 10.5L12 14l3.5-3.5M7 9.5H5.5a1.5 1.5 0 0 0-1.5 1.5v7.5a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V11a1.5 1.5 0 0 0-1.5-1.5H17" },
        cloud: { stroke: "M6.8 18.2h10.8a3.9 3.9 0 0 0 .5-7.77A5.6 5.6 0 0 0 7.2 9.4a4.2 4.2 0 0 0-.4 8.8z" },
        bubble: { stroke: "M12 4.2c-4.7 0-8.4 3.1-8.4 7 0 2.1 1.1 4 2.8 5.2-.2 1.3-.9 2.4-1.8 3.2 1.8-.1 3.5-.7 4.7-1.6.9.2 1.8.3 2.7.3 4.7 0 8.4-3.1 8.4-7s-3.7-7.1-8.4-7.1z" },
        play: { stroke: "M12 3.2a8.8 8.8 0 1 0 0 17.6a8.8 8.8 0 1 0 0-17.6z", fill: "M10.1 8.6L16.1 12L10.1 15.4Z" },
        people: { stroke: "M6.2 8.2a2.8 2.8 0 1 0 5.6 0a2.8 2.8 0 1 0-5.6 0zM3.6 18.5a5.4 5.4 0 0 1 10.8 0M13.9 9.2a2.3 2.3 0 1 0 4.6 0a2.3 2.3 0 1 0-4.6 0zM15.4 13.8a4.5 4.5 0 0 1 5 4.7" },
    })

    flags: Qt.Window | Qt.FramelessWindowHint
    // As tall as the unified header + page; fixed (no zoom, no resizing by hand).
    readonly property real tall: headerHeight + 0.5 + (page.item?.implicitHeight ?? 100)
    // Finder Settings' width; Preview's is 500.
    property real wide: 377
    width: wide
    height: tall
    minimumWidth: wide
    maximumWidth: wide
    minimumHeight: tall
    maximumHeight: tall
    color: "transparent"

    Rectangle {
        anchors.fill: parent
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        radius: 16
        color: prefs.ground
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders)
            ? (prefs.dark ? "#8c8a8a" : "#8c8c8c")
            : (prefs.dark ? "#28ffffff" : "#18000000")
        clip: true

        // Unified seamless header: 32 pt title bar + 56 pt tab strip (88 pt total).
        Rectangle {
            id: header
            width: parent.width
            height: prefs.headerHeight
            topLeftRadius: 16
            topRightRadius: 16
            color: prefs.strip

            DragHandler {
                target: null
                onActiveChanged: if (active) prefs.startSystemMove()
            }

            // Traffic lights: red close lit, yellow & green disabled (macOS 26 Settings).
            Row {
                anchors.left: parent.left
                anchors.leftMargin: 9
                y: 9
                spacing: 9
                HoverHandler { id: lightHover }

                Rectangle {
                    id: closeLight
                    width: 14
                    height: 14
                    radius: 7
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Close")
                    readonly property bool lit: prefs.looksActive || lightHover.hovered
                    color: closeLight.lit ? (prefs.dark ? "#d8483e" : "#de5248") : (prefs.dark ? "#575655" : "#e7e7ea")
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 0.75
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: closeLight.lit ? (prefs.dark ? "#f7594f" : "#fc7066") : (prefs.dark ? "#5c5b5a" : "#ececef") }
                            GradientStop { position: 0.50; color: closeLight.lit ? (prefs.dark ? "#f45549" : "#fa7e76") : (prefs.dark ? "#555453" : "#e5e5e8") }
                            GradientStop { position: 1.0; color: closeLight.lit ? (prefs.dark ? "#ef6961" : "#f7918a") : (prefs.dark ? "#525150" : "#e1e1e5") }
                        }
                        border.width: !closeLight.lit && !prefs.dark ? 0.5 : 0
                        border.color: "#d2d1d5"
                    }
                    Text {
                        visible: lightHover.hovered || (Theme.differentiateWithoutColor && closeLight.lit)
                        anchors.centerIn: parent
                        text: "×"
                        font.pixelSize: 10
                        font.weight: Font.Bold
                        color: "#4c0000"
                        renderType: Text.NativeRendering
                    }
                    TapHandler { onTapped: prefs.close() }
                }
                Repeater {
                    model: 2
                    Rectangle {
                        width: 14
                        height: 14
                        radius: 7
                        color: prefs.dark ? "#575655" : "#f0f0f2"
                        border.width: prefs.dark ? 0.5 : 0.75
                        border.color: prefs.dark ? "#6b6a69" : "#d4d3d7"
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 0.75
                            radius: width / 2
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: prefs.dark ? "#5c5b5a" : "#f5f5f7" }
                                GradientStop { position: 0.55; color: prefs.dark ? "#555453" : "#efeff1" }
                                GradientStop { position: 1.0; color: prefs.dark ? "#525150" : "#ebecef" }
                            }
                        }
                    }
                }
            }

            // Bold 13 pt title in the top 32 pt bar: centered over tabs, leading-aligned
            // at 84.5 pt after the traffic lights on single-page Settings windows.
            Text {
                anchors.left: prefs.stripped ? parent.left : undefined
                anchors.leftMargin: prefs.stripped ? 84.5 : 0
                anchors.horizontalCenter: prefs.stripped ? undefined : parent.horizontalCenter
                y: Math.round((prefs.titleBar - height) / 2) + (prefs.stripped ? 0.5 : -0.5)
                text: prefs.title
                textFormat: Text.PlainText
                color: prefs.titleInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Bold
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, prefs.dark)
                renderType: Text.NativeRendering
            }

            // Tab strip (y = 32..80, 48 pt tall selected pill).
            Row {
                id: row
                visible: !prefs.stripped
                anchors.horizontalCenter: parent.horizontalCenter
                y: prefs.titleBar
                spacing: 0
                opacity: prefs.looksActive ? 1 : 0.78

                Repeater {
                    model: prefs.tabs

                    Item {
                        id: tab

                        required property var modelData
                        required property int index
                        readonly property bool chosen: index === prefs.current
                        readonly property var shape: typeof modelData.glyph === "string"
                            ? (Object.prototype.hasOwnProperty.call(prefs.glyphs, modelData.glyph) ? prefs.glyphs[modelData.glyph] : ({}))
                            : (modelData.glyph ?? ({}))
                        readonly property color ink: chosen ? (prefs.looksActive ? prefs.accent : prefs.colors.label.primary)
                            : (prefs.dark ? "#a9a9a8" : "#737373")

                        width: Math.max(56, Math.ceil(name.implicitWidth) + 12)
                        height: 48
                        activeFocusOnTab: true
                        Accessible.role: Accessible.PageTab
                        Accessible.name: modelData.title
                        Accessible.selected: tab.chosen
                        Keys.onSpacePressed: prefs.current = tab.index
                        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } prefs.current = tab.index; }
                        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } prefs.current = tab.index; }
                        Keys.onLeftPressed: prefs.stepTab(-1)
                        Keys.onRightPressed: prefs.stepTab(1)

                        Rectangle {
                            visible: tab.activeFocus
                            anchors.fill: parent
                            anchors.margins: -1
                            radius: 9
                            color: "transparent"
                            border.width: 2
                            border.color: Theme.accent.bg
                            z: 10
                        }

                        Rectangle {
                            id: tabLightShadowSrc
                            visible: false
                            anchors.fill: parent
                            anchors.leftMargin: 0.5
                            anchors.rightMargin: 0.5
                            radius: 8
                            color: "#ffffff"
                        }
                        MultiEffect {
                            visible: prefs.tabPill && tab.chosen && !prefs.dark
                            anchors.fill: parent
                            source: tabLightShadowSrc
                            shadowEnabled: true
                            shadowColor: Qt.rgba(0, 0, 0, 0.08)
                            shadowBlur: 0.30
                            shadowVerticalOffset: 1.5
                            shadowHorizontalOffset: 0
                            paddingRect: Qt.rect(6, 4, 6, 8)
                        }
                        Rectangle {
                            id: tabPillRect
                            visible: prefs.tabPill && tab.chosen
                            anchors.fill: parent
                            anchors.leftMargin: 0.5
                            anchors.rightMargin: 0.5
                            radius: 8
                            color: prefs.dark ? "#545251" : "#fdfdfd"
                            gradient: prefs.dark ? darkTabGrad : null
                            border.width: prefs.dark ? 0 : 0.5
                            border.color: "#eeeeee"
                            Gradient {
                                id: darkTabGrad
                                GradientStop { position: 0.0; color: "#5c5a59" }
                                GradientStop { position: 0.20; color: "#545251" }
                                GradientStop { position: 1.0; color: "#504e4d" }
                            }

                            Shape {
                                visible: prefs.dark
                                anchors.fill: parent
                                preferredRendererType: Shape.CurveRenderer
                                ShapePath {
                                    fillColor: "transparent"
                                    strokeWidth: 1.0
                                    strokeGradient: LinearGradient {
                                        x1: 0; y1: 0
                                        x2: 0; y2: tab.height
                                        GradientStop { position: 0.0; color: "#787675" }
                                        GradientStop { position: 0.14; color: "#565453" }
                                        GradientStop { position: 0.86; color: "#565453" }
                                        GradientStop { position: 1.0; color: "#848281" }
                                    }
                                    PathMove { x: 8; y: 0.5 }
                                    PathLine { x: tabPillRect.width - 8; y: 0.5 }
                                    PathArc { x: tabPillRect.width - 0.5; y: 8; radiusX: 7.5; radiusY: 7.5 }
                                    PathLine { x: tabPillRect.width - 0.5; y: tab.height - 8 }
                                    PathArc { x: tabPillRect.width - 8; y: tab.height - 0.5; radiusX: 7.5; radiusY: 7.5 }
                                    PathLine { x: 8; y: tab.height - 0.5 }
                                    PathArc { x: 0.5; y: tab.height - 8; radiusX: 7.5; radiusY: 7.5 }
                                    PathLine { x: 0.5; y: 8 }
                                    PathArc { x: 8; y: 0.5; radiusX: 7.5; radiusY: 7.5 }
                                }
                            }
                        }

                        Shape {
                            x: (tab.width - 24) / 2
                            y: 4
                            width: 24
                            height: 24
                            scale: (tab.shape.scale ?? 1.0) * (tab.modelData.glyph === "gear" || tab.modelData.glyph === "gears" ? prefs.iconScale : 1.0)
                            preferredRendererType: Shape.CurveRenderer

                            ShapePath {
                                strokeColor: tab.shape.stroke ? tab.ink : "transparent"
                                strokeWidth: tab.shape.width ?? 1.55
                                fillColor: "transparent"
                                capStyle: ShapePath.RoundCap
                                joinStyle: ShapePath.RoundJoin
                                PathSvg { path: tab.shape.stroke ?? "" }
                            }
                            ShapePath {
                                strokeColor: "transparent"
                                fillColor: (tab.chosen && tab.shape.activeFill) || tab.shape.fill ? tab.ink : "transparent"
                                fillRule: ShapePath.WindingFill
                                PathSvg { path: (tab.chosen && tab.shape.activeFill) ? tab.shape.activeFill : (tab.shape.fill ?? "") }
                            }
                        }
                        Text {
                            id: name
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 40 - baselineOffset
                            text: tab.modelData.title
                            textFormat: Text.PlainText
                            color: tab.ink
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            font.weight: 500
                            font.letterSpacing: Theme.trackingFor(11, text)
                            font.variableAxes: Theme.axesFor(11, prefs.dark, 500)
                            renderType: Text.NativeRendering
                        }
                        TapHandler { onTapped: prefs.current = tab.index }
                    }
                }
            }
        }
        Rectangle {
            y: prefs.headerHeight
            width: parent.width
            height: 0.5
            color: prefs.hairline
        }
        Loader {
            id: page
            y: prefs.headerHeight + 0.5
            width: parent.width
            sourceComponent: (Array.isArray(prefs.tabs) && prefs.current >= 0 && prefs.current < prefs.tabs.length) ? (prefs.tabs[prefs.current]?.page ?? null) : null
        }

        // In-window Help sheet triggered by tab HelpCircle (?) buttons.
        Rectangle {
            visible: prefs.helpTitle !== ""
            anchors.fill: parent
            z: 50
            color: prefs.dark ? Qt.rgba(0, 0, 0, 0.45) : Qt.rgba(0, 0, 0, 0.22)
            MouseArea {
                anchors.fill: parent
                onClicked: prefs.dismissHelp()
            }
            Rectangle {
                anchors.centerIn: parent
                width: Math.min(parent.width - 48, 360)
                height: helpCol.implicitHeight + 36
                radius: 12
                color: prefs.dark ? "#2c2a29" : "#ffffff"
                border.width: 1
                border.color: (Theme.increaseContrast || Theme.showBorders) ? (prefs.dark ? "#9a9a9a" : "#444444") : (prefs.dark ? "#464442" : "#dcdcdc")
                MouseArea { anchors.fill: parent }
                Column {
                    id: helpCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 18
                    spacing: 10
                    Text {
                        width: parent.width
                        text: prefs.helpTitle
                        color: prefs.colors.label.primary
                        font.family: Theme.uiFont
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        font.variableAxes: ({ "opsz": 14 })
                        wrapMode: Text.WordWrap
                        renderType: Text.NativeRendering
                    }
                    Text {
                        width: parent.width
                        text: prefs.helpBody
                        color: prefs.colors.label.secondary
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        font.variableAxes: ({ "opsz": 12 })
                        lineHeight: 1.35
                        wrapMode: Text.WordWrap
                        renderType: Text.NativeRendering
                    }
                    Item {
                        width: parent.width
                        height: 28
                        Rectangle {
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            width: 68
                            height: 24
                            radius: 6
                            color: prefs.accent
                            activeFocusOnTab: true
                            Accessible.role: Accessible.Button
                            Accessible.name: qsTr("Done")
                            Keys.onSpacePressed: prefs.dismissHelp()
                            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } prefs.dismissHelp(); }
                            Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } prefs.dismissHelp(); }
                            Rectangle {
                                visible: parent.activeFocus
                                anchors.fill: parent
                                anchors.margins: -2
                                radius: parent.radius + 2
                                color: "transparent"
                                border.width: 2
                                border.color: Theme.accent.bg
                            }
                            Text {
                                anchors.centerIn: parent
                                text: qsTr("Done")
                                color: "#ffffff"
                                font.family: Theme.uiFont
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                font.variableAxes: ({ "opsz": 12 })
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: prefs.dismissHelp()
                            }
                        }
                    }
                }
            }
        }
    }

    function stepTab(delta) {
        if (tabs.length < 2) return;
        current = (current + delta + tabs.length) % tabs.length;
    }
    function selectTab(idx) {
        if (idx >= 0 && idx < tabs.length) current = idx;
    }

    Shortcut { sequences: ["Ctrl+W", "Meta+W"]; onActivated: prefs.close() }
    Shortcut { enabled: !(prefs.activeFocusItem && prefs.activeFocusItem.inputMethodComposing); sequences: ["Escape", "Ctrl+.", "Meta+."]; onActivated: prefs.helpTitle !== "" ? prefs.dismissHelp() : prefs.close() }
    Shortcut { sequences: ["Ctrl+Shift+]", "Meta+Shift+]", "Ctrl+Tab"]; onActivated: prefs.stepTab(1) }
    Shortcut { sequences: ["Ctrl+Shift+[", "Meta+Shift+[", "Ctrl+Shift+Tab", "Ctrl+Backtab"]; onActivated: prefs.stepTab(-1) }
    Shortcut { sequences: ["Ctrl+1", "Meta+1"]; onActivated: prefs.selectTab(0) }
    Shortcut { sequences: ["Ctrl+2", "Meta+2"]; onActivated: prefs.selectTab(1) }
    Shortcut { sequences: ["Ctrl+3", "Meta+3"]; onActivated: prefs.selectTab(2) }
    Shortcut { sequences: ["Ctrl+4", "Meta+4"]; onActivated: prefs.selectTab(3) }
    Shortcut { sequences: ["Ctrl+5", "Meta+5"]; onActivated: prefs.selectTab(4) }
    Shortcut { sequences: ["Ctrl+6", "Meta+6"]; onActivated: prefs.selectTab(5) }
    Shortcut { sequences: ["Ctrl+7", "Meta+7"]; onActivated: prefs.selectTab(6) }
    Shortcut { sequences: ["Ctrl+8", "Meta+8"]; onActivated: prefs.selectTab(7) }
    Shortcut { sequences: ["Ctrl+9", "Meta+9"]; onActivated: prefs.selectTab(8) }
}
