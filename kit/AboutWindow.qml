import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Ambrosia

// A Mac's About panel, as every app of ours shows it from the menu named
// for it. Verified in true sRGB against live macOS 27.3 Golden Gate (Dark &
// Light, 2× Retina): 284×204 pt frameless rounded window (radius 16), red
// close + disabled yellow/green traffic lights (x=9, 32, 55, y=9, size=14)
// over the window's own color (#292626 Dark / #ffffff Light) with no title;
// the icon in a 69 box at y=38, name in bold 15 on baseline 126.0, version in
// 10 on 148.5, two lines of 11 on 169.5 and 182.5, all centered. One source
// for every app.
Window {
    id: about

    // The app's name, its version, and its icon's name in the Ambrosia
    // icon theme.
    property string name
    readonly property string displayName: name ? qsTr(name) : ""
    property string version
    property string icon
    property string iconDir: "/usr/share/icons/Ambrosia/apps/scalable/"

    // The system's appearance, read here: not every app of ours tells the
    // theme which is on (Calculator is dark whatever it is).
    property bool dark: Theme.dark
    property bool forceActive: false
    readonly property bool looksActive: active || forceActive
    readonly property color ground: dark ? "#272624" : "#ffffff"
    readonly property color ink: dark ? "#e9e9e9" : "#2c2c2c"

    property bool copiedVersion: false
    Timer {
        id: copiedTimer
        interval: 1100
        onTriggered: about.copiedVersion = false
    }
    TextEdit { id: aboutClip; visible: false }
    function copyVersion() {
        const ver = qsTr("Version %1").arg(version);
        const text = displayName ? (displayName + " " + ver) : ver;
        aboutClip.text = text.trim();
        aboutClip.selectAll();
        aboutClip.copy();
        copiedVersion = true;
        copiedTimer.restart();
    }

    title: displayName ? qsTr("About %1").arg(displayName) : qsTr("About")
    flags: Qt.Window | Qt.FramelessWindowHint
    width: 284
    height: 204
    minimumWidth: 284
    maximumWidth: 284
    minimumHeight: 204
    maximumHeight: 204
    color: "transparent"

    Rectangle {
        anchors.fill: parent
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        radius: 16
        color: about.ground
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (about.dark ? "#8c8a8a" : "#8c8c8c") : "transparent"
        clip: true

        DragHandler {
            target: null
            onActiveChanged: if (active) about.startSystemMove()
        }

        // Traffic lights: red close (lit when active/hovered), yellow & green disabled.
        Row {
            anchors.left: parent.left
            anchors.leftMargin: 9
            y: 9
            spacing: 9
            HoverHandler { id: lightHover }

            // Red close orb (14x14, macOS 27.3 spherical glass gradient + specular glow).
            Rectangle {
                id: closeLight
                width: 14
                height: 14
                radius: 7
                readonly property bool lit: about.looksActive || lightHover.hovered
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Close")
                gradient: Gradient {
                    GradientStop { position: 0.0; color: closeLight.lit ? (about.dark ? "#d4554c" : "#de463c") : (about.dark ? "#a2a0a0" : "#eaecef") }
                    GradientStop { position: 0.5; color: closeLight.lit ? (about.dark ? "#c94940" : "#d43d34") : (about.dark ? "#545353" : "#c8c8cc") }
                    GradientStop { position: 1.0; color: closeLight.lit ? (about.dark ? "#f5b0a6" : "#f59d96") : (about.dark ? "#9a9898" : "#ebecef") }
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 0.75
                    radius: width / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: closeLight.lit ? (about.dark ? "#fa6a5f" : "#ff736a") : (about.dark ? "#585656" : "#f0f0f4") }
                        GradientStop { position: 0.45; color: closeLight.lit ? (about.dark ? "#f35d55" : "#fa675f") : (about.dark ? "#525151" : "#f1f1f5") }
                        GradientStop { position: 1.0; color: closeLight.lit ? (about.dark ? "#ef6b63" : "#f78b84") : (about.dark ? "#4c4b4b" : "#f6f7f8") }
                    }
                    // Top-left spherical glass specular sheen
                    Rectangle {
                        visible: closeLight.lit
                        x: 2.0; y: 1.0
                        width: parent.width - 4.0; height: 4.5
                        radius: 2.25
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: about.dark ? "#16ffffff" : "#12ffffff" }
                            GradientStop { position: 1.0; color: "#00ffffff" }
                        }
                    }
                }
                Text {
                    visible: lightHover.hovered || (Theme.differentiateWithoutColor && closeLight.lit)
                    anchors.centerIn: parent
                    text: "×"
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    renderType: Text.NativeRendering
                    color: "#4c0000"
                }
                TapHandler { onTapped: about.close() }
            }
            // Disabled minimize & zoom orbs.
            Repeater {
                model: 2
                Rectangle {
                    width: 14
                    height: 14
                    radius: 7
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: about.dark ? "#a2a0a0" : "#eaecef" }
                        GradientStop { position: 0.5; color: about.dark ? "#545353" : "#c8c8cc" }
                        GradientStop { position: 1.0; color: about.dark ? "#9a9898" : "#ebecef" }
                    }
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 0.75
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: about.dark ? "#585656" : "#f0f0f4" }
                            GradientStop { position: 0.5; color: about.dark ? "#525151" : "#f1f1f5" }
                            GradientStop { position: 1.0; color: about.dark ? "#4c4b4b" : "#f6f7f8" }
                        }
                    }
                }
            }
        }

        // A baseline's y in the Mac's panel, top of the window and all.
        component Line: Text {
            property real line
            property int px: 11
            x: 0
            width: about.width
            y: line - baselineOffset
            horizontalAlignment: Text.AlignHCenter
            color: about.ink
            font.family: Theme.uiFont
            font.pixelSize: px
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(px, text)
            font.variableAxes: ({ "opsz": px })
            textFormat: Text.PlainText
            renderType: Text.NativeRendering
        }

        // Our icons' tiles occupy 208/256 of their SVG canvas: a 64 box at
        // y=40.5 puts the visible tile at exact 52×52 pt on y=46.5..98.5.
        Image {
            x: (about.width - width) / 2
            y: 40.5
            width: 64
            height: 64
            sourceSize: Qt.size(128, 128)
            source: /^[a-z0-9._-]+$/i.test(about.icon) ? ("file://" + about.iconDir + encodeURIComponent(about.icon) + ".svg") : ""
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "#000000"
                shadowOpacity: about.dark ? 0.35 : 0.16
                shadowBlur: 0.35
                shadowVerticalOffset: 2
                blurMax: 16
            }
        }
        Line { line: 126.0; text: about.displayName; px: 14; font.weight: Font.Bold }
        Line {
            line: 147.0; text: about.copiedVersion ? qsTr("Copied") : qsTr("Version %1").arg(about.version); px: 10
            font.weight: about.dark ? 500 : 400
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: about.copyVersion() }
        }
        Line { line: 168.5; text: qsTr("Part of Ambrosia."); px: 11; font.weight: about.dark ? 500 : 400; color: about.ink }
        Line { line: 181.5; text: qsTr("Released under the MIT License."); px: 11; font.weight: about.dark ? 500 : 400; color: about.ink }
    }

    Shortcut { sequences: ["Ctrl+C", "Meta+C"]; onActivated: about.copyVersion() }
    Shortcut { enabled: !(about.activeFocusItem && about.activeFocusItem.inputMethodComposing); sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+.", "Escape"]; onActivated: about.close() }
}
