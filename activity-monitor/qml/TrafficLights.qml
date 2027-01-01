import QtQuick
import QtQuick.Shapes
import Ambrosia
import ActivityMonitor

// Close, minimize and zoom, as Files draws them (files/qml/TrafficLights.qml).
// Gray while the window is inactive; their glyphs show while the pointer is
// over them. Zoom fills the screen and gives the window's size back, as
// Files' does; a window that can't be resized has it grayed.
Row {
    id: lights

    required property var window
    readonly property bool active: window.looksActive
    // A window of one size (a process's inspector) has no zoom.
    property bool zoomable: true

    spacing: Look.lightPitch - Look.lightSize

    HoverHandler { id: hover }

    Repeater {
        model: [
            { label: qsTr("Close"), color: Theme.windowControls.close, rim: Theme.windowControls.closeRim, glyph: Theme.windowGlyphs.close, glyphColor: Theme.windowControls.closeGlyph,
              act: () => lights.window.close() },
            { label: qsTr("Minimize"), color: Theme.windowControls.minimize, rim: Theme.windowControls.minimizeRim, glyph: Theme.windowGlyphs.minimize, glyphColor: Theme.windowControls.minimizeGlyph, act: () => lights.window.showMinimized() },
            { label: qsTr("Zoom"), color: Theme.windowControls.zoom, rim: Theme.windowControls.zoomRim, glyph: Theme.windowGlyphs.zoom, glyphColor: Theme.windowControls.zoomGlyph,
              off: !lights.zoomable, isZoom: true, // Full screen, as a Mac's green light; with Option, the zoom.
              act: (keys) => (keys & Qt.AltModifier) ? lights.window.toggleZoom()
                  : lights.window.visibility === Window.FullScreen ? lights.window.showNormal() : lights.window.showFullScreen() },
        ]

        Rectangle {
            id: light
            required property var modelData
            required property int index
            Accessible.role: Accessible.Button
            Accessible.name: modelData.label
            width: Look.lightSize
            height: width
            radius: width / 2
            readonly property bool lit: !modelData.off && (lights.active || hover.hovered)
            color: "transparent"

            // macOS 27.3 active & inactive spherical glass traffic lights (Light & Dark).
            readonly property bool _dark: Theme.dark
            readonly property color _litTop: light.index === 0 ? (_dark ? "#f76055" : "#fd7066")
                : light.index === 1 ? (_dark ? "#fab300" : "#fcbb32")
                : (_dark ? "#38c200" : "#64d133")
            readonly property color _litMid: light.index === 0 ? (_dark ? "#f35e56" : "#fa8078")
                : light.index === 1 ? (_dark ? "#fdc102" : "#fec93e")
                : (_dark ? "#34c000" : "#87d865")
            readonly property color _litBot: light.index === 0 ? (_dark ? "#ef6961" : "#f7918a")
                : light.index === 1 ? (_dark ? "#fecd2d" : "#ffd34b")
                : (_dark ? "#4ec339" : "#9fdf81")
            readonly property color _litRimLight: light.index === 0 ? "#e65b52" : light.index === 1 ? "#d99d22" : "#4ab524"
            readonly property color _litSpecDark: light.index === 0 ? "#f7c4bb" : light.index === 1 ? "#f7f66d" : "#b0f690"
            readonly property color _litSideDark: light.index === 0 ? "#c93d33" : light.index === 1 ? "#cc8e00" : "#209400"

            Rectangle {
                visible: light.lit && light._dark
                anchors.fill: parent
                radius: width / 2
                gradient: Gradient {
                    GradientStop { position: 0.0; color: light._litSpecDark }
                    GradientStop { position: 0.26; color: light._litSideDark }
                    GradientStop { position: 0.74; color: light._litSideDark }
                    GradientStop { position: 1.0; color: light._litSpecDark }
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 1
                    radius: width / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: light._litTop }
                        GradientStop { position: 0.45; color: light._litMid }
                        GradientStop { position: 1.0; color: light._litBot }
                    }
                }
            }
            Rectangle {
                visible: light.lit && !light._dark
                anchors.fill: parent
                radius: width / 2
                border.width: 0.85
                border.color: light._litRimLight
                gradient: Gradient {
                    GradientStop { position: 0.0; color: light._litTop }
                    GradientStop { position: 0.48; color: light._litMid }
                    GradientStop { position: 1.0; color: light._litBot }
                }
            }
            Rectangle {
                visible: !light.lit && light._dark
                anchors.fill: parent
                radius: width / 2
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#b2b2b1" }
                    GradientStop { position: 0.28; color: "#555451" }
                    GradientStop { position: 0.72; color: "#52514e" }
                    GradientStop { position: 1.0; color: "#aeaead" }
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 1
                    radius: width / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#5b5a58" }
                        GradientStop { position: 1.0; color: "#504f4c" }
                    }
                }
            }
            Rectangle {
                visible: !light.lit && !light._dark
                anchors.fill: parent
                radius: width / 2
                border.width: 0.75
                border.color: "#d2d1d5"
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#efeff0" }
                    GradientStop { position: 0.55; color: "#ebebee" }
                    GradientStop { position: 1.0; color: "#ececf1" }
                }
            }

            Shape {
                // The tokens' glyph, filled on the light's own box (the KWin frame draws the same).
                anchors.fill: parent
                visible: (hover.hovered || (Theme.differentiateWithoutColor && lights.active)) && !light.modelData.off
                scale: light.width / Theme.size.windowControls.diameter
                transformOrigin: Item.TopLeft
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeWidth: -1
                    fillColor: light.modelData.glyphColor
                    PathSvg { path: light.modelData.glyph }
                }
            }
            HoverHandler {
                id: lightHover
                enabled: !light.modelData.off && light.modelData.isZoom === true
                onHoveredChanged: {
                    if (hovered && lights.active) tileLinger.restart();
                    else tileLinger.stop();
                }
            }
            Timer {
                id: tileLinger
                interval: 450
                onTriggered: {
                    if (!lightHover.hovered || tap.pressed || !lights.active) return;
                    const pt = light.mapToItem(null, light.width / 2, light.height + 6);
                    App.offerWindowMenu(Math.round(pt.x), Math.round(pt.y));
                }
            }
            TapHandler {
                id: tap
                enabled: !light.modelData.off
                onPressedChanged: if (pressed) tileLinger.stop()
                onTapped: { tileLinger.stop(); light.modelData.act(tap.point.modifiers); }
            }
        }
    }
}
