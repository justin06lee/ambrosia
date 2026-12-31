import QtQuick
import QtQuick.Effects
import Ambrosia
import Settings

// The toolbar over the content: back and forward in a glass capsule, then
// the pane's name (not while the page's header box shows it). When the page
// scrolls under it, blurs and softly fades the content beneath with a 0.5 pt
// bottom hairline, as macOS 27.3 System Settings does. Positions are the
// window's.
Item {
    id: toolbar

    required property var settings
    property bool showsTitle: true
    property Item backdropSource: null
    property bool scrolled: false
    property bool softScrollEdge: false

    height: Look.toolbar

    // Blurred & faded header backdrop over content scrolled under the toolbar.
    Item {
        id: scrollBackdrop
        visible: toolbar.scrolled
        anchors.left: parent.left
        anchors.leftMargin: Look.contentX
        anchors.right: parent.right
        y: 0
        height: Look.toolbar
        clip: true

        // Opaque backing prevents unblurred Page content on transparent window
        // ground (such as section headings) from leaking through the blur.
        Rectangle {
            anchors.fill: parent
            color: Look.window
        }
        ShaderEffectSource {
            id: rawUnder
            visible: false
            width: parent.width
            height: parent.height
            sourceItem: toolbar.scrolled ? toolbar.backdropSource : null
            sourceRect: Qt.rect(0, 0, parent.width, parent.height)
            live: true
        }
        // Progressive variable blur matching macOS 27.3 ScrollEdgeEffect:
        // light blur & light veil near the bottom edge so scrolled rows stay
        // faintly readable above y=52, blending into an opaque heavy blur above
        // (with an opaque Look.window backing inside the top layer so transparent
        // areas of rawUnder never leak Layer 1's sharper text through).
        MultiEffect {
            visible: toolbar.backdropSource !== null && !Theme.reduceTransparency
            x: 0
            y: 0
            width: parent.width
            height: parent.height
            source: rawUnder
            blurEnabled: true
            blur: toolbar.softScrollEdge ? 0.50 : 0.38
            blurMax: toolbar.softScrollEdge ? 34 : 26
            autoPaddingEnabled: false
        }
        Item {
            id: topBlurMask
            visible: false
            width: scrollBackdrop.width
            height: scrollBackdrop.height
            layer.enabled: true
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.00; color: "#ffffffff" }
                    GradientStop { position: toolbar.softScrollEdge ? 0.68 : 0.60; color: "#ffffffff" }
                    GradientStop { position: toolbar.softScrollEdge ? 0.88 : 0.84; color: "#50ffffff" }
                    GradientStop { position: 1.00; color: "#00ffffff" }
                }
            }
        }
        Item {
            visible: toolbar.backdropSource !== null && !Theme.reduceTransparency
            anchors.fill: parent
            layer.enabled: true
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: topBlurMask
                autoPaddingEnabled: false
            }
            Rectangle {
                anchors.fill: parent
                color: Look.window
            }
            MultiEffect {
                x: 0
                y: 0
                width: parent.width
                height: parent.height
                source: rawUnder
                blurEnabled: true
                blur: 0.78
                blurMax: 44
                autoPaddingEnabled: false
            }
        }
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop {
                    position: 0.0
                    color: Theme.reduceTransparency ? Look.window
                         : (Look.dark ? "#84282726" : "#9af8f8f8")
                }
                GradientStop {
                    position: 0.55
                    color: Theme.reduceTransparency ? Look.window
                         : (Look.dark ? "#60282726" : "#72f8f8f8")
                }
                GradientStop {
                    position: 1.0
                    color: Theme.reduceTransparency ? Look.window
                         : (Look.dark ? "#30282726" : "#3cf8f8f8")
                }
            }
        }
    }
    Rectangle {
        visible: toolbar.scrolled && !toolbar.softScrollEdge
        anchors.left: parent.left
        anchors.leftMargin: Look.contentX
        anchors.right: parent.right
        y: Look.toolbar
        height: 0.5
        color: Theme.increaseContrast
            ? (Look.dark ? "#6b6967" : "#8e8e93")
            : (Look.dark ? "#16ffffff" : "#18000000")
    }

    TapHandler {
        enabled: !toolbar.settings.underSheet
        onDoubleTapped: {
            const cmd = Windowing.titleBarDoubleClick;
            if (cmd === "Nothing") return;
            if (cmd === "Minimize") toolbar.settings.showMinimized();
            else App.zoom(toolbar.settings);
        }
    }

    Capsule {
        id: nav
        anchors.left: parent.left
        anchors.leftMargin: Look.navX
        y: Look.navY
        width: Look.navWidth

        Repeater {
            model: [
                { glyph: "back", name: "Back", enabled: toolbar.settings.canGoBack, act: () => toolbar.settings.back() },
                { glyph: "forward", name: "Forward", enabled: toolbar.settings.canGoForward, act: () => toolbar.settings.forward() },
            ]
            Item {
                id: button
                required property var modelData
                required property int index
                width: Look.control
                height: Look.control
                activeFocusOnTab: modelData.enabled
                Accessible.role: Accessible.Button
                Accessible.name: modelData.name
                Keys.onSpacePressed: (event) => { if (button.modelData.enabled) { button.modelData.act(); event.accepted = true; } }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (button.modelData.enabled) { button.modelData.act(); event.accepted = true; } }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (button.modelData.enabled) { button.modelData.act(); event.accepted = true; } }

                Rectangle {
                    anchors.centerIn: parent
                    width: 30
                    height: 28
                    radius: height / 2
                    color: Theme.color.fill.tertiary
                    visible: tap.pressed && button.modelData.enabled
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 30
                    height: 28
                    radius: height / 2
                    color: "transparent"
                    border.width: 2
                    border.color: Theme.accent.bg
                    visible: button.activeFocus && button.modelData.enabled
                }
                Glyph {
                    anchors.centerIn: parent
                    anchors.horizontalCenterOffset: button.index === 0 ? 0 : 1
                    name: button.modelData.glyph
                    size: 19.5
                    color: button.modelData.enabled ? Theme.color.label.primary : Theme.color.label.tertiary
                    transform: Scale { origin.x: 9.75; xScale: toolbar.LayoutMirroring.enabled ? -1 : 1 }
                }
                TapHandler {
                    id: tap
                    enabled: button.modelData.enabled
                    onTapped: button.modelData.act()
                }
            }
        }
    }
    // Between the two halves.
    Rectangle {
        anchors.horizontalCenter: nav.horizontalCenter
        y: nav.y + (Look.control - height) / 2
        width: 1
        height: 20
        color: Look.capsuleDivider
    }

    Label {
        anchors.left: parent.left
        anchors.leftMargin: Look.titleX
        anchors.right: parent.right
        anchors.rightMargin: 12
        horizontalAlignment: Text.AlignLeft
        y: -0.5
        height: Look.toolbar
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        text: toolbar.settings.title
        style: Theme.text.title3
        color: toolbar.settings.looksActive ? Look.titleInk : Theme.color.label.tertiary
        opacity: toolbar.showsTitle ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : Theme.fade.base } }
    }
}
